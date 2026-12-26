import 'package:flutter/foundation.dart';

abstract class CrashlyticsService {
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  });

  Future<void> recordFlutterFatalError(FlutterErrorDetails details);

  Future<void> setCrashlyticsCollectionEnabled(bool enabled);

  Future<void> setUserId(String? id);

  Future<void> setCustomKey(String key, Object value);

  Future<void> log(String message);
}

class NoopCrashlyticsService implements CrashlyticsService {
  const NoopCrashlyticsService();

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) async {}

  @override
  Future<void> recordFlutterFatalError(FlutterErrorDetails details) async {}

  @override
  Future<void> setCrashlyticsCollectionEnabled(bool enabled) async {}

  @override
  Future<void> setUserId(String? id) async {}

  @override
  Future<void> setCustomKey(String key, Object value) async {}

  @override
  Future<void> log(String message) async {}
}
