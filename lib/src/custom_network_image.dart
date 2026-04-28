import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:solid_flutter/solid_flutter.dart';

export 'package:cached_network_image/cached_network_image.dart';

/// A wrapper around [CaCachedNetworkImage] with loading/error handling.
class CustomNetworkImage extends StatelessWidget {
  const CustomNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit,
    this.width,
    this.height,
    this.radius,
  });

  final String? imageUrl;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;

    final cacheWidth = width == null ? null : (width! * devicePixelRatio).round();
    final cacheHeight = height == null ? null : (height! * devicePixelRatio).round();

    late final Widget child;

    if (imageUrl == null) {
      child = Container(
        color: colors.surfaceContainer,
        width: width,
        height: height,
      );
    } else {
      child = CachedNetworkImage(
        imageUrl: imageUrl!,
        fit: fit,
        placeholder: (context, url) => const LoadingNetworkImage(),
        errorWidget: (context, url, error) => const ErrorNetworkImage(),
        fadeInDuration: const Duration(milliseconds: 200),
        fadeOutDuration: const Duration(milliseconds: 200),
        width: width,
        height: height,
        memCacheWidth: cacheWidth,
        memCacheHeight: cacheHeight,
      );
    }

    if (radius == null) {
      return child;
    }

    return ClipRRect(
      borderRadius: radius!,
      child: child,
    );
  }
}

class LoadingNetworkImage extends StatelessWidget {
  const LoadingNetworkImage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const ShimmerLoading(
      child: LoadingPlaceholder(),
    );
  }
}

class ErrorNetworkImage extends StatelessWidget {
  const ErrorNetworkImage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ColoredBox(
      color: colors.surfaceContainer,
      child: const Center(
        child: FaIcon(
          FontAwesomeIcons.lightCircleExclamation,
        ),
      ),
    );
  }
}
