import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod/riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

extension ListExtension<E> on List<E> {
  /// Works just like the built in [.map()] function, but includes an index.
  Iterable<T> mapWithIndex<T>(T Function(int index, E value) f) {
    return asMap().entries.map((entry) {
      final index = entry.key;
      final value = entry.value;

      return f(index, value);
    });
  }

  String toJson() {
    return jsonEncode(this);
  }

  /// Returns the list separated by [separator].
  ///
  /// [separator] must be of the same type as the elements in the list.
  List<E> separated(E separator) {
    return expandIndexed<E>((index, element) sync* {
      yield element;
      if (index < length - 1) yield separator;
    }).toList();
  }
}

extension TextStyleExtension on TextStyle {
  /// The line height of the text, the product of [fontSize] and [height].
  double lineHeight(BuildContext context) {
    return MediaQuery.of(context).textScaler.scale(fontSize ?? 0) * (height ?? 0);
  }
}

extension StringExtension on String {
  /// Add a zero with space between all characters.
  ///
  /// The `characters` package is used here, so that unicode characters are
  /// parsed correctly.
  @Deprecated('This workaround is no longer required')
  String get zeroWithSeparated {
    return characters.replaceAll(Characters(''), Characters('\u{200b}')).string;
  }

  /// Add leading spaces to all lines except the first one.
  String indent(int intentAmount) {
    return split('\n').mapWithIndex((index, line) {
      if (index == 0) {
        return line;
      } else {
        return ' ' * intentAmount + line;
      }
    }).join('\n');
  }

  String capitalized() {
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
}

extension JsonExtension on Map<String, dynamic> {
  String prettyPrint() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(this);
  }
}

class ProviderCancelledException implements Exception {
  @override
  String toString() => 'Provider was cancelled';
}

extension RefExtension on Ref {
  /// When invoked keeps your provider alive for [duration]
  void cacheFor(Duration duration) {
    final link = keepAlive();
    final timer = Timer(duration, () => link.close());
    onDispose(() => timer.cancel());
  }

  /// Keep a provider alive for a set duration.
  ///
  /// Defaults to 10 minutes.
  void cache([Duration duration = const Duration(minutes: 10)]) {
    cacheFor(duration);
  }

  /// Get a [CancelToken] after waiting for [duration].
  ///
  /// The [CancelToken] should be passed to the [Dio] request.
  ///
  /// See also:
  ///  * [getCancelToken] for a similar function that doesn't debounce.
  Future<CancelToken> getDebouncedCancelToken([
    Duration duration = const Duration(milliseconds: 500),
  ]) async {
    var didDispose = false;
    onDispose(() => didDispose = true);

    // Debounce the request.
    await Future.delayed(duration);

    if (didDispose) {
      // The provider was disposed before the delay was over.
      // It is safe to throw here since riverpod will catch the exception.
      throw ProviderCancelledException();
    }

    return getCancelToken();
  }

  /// Get a [CancelToken] that automatically cancels when the provider is disposed.
  ///
  /// See also:
  ///  * [getDebouncedCancelToken] for a similar function that delays the request.
  CancelToken getCancelToken() {
    final cancelToken = CancelToken();
    onDispose(cancelToken.cancel);
    return cancelToken;
  }
}

extension ColorExtension on Color {
  /// Convert the color to a hex string.
  String toHex() {
    final red = (r * 255).toInt().toRadixString(16).padLeft(2, '0');
    final green = (g * 255).toInt().toRadixString(16).padLeft(2, '0');
    final blue = (b * 255).toInt().toRadixString(16).padLeft(2, '0');

    return '#$red$green$blue';
  }
}

extension BuildContextExtensions on BuildContext {
  /// Extensions on [BuildContext].
  ///
  /// Always returns false if [GoRouterState] is not available, i.e. when the page
  /// was navigated to using [Navigator].
  bool isCurrentRoute(String route) {
    try {
      // Fails when using navigator.
      return GoRouterState.of(this).fullPath == route;
    } catch (e) {
      return false;
    }
  }
}

extension AsyncSnapshotExtension on AsyncSnapshot {
  bool get isLoading => connectionState == ConnectionState.waiting;
}

extension FutureX on Future<QuerySnapshot<Map<String, dynamic>>> {
  /// Get the latest Firestore documents in a collection once.
  ///
  /// The results are mapped to objects of type [T] using [parser].
  Future<List<T>> parseAsDocumentList<T>(T Function(QueryDocumentSnapshot<Map<String, dynamic>>) parser) async {
    return then((snapshot) {
      return snapshot.docs.map<T>(parser).toList();
    });
  }
}

extension StreamX on Stream<QuerySnapshot<Map<String, dynamic>>> {
  /// Continuously get the latest Firestore documents in a collection.
  ///
  /// The results are mapped to objects of type [T] using [parser].
  Stream<List<T>> parseAsDocumentList<T>(T Function(QueryDocumentSnapshot<Map<String, dynamic>>) parser) {
    return map((snapshot) {
      return snapshot.docs.map<T>(parser).toList();
    });
  }
}

extension QueryDocumentSnapshotX on Future<DocumentSnapshot<Map<String, dynamic>>> {
  /// Get the document data as an object of type [T].
  Future<T> parse<T>(T Function(DocumentSnapshot<Map<String, dynamic>>) parser) async {
    return then((snapshot) {
      if (!snapshot.exists) {
        throw Exception('Document does not exist: ${snapshot.reference.path}');
      }

      return parser(snapshot);
    });
  }
}

extension StreamDocumentSnapshotX on Stream<DocumentSnapshot<Map<String, dynamic>>> {
  /// Continuously get the latest Firestore document.
  ///
  /// The result is mapped to an object of type [T] using [parser].
  Stream<T> parse<T>(T Function(DocumentSnapshot<Map<String, dynamic>>) parser) {
    return map((snapshot) {
      if (!snapshot.exists) {
        throw Exception('Document does not exist: ${snapshot.reference.path}');
      }

      return parser(snapshot);
    });
  }
}
