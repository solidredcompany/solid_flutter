import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';

@Deprecated('Use ApiExceptionSeverity instead')
typedef HttpErrorSeverity = ApiExceptionSeverity;

@Deprecated('Use ApiException instead')
typedef HttpException = ApiException;

enum ApiExceptionSeverity {
  /// An expected or temporary exception, usually caused by the user.
  ///
  /// For example, a user trying to log in with the wrong password, or an issue
  /// with the user's internet connection.
  ///
  /// These errors are logged, but not reported to Crashlytics.
  expected,

  /// An unexpected exception, but not critical.
  ///
  /// Most errors should be logged as this severity, unless they cause the app
  /// to crash or become unusable.
  ///
  /// These errors are logged and reported to Crashlytics as a non-critical
  /// exception.
  nonCritical,

  /// A critical exception.
  ///
  /// This is an exception that causes the app to crash or become unusable. This
  /// should be very rare; an exception is usually only critical if it is caught in
  /// `main` by the Dart or Flutter exception handlers.
  ///
  /// These errors are logged and reported to Crashlytics as a critical exception.
  critical,
}

/// Base class for exeptions caused by API requests.
abstract class ApiException implements Exception {
  ApiException(this.rawException, [this._stackTrace]);

  /// The unparsed exception.
  ///
  /// If it's either a [DioException] or a [FirebaseException], the logger will
  /// extract the relevant information and log it.
  final Object? rawException;

  /// The stack trace of the exception.
  ///
  /// If this is null, The stack trace from the [DioException] or
  /// [FirebaseException]. If both are null, the current stack trace will be
  /// used.
  final StackTrace? _stackTrace;

  @Deprecated('Use rawException instead')
  Object? get rawError => rawException;

  /// The severity of the exception.
  ApiExceptionSeverity get severity;

  /// The stack trace of the exception.
  ///
  /// Will be, in order of preference:
  /// - The stack trace provided when the exception was created.
  /// - The stack trace from the [DioException] or [FirebaseException].
  /// - The current stack trace.
  StackTrace get stackTrace {
    if (_stackTrace != null) {
      return _stackTrace!;
    }

    return switch (rawException) {
      DioException() => (rawException as DioException).stackTrace,
      FirebaseException() => (rawException as FirebaseException).stackTrace ?? StackTrace.current,
      _ => StackTrace.current
    };
  }

  /// A string representation of the exception.
  ///
  /// This should be a short, human-readable description of the exception. It should
  /// not include the stack trace or [rawException] as this is handled by the
  /// logger.
  @override
  String toString();
}

/// A string representation of an exception with an identifier, such as a correlation ID.
///
/// The logger will deconstruct this exception and log the ID separately from
/// the exception.
class ExceptionWithID {
  ExceptionWithID(this.exception, this.id);

  final String exception;
  final String id;

  @override
  String toString() => '$exception (ID: $id)';
}
