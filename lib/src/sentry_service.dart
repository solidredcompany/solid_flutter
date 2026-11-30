import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:solid_flutter/solid_flutter.dart';
import 'package:solid_flutter/src/logger.dart';

class SentryOutput extends LogOutput {
  @override
  Future<void> output(OutputEvent event) async {
    final original = event.origin;

    final error = original.error;

    String? correlationId;
    String errorMessage = original.message;

    if (error is ApiException) {
      errorMessage += '\nERROR:\n';

      final parsedError = parseApiException(error);

      if (parsedError is ExceptionWithID) {
        correlationId = parsedError.id;
        errorMessage += parsedError.exception;
      } else {
        errorMessage += parsedError as String;
      }
    }

    if (event.level.index >= Level.warning.index) {
      if (error is FlutterErrorDetails) {
        throw UnsupportedError(
          'FlutterErrorDetails should not be handled by the logger when using'
          'SentryOutput. Please remove the custom FlutterError.onError and let'
          'Sentry handle it automatically.',
        );
      } else {
        final level = switch (event.level) {
          Level.warning => SentryLevel.warning,
          Level.error => SentryLevel.error,
          _ => SentryLevel.fatal,
        };

        void configureScope(Scope scope) {
          scope.level = level;
          if (correlationId != null) scope.setTag('correlation_id', correlationId);
        }

        if (error == null) {
          // captureException drops events without an exception, so send
          // logs without an error object as messages.
          await Sentry.captureMessage(errorMessage, level: level, withScope: configureScope);
        } else {
          await Sentry.captureException(
            error,
            stackTrace: original.stackTrace,
            message: SentryMessage(errorMessage),
            withScope: configureScope,
          );
        }
      }
    } else {
      final logger = Sentry.logger;
      final lines = event.lines.join('\n');

      switch (event.level) {
        case Level.trace:
          logger.trace(lines);
        case Level.debug:
          logger.debug(lines);
        case Level.info:
          logger.info(lines);
        case Level.warning:
        case Level.error:
        case Level.fatal:
          throw UnimplementedError('Logs at level "warning" and above should be sent to Sentry as exceptions.');
        case Level.all:
        case Level.off:
        // ignore: deprecated_member_use
        case Level.nothing:
        // ignore: deprecated_member_use
        case Level.verbose:
        // ignore: deprecated_member_use
        case Level.wtf:
          throw UnimplementedError();
      }
    }
  }
}
