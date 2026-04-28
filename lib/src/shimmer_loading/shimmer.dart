import 'package:flutter/widgets.dart';

part 'shimmer_loading.dart';

class Shimmer extends StatefulWidget {
  static ShimmerState? of(BuildContext context) {
    return context.findAncestorStateOfType<ShimmerState>();
  }

  const Shimmer({
    super.key,
    required this.linearGradient,
    required this.child,
  });

  final LinearGradient linearGradient;
  final Widget child;

  @override
  ShimmerState createState() => ShimmerState();
}

class ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  // ShimmerLoading descendants that are currently loading.
  final Set<_ShimmerLoadingState> _activeDescentants = {};

  void register(_ShimmerLoadingState loader) {
    _activeDescentants.add(loader);
    _updateAnimationState();
  }

  void unregister(_ShimmerLoadingState loader) {
    _activeDescentants.remove(loader);
    _updateAnimationState();
  }

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController.unbounded(vsync: this);
  }

  void _updateAnimationState() {
    if (_activeDescentants.isNotEmpty) {
      _animationController.repeat(min: -0.5, max: 1.5, period: const Duration(seconds: 1));
    } else {
      _animationController.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimationState();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Gradient get gradient => LinearGradient(
        colors: widget.linearGradient.colors,
        stops: widget.linearGradient.stops,
        begin: widget.linearGradient.begin,
        end: widget.linearGradient.end,
        transform: _SlidingGradientTransform(
          slidePercent: _animationController.value,
        ),
      );

  Listenable get shimmerChanges => _animationController;

  bool get isSized => (context.findRenderObject() as RenderBox?)?.hasSize ?? false;

  Size get size => (context.findRenderObject() as RenderBox).size;

  Offset getDescendantOffset({
    required RenderBox? descendant,
    Offset offset = Offset.zero,
  }) {
    final shimmerBox = context.findRenderObject() as RenderBox?;

    if (descendant == null || !descendant.hasSize) {
      return Offset.zero;
    }

    return descendant.localToGlobal(offset, ancestor: shimmerBox);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({
    required this.slidePercent,
  });

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
  }
}
