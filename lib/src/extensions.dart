import 'dart:convert';

import 'package:flutter/widgets.dart';

extension MapWithIndex<E> on List<E> {
  /// Works just like the built in [.map()] function, but includes an index.
  Iterable<T> mapWithIndex<T>(T Function(int index, E value) f) {
    return asMap().entries.map((entry) {
      final index = entry.key;
      final value = entry.value;

      return f(index, value);
    });
  }
}

extension TextStyleExtension on TextStyle {

  /// The line height of the text, the product of [fontSize] and [height].
  double lineHeight() {
    return (fontSize ?? 0) * (height ?? 0);
  }
}

extension StringExtension on String {
  /// Add a zero with space between all characters.
  /// 
  /// The `characters` package is used here, so that unicode characters are
  /// parsed correctly.
  String get zeroWithSeparated {
    return characters.replaceAll(Characters(''), Characters('\u{200b}')).string;
  }
}

extension JsonExtension on Map<String, dynamic> {
  String prettyPrint() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(this);
  }
}

