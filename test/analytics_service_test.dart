import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:solid_flutter/src/analytics_service.dart';
import 'package:solid_flutter/src/get_it.dart';

late BuildContext _currentContext;

class _App extends StatelessWidget {
  const _App();

  @override
  Widget build(BuildContext context) {
    _currentContext = context;

    return MaterialApp(
      routes: {
        '/': (context) => const _FirstPage(),
        '/testRoute': (context) => const _SecondPage(),
      },
      navigatorObservers: [
        AnalyticsObserver(),
      ],
    );
  }
}

class _FirstPage extends StatelessWidget {
  const _FirstPage();

  @override
  Widget build(BuildContext context) {
    _currentContext = context;

    return Container();
  }
}

class _SecondPage extends StatelessWidget {
  const _SecondPage();

  @override
  Widget build(BuildContext context) {
    _currentContext = context;

    return Container();
  }
}

void main() {
  setUp(() => registerServicesForTesting());
  tearDown(() => unregisterServices());

  const app = _App();

  group('AnalyticsObserver calls firebase analytics with the correct path -', () {
    testWidgets('when the app launches', (WidgetTester tester) async {
      final analytics = getAndRegisterAnalyticsService().instance!;

      tester.pumpWidget(app);

      // Also test that the screen class is correct.
      verify(analytics.setCurrentScreen(screenName: '/', screenClassOverride: 'Flutter'));
    });
    testWidgets('when pushing a new route', (WidgetTester tester) async {
      final analytics = getAndRegisterAnalyticsService().instance!;

      tester.pumpWidget(app);

      // A push technically occurs when the app is launched.
      verify(analytics.setCurrentScreen(screenName: '/', screenClassOverride: 'Flutter'));

      Navigator.of(_currentContext).pushNamed('/testRoute');

      verify(analytics.setCurrentScreen(screenName: '/testRoute'));
    });

    testWidgets('when replacing a route', (WidgetTester tester) async {
      final analytics = getAndRegisterAnalyticsService().instance!;

      tester.pumpWidget(app);

      Navigator.of(_currentContext).pushReplacementNamed('/testRoute');

      verify(analytics.setCurrentScreen(screenName: '/testRoute'));
    });

    testWidgets('when popping a route', (WidgetTester tester) async {
      final analytics = getAndRegisterAnalyticsService().instance!;

      tester.pumpWidget(app);

      Navigator.of(_currentContext).pushReplacementNamed('/testRoute');

      verify(analytics.setCurrentScreen(screenName: '/testRoute'));

      Navigator.of(_currentContext).pop();

      // Called once on start, and then again when going back.
      verify(analytics.setCurrentScreen(screenName: '/'));
    });
  });
}
