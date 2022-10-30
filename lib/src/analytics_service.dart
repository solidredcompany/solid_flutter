import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:solid_flutter/solid_flutter.dart';
import 'package:solid_flutter/src/get_it.dart';

/// Wrapper for [FirebaseAnalytics].
class AnalyticsService {
  /// Get an instance of [FirebaseAnalytics].
  ///
  /// Returns null in debug mode as a way to disable analytics.
  /// It's not the best solution, but it works okay.
  ///
  /// null is also returned on Linux (if not web on linux), where Firebase is not supported.
  FirebaseAnalytics? get instance =>
      kDebugMode || (!kIsWeb && defaultTargetPlatform == TargetPlatform.linux) ? null : FirebaseAnalytics.instance;

}

/// Observer to track app screens.
class AnalyticsObserver extends RouteObserver {
  AnalyticsObserver({
    this.parentRoute,
    this.ignore = const [],
  });

  /// Route name that should be added to the start of the current route.
  ///
  /// This should be used when navigating to a nested route
  /// (using nested navigators).
  final String? parentRoute;

  /// Route names that should not be reported to Firebase Analytics.
  final List<String> ignore;

  final analyticsService = locator<AnalyticsService>();

  final log = getLogger('AnalyticsObserver');

  void _sendScreenView(PageRoute<dynamic> route) {
    final newRouteName = route.settings.name;

    final screenName = (parentRoute ?? '') + (newRouteName ?? '');

    if (screenName.isNotEmpty && !ignore.contains(newRouteName)) {
      log.d('Navigating to screen: $screenName');
      analyticsService.instance?.setCurrentScreen(screenName: screenName);
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) {
      _sendScreenView(route);
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) {
      _sendScreenView(newRoute);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute is PageRoute && route is PageRoute) {
      _sendScreenView(previousRoute);
    }
  }
}
