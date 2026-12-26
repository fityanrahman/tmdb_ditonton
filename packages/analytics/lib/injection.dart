import 'package:ditonton_analytics/src/analytics_route_observer.dart';
import 'package:ditonton_analytics/src/firebase_analytics_service.dart';
import 'package:ditonton_analytics/src/firebase_crashlytics_service.dart';
import 'package:ditonton_core/analytics/analytics_service.dart';
import 'package:ditonton_core/analytics/crashlytics_service.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:get_it/get_it.dart';

void registerAnalyticsModule(GetIt locator) {
  locator.registerLazySingleton<AnalyticsService>(
    () => FirebaseAnalyticsService(FirebaseAnalytics.instance),
  );
  locator.registerLazySingleton<CrashlyticsService>(
    () => FirebaseCrashlyticsService(FirebaseCrashlytics.instance),
  );
  locator.registerLazySingleton<AnalyticsRouteObserver>(
    () => AnalyticsRouteObserver(locator<AnalyticsService>()),
  );
}
