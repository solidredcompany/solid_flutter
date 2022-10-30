import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:mockito/mockito.dart';
import 'package:solid_flutter/solid_flutter.dart';
import 'package:solid_flutter/src/get_it.dart';


/// Keep track of all log outputs during a test.
///
/// The list is cleared after each test.
final List<OutputEvent> _logOutputs = [];

void main() {
  setUp(() => registerServicesForTesting());
  tearDown(() {
    unregisterServices();
    _logOutputs.clear();
  });

  test('Logger has the correct format', () {
    TestClass().doInfoLog();

    expect(_logOutputs.first.level, equals(Level.info));
    // Check with `contains`, since the color of the log adds some extra stuff on each end.
    expect(_logOutputs.first.lines.first, contains('TestClass | doInfoLog - This is an info log'));

    TestClass().doErrorLog();
    expect(_logOutputs.last.level, equals(Level.error));
    expect(_errorOutputMatcher(_logOutputs.last.lines), equals(true));
  });

  test('Logging an error calls firebase crashlytics with the correct parameters', () {
    final crashlytics = getAndRegisterCrashlyticsService().instance!;

    verifyNever(crashlytics.recordError(any, any));

    TestClass().doInfoLog();
    verifyNever(crashlytics.recordError(any, any));

    TestClass().doErrorLog();
    final stackTrace = verify(
      crashlytics.recordError(
        contains('Exception: Test exception'),
        captureAny,
        reason: contains('TestClass | doErrorLog - This is an error log'),
        information: [],
        printDetails: null,
        fatal: true,
      ),
    ).captured.first as StackTrace;

    final expectedStackTraceLines = [
      'Line 1',
      'Line 2',
    ];

    final realStackTraceLines = stackTrace.toString().split('\n');

    expect(realStackTraceLines.length, equals(expectedStackTraceLines.length));

    for (var i = 0; i < expectedStackTraceLines.length; i++) {
      expect(realStackTraceLines[i], contains(expectedStackTraceLines[i]));
    }
  });
}

bool _errorOutputMatcher(List<String> lines) {
  final expected = [
    'TestClass | doErrorLog - This is an error log',
    'ERROR:',
    'Exception: Test exception',
    'STACKTRACE:',
    'Line 1',
    'Line 2',
  ];

  if (lines.length != expected.length) {
    return false;
  }

  for (var i = 0; i < lines.length; i++) {
    if (!lines[i].contains(expected[i])) {
      return false;
    }
  }
  return true;
}

class TestClass {
  final _log = getLogger('TestClass', [_TestOutput()]);

  void doInfoLog() {
    _log.i('This is an info log');
  }

  void doErrorLog() {
    _log.e('This is an error log', Exception('Test exception'), StackTrace.fromString('Line 1\nLine 2'));
  }
}

class _TestOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    _logOutputs.add(event);
  }
}

