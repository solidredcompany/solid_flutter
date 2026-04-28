import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod/riverpod.dart';
import 'package:solid_flutter/solid_flutter.dart';
import 'package:solid_flutter/src/logger.dart';

final firebaseAnalyticsRepositoryProvider = Provider<FirebaseAnalyticsRepository>((ref) {
  return FirebaseAnalyticsRepository();
});

/// Wrapper for [FirebaseAnalytics].
class FirebaseAnalyticsRepository {
  /// Get an instance of [FirebaseAnalytics].
  ///
  /// null is also returned on Linux (if not web on linux), where Firebase is not supported.
  FirebaseAnalytics? get instance =>(!kIsWeb && defaultTargetPlatform == TargetPlatform.linux) ? null : FirebaseAnalytics.instance;
}

/// Observer to track app screens.
class AnalyticsObserver extends NavigatorObserver {
  AnalyticsObserver(this.analyticsService);

  final FirebaseAnalyticsRepository analyticsService;

  final log = getLogger('AnalyticsObserver');

  void _sendScreenView(PageRoute<dynamic> route) {
    final newRouteName = route.settings.name;
    
    if (newRouteName?.isNotEmpty ?? false) {
      log.d('Navigating to screen: $newRouteName');
      analyticsService.instance?.logScreenView(screenName: newRouteName);
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) {
      _sendScreenView(route);
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) {
      _sendScreenView(newRoute);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute is PageRoute && route is PageRoute) {
      _sendScreenView(previousRoute);
    }
  }
}
