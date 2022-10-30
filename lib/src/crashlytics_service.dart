import 'dart:io';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:solid_flutter/src/get_it.dart';

/// Wrapper for Firebase Crashlytics.
class CrashlyticsService {
  /// Returns an instance of [FirebaseCrashlytics].
  ///
  /// Null will be returned if the app is running on the web or on Linux.
  FirebaseCrashlytics? get instance =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.linux ? null : FirebaseCrashlytics.instance;
}

/// Send logs to Firebase Crashlytics.
class CrashlyticsOutput extends LogOutput {
  final CrashlyticsService _crashlyticsService = locator<CrashlyticsService>();

  @override
  void output(OutputEvent event) {
    // Don't log error if in debug mode, except if running tests.
    if (kDebugMode && (kIsWeb || !Platform.environment.containsKey('FLUTTER_TEST'))) return;

    final errorStart = event.lines.indexWhere((e) => e.contains('ERROR:'));
    final stackTraceStart = event.lines.indexWhere((e) => e.contains('STACKTRACE:'));

    List<String> errorLines;
    List<String> stackTrace;

    try {
      // Add one to get the actual start, and not the headings.
      errorLines = event.lines.sublist(errorStart + 1, stackTraceStart);
      stackTrace = event.lines.sublist(stackTraceStart + 1);
    } catch (e) {
      errorLines = [];
      stackTrace = [];
    }

    // Report error to Crashlytics if level is above or equal to `error`.
    // Otherwise, just log the message.
    if (event.level.index >= Level.error.index) {
      _crashlyticsService.instance?.recordError(
        errorLines.join('\n'),
        StackTrace.fromString(stackTrace.join('\n')),
        reason: event.lines[0],
        fatal: true,
      );
    } else {
      _crashlyticsService.instance?.log(event.lines.join('\n'));
    }
  }
}
