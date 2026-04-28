import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:riverpod/riverpod.dart';
import 'package:solid_flutter/solid_flutter.dart';
import 'package:solid_flutter/src/logger.dart';

// TODO: Rename to repository and provider FirebaseCrashlytics.instance as a parameter.
final crashlyticsServiceProvider = Provider<CrashlyticsService>((ref) {
  return CrashlyticsService();
});

/// Wrapper for Firebase Crashlytics.
class CrashlyticsService {
  /// Returns an instance of [FirebaseCrashlytics].
  ///
  /// Null will be returned if the app is running on the web or on Linux.
  FirebaseCrashlytics? get instance =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.linux ? null : FirebaseCrashlytics.instance;

  /// Add the current UserID to future logs.
  Future<void> identifyUser(String userId) async {
    await instance?.setUserIdentifier(userId);
  }

  /// Remove the current UserID from future logs.
  Future<void> clearUser() async {
    await instance?.setUserIdentifier('');
  }
}

/// Send logs to Firebase Crashlytics.
class CrashlyticsOutput extends LogOutput {
  // TODO: Figure out how to access CrashlyticsService using Riverpod.
  final CrashlyticsService _crashlyticsService = CrashlyticsService();

  @override
  Future<void> output(OutputEvent event) async {
    final original = event.origin;

    final error = original.error;

    String errorMessage = original.message;

    if (error is ApiException) {
      errorMessage += '\nERROR:\n';

      final parsedError = parseApiException(error);

      if (parsedError is ExceptionWithID) {
        _crashlyticsService.instance?.setCustomKey('ID', parsedError.id);
        errorMessage += parsedError.exception;
      } else {
        errorMessage += parsedError as String;
      }
    }

    // Report error to Crashlytics if level is above or equal to `warning`.
    // Otherwise, just log the message.
    if (event.level.index >= Level.warning.index) {
      if (error is FlutterErrorDetails) {
        await _crashlyticsService.instance?.recordFlutterFatalError(
          error,
        );
      } else {
        await _crashlyticsService.instance?.recordError(
          error,
          original.stackTrace,
          reason: errorMessage,
          // Warning logs are recorded as non-fatal errors.
          fatal: event.level == Level.error,
          // Print details if crashlytics collection is enabled in debug mode.
          // This is typically used for testing that crashlytics is working.
          printDetails: kDebugMode && _crashlyticsService.instance?.isCrashlyticsCollectionEnabled == true,
        );
      }
    } else {
      await _crashlyticsService.instance?.log(event.lines.join('\n'));
    }
  }
}
