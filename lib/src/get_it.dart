import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:solid_flutter/solid_flutter.dart';

@GenerateNiceMocks([
  MockSpec<CrashlyticsService>(onMissingStub: OnMissingStub.returnDefault),
  MockSpec<FirebaseCrashlytics>(onMissingStub: OnMissingStub.returnDefault),
  MockSpec<AnalyticsService>(onMissingStub: OnMissingStub.returnDefault),
  MockSpec<FirebaseAnalytics>(onMissingStub: OnMissingStub.returnDefault),
])
import 'get_it.mocks.dart';

final locator = GetIt.instance;

void registerServices() {
  locator.registerLazySingleton(() => CrashlyticsService());
  locator.registerLazySingleton(() => AnalyticsService());
}

void _removeRegistrationIfExist<T extends Object>() {
  if (locator.isRegistered<T>()) {
    locator.unregister<T>();
  }
}

Future<void> registerServicesForTesting() async {
  getAndRegisterCrashlyticsService();
  getAndRegisterAnalyticsService();
}

void unregisterServices() {
  locator.unregister<CrashlyticsService>();
}

CrashlyticsService getAndRegisterCrashlyticsService() {
  _removeRegistrationIfExist<CrashlyticsService>();
  final service = MockCrashlyticsService();

  when(service.instance).thenReturn(MockFirebaseCrashlytics());

  locator.registerLazySingleton<CrashlyticsService>(() => service);
  return service;
}

MockAnalyticsService getAndRegisterAnalyticsService() {
  _removeRegistrationIfExist<AnalyticsService>();
  final service = MockAnalyticsService();

  when(service.instance).thenReturn(MockFirebaseAnalytics());

  locator.registerLazySingleton<AnalyticsService>(() => service);
  return service;
}
