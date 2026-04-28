import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:solid_flutter/solid_flutter.dart';

/// A soilid black widget intented to be shown below a `ShimmerLoading` widget.
class LoadingPlaceholder extends StatelessWidget {
  const LoadingPlaceholder({
    super.key,
    this.shape = BoxShape.rectangle,
    this.radius = 4,
    this.height,
    this.width,
    this.margin,
  });

  final BoxShape shape;
  final double radius;
  final double? height;
  final double? width;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      margin: margin,
      decoration: BoxDecoration(
        color: const Color(0xFF000000),
        shape: shape,
        borderRadius: shape == BoxShape.rectangle ? BorderRadius.circular(radius) : null,
      ),
    );
  }
}

/// A solid black widget imitating a paragraph of text.
///
/// Intended to be shown below a `ShimmerLoading` widget.
class ParagraphPlaceholder extends StatefulWidget {
  const ParagraphPlaceholder({
    super.key,
    required this.textStyle,
    required this.lineCount,
  });

  final TextStyle textStyle;
  final int lineCount;

  @override
  State<ParagraphPlaceholder> createState() => _ParagraphPlaceholderState();
}

class _ParagraphPlaceholderState extends State<ParagraphPlaceholder> {
  late List<double> _lineEndSpaces;

  @override
  void initState() {
    super.initState();
    _setLineEndSpaces();
  }

  @override
  void didUpdateWidget(covariant ParagraphPlaceholder oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.lineCount != widget.lineCount) {
      _setLineEndSpaces();
    }
  }

  void _setLineEndSpaces() {
    if (widget.lineCount == 1) {
      _lineEndSpaces = [];
      return;
    }
    
    // The spacing mutliplier is arbitrarily chosen based on what looks good.
    _lineEndSpaces = List.generate(widget.lineCount - 1, (_) => Random().nextDouble() * 16);
  }

  @override
  Widget build(BuildContext context) {
    final lineHeight = widget.textStyle.lineHeight(context);
    final margin = (lineHeight - widget.textStyle.fontSize!) / 2;

    if (widget.lineCount == 1) {
      return LoadingPlaceholder(
        height: widget.textStyle.fontSize!,
        margin: EdgeInsets.symmetric(vertical: margin),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(
        widget.lineCount,
        (index) {
          final isLastLine = index == widget.lineCount - 1;

          // Add some variation to make it look more realistic.
          final endSpace = isLastLine ? 0.0 : _lineEndSpaces[index];

          return FractionallySizedBox(
            // Make the last line shorter to make it look more realistic.
            widthFactor: widget.lineCount > 1 && isLastLine ? 0.7 : 1,
            child: LoadingPlaceholder(
              height: widget.textStyle.fontSize!,
              margin: EdgeInsets.fromLTRB(0, margin, endSpace, margin),
            ),
          );
        },
      ),
    );
  }
}
