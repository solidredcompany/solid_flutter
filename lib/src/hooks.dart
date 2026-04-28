import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:riverpod/riverpod.dart';

/// Hook for performing a side effect (e.g. saving, deleting, etc.).
///
/// The hook returns a record of a [ValueNotifier] and an [AsyncSnapshot].
///
/// The [ValueNotifier]s value should be set to the future that indicates when
/// the side effect is done.
///
/// [AsyncSnapshot] subscribes to the future so that it can be reacted to by
/// showing a loading indicator or error message.
///
/// For example:
///
/// ```dart
/// final (saveFuture, saveSnapshot) = useSideEffect();
///
/// Future<void> save() async {
///  // Some async operation.
/// }
///
/// ...
/// child: ElevatedButton(
///   onPressed: () {
///     saveFuture.value = save();
///   },
///   child: Text('Save'),
/// ),
/// ...
/// return switch (cancelBookingSnapshot) {
///   AsyncSnapshot(connectionState: ConnectionState.waiting) => LoadingIndicator(),
///   AsyncSnapshot(connectionState: ConnectionState.done, hasError: true) => ErrorIndicator(),
///   _ => _data, // The data that should be show when the side effect is done / not started.
/// };
/// ```
(ValueNotifier<Future<T>?>, AsyncSnapshot<T>) useMutation<T>() {
  final future = useState<Future<T>?>(null);
  // Don't preserve the state of the snapshot. That way any error/result can be
  // reset/acnowledged by setting the future to null.
  final snapshot = useFuture(future.value, preserveState: false);

  return (future, snapshot);
}

@Deprecated('Use useMutation instead.')
(ValueNotifier<Future<T>?>, AsyncSnapshot<T>) useSideEffect<T>() => useMutation<T>();

/// A hook for keeping track of whether a form has changed.
///
/// [form] should be provided by a riverpod Future provider.
/// [lastSavedForm] is the form that was last saved. It must not be written to
/// by the consumer.
///
/// Set [formIsSaved] to true to indicate that the form is saved.
/// [lastSavedForm] will then be updated to the current form on the next build,
/// and [formIsSaved] will be reset to false.
(
  bool hasChanged,
  ValueNotifier<bool> formIsSaved,
  ValueNotifier<T?> lastSavedForm,
) useFormHasChanged<T>(AsyncValue<T?> form) {
  final lastSavedForm = useState<T?>(form.value);
  final formIsSaved = useState(false);

  useEffect(() {
    if (formIsSaved.value || lastSavedForm.value == null && form.hasValue) {
      lastSavedForm.value = form.value;
      formIsSaved.value = false;
    }

    return null;
  }, [form.hasValue, formIsSaved.value]);

  final hasChanged = lastSavedForm.value != form.value;

  return (hasChanged, formIsSaved, lastSavedForm);
}

class _RouteCallbacks with RouteAware {
  const _RouteCallbacks({
    this.handleDidPopNext,
    this.handleDidPush,
    this.handleDidPop,
    this.handleDidPushNext,
  });

  final VoidCallback? handleDidPopNext;
  final VoidCallback? handleDidPush;
  final VoidCallback? handleDidPop;
  final VoidCallback? handleDidPushNext;

  @override
  void didPopNext() {
    handleDidPopNext?.call();
  }

  @override
  void didPush() {
    handleDidPush?.call();
  }

  @override
  void didPop() {
    handleDidPop?.call();
  }

  @override
  void didPushNext() {
    handleDidPushNext?.call();
  }
}

/// Hook for subscribing and acting on route changes.
void useRouteObserver(
  RouteObserver<ModalRoute> routeObserver, {
  VoidCallback? didPopNext,
  VoidCallback? didPush,
  VoidCallback? didPop,
  VoidCallback? didPushNext,
  List<Object?> keys = const [],
}) {
  final context = useContext();
  final route = ModalRoute.of(context);

  useEffect(() {
    if (route == null) return () {};

    final callbacks = _RouteCallbacks(
      handleDidPop: didPop,
      handleDidPopNext: didPopNext,
      handleDidPush: didPush,
      handleDidPushNext: didPushNext,
    );
    routeObserver.subscribe(callbacks, route);
    return () => routeObserver.unsubscribe(callbacks);
  }, [route, routeObserver, ...keys]);
}

class _WidgetStatesController extends Hook<WidgetStatesController> {
  const _WidgetStatesController();

  @override
  _WidgetStatesControllerState createState() => _WidgetStatesControllerState();
}

class _WidgetStatesControllerState extends HookState<WidgetStatesController, _WidgetStatesController> {
  final WidgetStatesController statesController = WidgetStatesController();

  @override
  WidgetStatesController build(BuildContext context) {
    return statesController;
  }

  @override
  void dispose() {
    statesController.dispose();
    super.dispose();
  }
}
