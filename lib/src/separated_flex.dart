import 'package:flutter/material.dart';
import 'package:solid_flutter/solid_flutter.dart';

/// A [Column] widget where each child is separated by [separator].
@Deprecated('Use spacing property in Column instead.')
class SeparatedColumn extends SeparatedFlex {
  SeparatedColumn({
    super.key,
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.textBaseline,
    super.separator,
    super.children,
  }) : super(
          direction: Axis.vertical,
        );
}

/// A [Row] widget where each child is separated by [separator].
@Deprecated('Use spacing property in Row instead.')
class SeparatedRow extends SeparatedFlex {
  SeparatedRow({
    super.key,
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.textBaseline,
    super.separator,
    super.children,
  }) : super(
          direction: Axis.horizontal,
        );
}

/// A [Flex] widget where each child is separated by [separator].
@Deprecated('Use spacing property in Flex instead.')
class SeparatedFlex extends Flex {
  SeparatedFlex({
    super.key,
    required super.direction,
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.textBaseline,
    Widget separator = const SizedBox.square(dimension: 8),
    List<Widget> children = const <Widget>[],
  }) : super(children: children.separated(separator));
}
