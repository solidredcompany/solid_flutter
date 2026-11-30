import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:logger/logger.dart';
import 'package:riverpod/riverpod.dart';
import 'package:solid_flutter/src/crashlytics_service.dart';
import 'package:solid_flutter/src/api_exception.dart';
import 'package:solid_flutter/src/extensions.dart';

export 'package:logger/logger.dart' show Logger, Level;

class SimpleLogPrinter extends LogPrinter {
  final String? className;
  final bool includeMethodName;

  SimpleLogPrinter(
    this.className, [
    this.includeMethodName = true,
  ]);

  // Colors from this table:
  // https://gist.github.com/fnky/458719343aabd01cfb17a3a4f7296797#256-colors
  static final levelColors = {
    Level.trace: const AnsiColor.fg(240),
    Level.debug: const AnsiColor.fg(247),
    Level.info: const AnsiColor.fg(12),
    Level.warning: const AnsiColor.fg(208),
    Level.error: const AnsiColor.fg(196),
    Level.fatal: const AnsiColor.fg(199),
  };

  @override
  List<String> log(LogEvent event) {
    final color = levelColors[event.level];
    final methodName = includeMethodName ? _getMethodName() : '';

    final methodNameSection = methodName.isNotEmpty ? ' | $methodName' : '';
    var stackTrace = event.stackTrace;
    final error = event.error;

    var output = '';
    if (className?.isNotEmpty ?? false || methodNameSection.isNotEmpty) {
      output += '$className$methodNameSection - ';
    }

    output += event.message;

    if (error != null) {
      late final finalError = switch (error) {
        ApiException _ => parseApiException(error),
        DioException _ => _dioError(error.toString(), error),
        _ => error,
      };

      output += '\nERROR:\n$finalError';
    }

    if (event.level == Level.error && stackTrace == null) {
      stackTrace = StackTrace.current;
    }

    if (stackTrace != null) {
      output += '\nSTACKTRACE:\n$stackTrace';
    }

    final result = <String>[];

    // Add intentation to all but first line, and colorize lines if not in release mode.
    final lines = output.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];

      final indent = i == 0 ? '' : ' ' * 14;

      // Split lines that are too long to be printed as one line.
      RegExp('.{1,900}').allMatches(line).forEach((match) {
        result.add(
          !kDebugMode ? match.group(0)! : indent + color!(match.group(0)!),
        );
      });
    }

    return result;
  }

  String _getMethodName() {
    if (className?.isEmpty ?? true) {
      return '';
    }

    final currentStack = StackTrace.current;
    final formattedStacktrace = _formatStackTrace(currentStack, 3);

    final realFirstLine = formattedStacktrace?.firstWhere((line) => line.contains(className!), orElse: () => '');

    final methodName = realFirstLine?.replaceAll('$className.', '');
    return methodName ?? '';
  }
}

final _stackTraceRegex = RegExp(r'#[0-9]+[\s]+(.+) \(([^\s]+)\)');

List<String>? _formatStackTrace(StackTrace stackTrace, int methodCount) {
  final lines = stackTrace.toString().split('\n');

  final formatted = <String>[];
  var count = 0;
  for (final line in lines) {
    final match = _stackTraceRegex.matchAsPrefix(line);
    if (match != null) {
      if (match.group(2)!.startsWith('package:logger')) {
        continue;
      }
      final newLine = ('${match.group(1)}');
      formatted.add(newLine.replaceAll('<anonymous closure>', '()'));
      if (++count == methodCount) {
        break;
      }
    } else {
      formatted.add(line);
    }
  }

  if (formatted.isEmpty) {
    return null;
  } else {
    return formatted;
  }
}

class MultipleLoggerOutput extends LogOutput {
  final List<LogOutput> logOutputs;
  MultipleLoggerOutput(this.logOutputs);

  @override
  void output(OutputEvent event) {
    for (final logOutput in logOutputs) {
      try {
        logOutput.output(event);
      } catch (e) {
        if (kDebugMode) {
          print('Log output failed:\n$e');
        }
      }
    }
  }
}

class LevelLogFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    return event.level.index >= level!.index;
  }
}

class CustomLoggerConfig {
  static LogOutput crashReportingProvider = CrashlyticsOutput();
}

/// Get a logger for the specified [className].
///
/// [className] does not have to be a class, but should be a string that
/// identifies where the log comes from.
///
/// [extraOutput] can be used to specify additional locations that the output
/// should be sent to. This is typically done during testing, to be able to
/// read the output.
///
/// By default, crash reports are sent to Firebase Crashlytics, but that can be
/// overridden by setting [CustomLoggerConfig.crashReportingProvider] to a
/// different implementation of [LogOutput].
Logger getLogger(String className, [List<LogOutput>? extraOutput]) {
  return Logger(
    filter: LevelLogFilter(),
    printer: SimpleLogPrinter(className),
    output: MultipleLoggerOutput([
      if (!kReleaseMode) DevConsoleOutput(),
      CustomLoggerConfig.crashReportingProvider,
      ...?extraOutput,
    ]),
  );
}

// Created on first use, like the loggers from [getLogger], so it picks up
// [CustomLoggerConfig.crashReportingProvider] as long as that is set at startup.
Logger _providerLogger = Logger(
  filter: LevelLogFilter(),
  printer: SimpleLogPrinter(null, false),
  output: MultipleLoggerOutput([
    if (!kReleaseMode) DevConsoleOutput(),
    CustomLoggerConfig.crashReportingProvider,
  ]),
);

class DevConsoleOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    // ignore: avoid_print
    event.lines.forEach(print);
  }
}

/// Logger for Riverpod providers.
///
/// This logs all changes to providers, and all errors that are caught by
/// providers.
///
/// [ApiException]s are handled specially, and are logged with the correct
/// severity.
final class ProviderLogger extends ProviderObserver {
  @override
  void didAddProvider(
    ProviderObserverContext context,
    Object? value,
  ) {
    _providerLogger.d('${_name(context.provider)} Created');
  }

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    _handleError(context.provider, error, stackTrace);
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (newValue is AsyncError) {
      _handleError(context.provider, newValue.error, newValue.stackTrace);
      return;
    }

    _providerLogger.d('${_name(context.provider)} Updated');
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    _providerLogger.d('${_name(context.provider)} Disposed');
  }

  String _name(ProviderBase<Object?> provider) {
    return provider.name ?? provider.runtimeType.toString();
  }

  /// Handle an error from a provider.
  ///
  /// If the error is an [ApiException) {it will be logged with the correct
  /// severity.
  void _handleError(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
  ) {
    if (error is ProviderCancelledException) {
      _providerLogger.d('${_name(provider)} Cancelled');
      return;
    }

    final message = '${_name(provider)} Failed';

    _providerLogger.logError(message, error, stackTrace);
  }
}

extension LoggerExtension on Logger {
  /// Log an error with the correct severity, depending on the error type.
  ///
  /// If the error is an [ApiException) {it will be logged with additional
  /// information, such as the request ID.
  void logError(String message, Object error, StackTrace stackTrace) {
    if (error is ProviderException) {
      // The provider didn't fail directly, but instead depends on a failed provider.
      // The error was therefore already logged.
      d('$message - Not logging, as the error is from a dependent provider.', error: error, stackTrace: stackTrace);
      return;
    }

    if (error is ApiException) {
      final finalError = parseApiException(error);

      return switch (error.severity) {
        // No reason to clutter the logs with stack traces for expected errors.
        ApiExceptionSeverity.expected => i(message, error: finalError),
        ApiExceptionSeverity.nonCritical => w(message, error: finalError, stackTrace: error.stackTrace),
        ApiExceptionSeverity.critical => e(message, error: finalError, stackTrace: error.stackTrace),
      };
    }

    if (error is Error && error.stackTrace != null) {
      stackTrace = error.stackTrace!;
    }

    // Log connection errors as info, as they are expected.
    // This is primarily to catch errors from Firebase Remote Config. They don't document their errors well,
    // so this is the best way I have found to identify that specific error.
    if (error is PlatformException && (error.message?.contains('Unable to connect to the server') ?? false)) {
      return i(message, error: error, stackTrace: stackTrace);
    }

    // Treat all unknown errors as critical.
    // If it turns out that a non critical error is logged here, it should be
    // identified and treated appropriately.
    e(message, error: error, stackTrace: stackTrace);
  }
}

/// Parse an [ApiException] and extract the content.
///
/// Returns either an ExceptionWithID (for Dio errors) or a string representation
/// of the exception (for Firebase and unknown).
Object parseApiException(ApiException exception) {
  final rawException = exception.rawException;

  return switch (rawException) {
    DioException() => _dioError(exception.toString(), rawException),
    FirebaseException() => '$exception ${(rawException).message ?? ''}',
    _ => exception.toString(),
  };
}

/// Add dio specific information to the error message.
ExceptionWithID _dioError(String exceptionString, DioException exception) {
  if (exception.response != null) {
    exceptionString += '\nStatus Code: ${exception.response!.statusCode}';
  }

  if (exception.response?.data != null) {
    exceptionString += '\n${exception.response!.data}';
  } else {
    exceptionString += '\n$exception\n(No response data)';
  }

  final requestId = exception.requestOptions.headers['X-Request-ID'];

  return ExceptionWithID(exceptionString, requestId);
}
