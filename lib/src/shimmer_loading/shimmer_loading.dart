part of 'shimmer.dart';

/// A widget that wraps its child with a [ShaderMask] that applies a
/// [LinearGradient] to create a shimmer effect.
///
/// This requires that the widget as a [Shimmer] ancestor that is placed above
/// all the visible widgets that use [ShimmerLoading] at the same time, to
/// ensure that the gradient looks the same across all the widgets.
class ShimmerLoading extends StatefulWidget {
  const ShimmerLoading({
    super.key,
    this.isLoading = true,
    required this.child,
  });

  final bool isLoading;
  final Widget child;

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading> {
  Listenable? _shimmerChanges;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shimmerChanges != null) {
      _shimmerChanges!.removeListener(_onShimmerChange);
    }
    _shimmerChanges = Shimmer.of(context)?.shimmerChanges;
    if (_shimmerChanges != null) {
      _shimmerChanges!.addListener(_onShimmerChange);
    }
  }

  /// Inform the ancestor [Shimmer] about the current loading status.
  void _informAboutLoadingStatus(bool isLoading) {
    if (isLoading) {
      Shimmer.of(context)?.register(this);
    } else {
      Shimmer.of(context)?.unregister(this);
    }
  }

  @override
  void initState() {
    super.initState();

    _informAboutLoadingStatus(widget.isLoading);
  }

  @override
  void didUpdateWidget(ShimmerLoading oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isLoading != widget.isLoading) {
      _informAboutLoadingStatus(widget.isLoading);
    }
  }

  @override
  void dispose() {
    _shimmerChanges?.removeListener(_onShimmerChange);
    super.dispose();
  }

  void _onShimmerChange() {
    if (widget.isLoading) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoading) {
      return widget.child;
    }

    // Collect ancestor shimmer information.
    final shimmer = Shimmer.of(context)!;
    if (!shimmer.isSized) {
      // The ancestor Shimmer widget isn’t laid
      // out yet. Return an empty box.
      return const SizedBox();
    }
    final shimmerSize = shimmer.size;
    final gradient = shimmer.gradient;

    final offsetWithinShimmer = shimmer.getDescendantOffset(
      descendant: context.findRenderObject() as RenderBox?,
    );

    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) {
        return gradient.createShader(
          Rect.fromLTWH(
            -offsetWithinShimmer.dx,
            -offsetWithinShimmer.dy,
            shimmerSize.width,
            shimmerSize.height,
          ),
        );
      },
      child: Transform.scale(
        scale: 0.99, // Workaround for https://github.com/flutter/flutter/issues/105665
        child: widget.child,
      ),
    );
  }
}
