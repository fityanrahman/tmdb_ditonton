import 'dart:async';

import 'package:ditonton_core/analytics/crashlytics_service.dart';
import 'package:flutter/foundation.dart';

Future<void> setupCrashlytics(CrashlyticsService crashlytics) async {
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (previousOnError != null) {
      previousOnError(details);
    } else {
      FlutterError.presentError(details);
    }
    unawaited(crashlytics.recordFlutterFatalError(details));
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(crashlytics.recordError(error, stack, fatal: true));
    return true;
  };
}
