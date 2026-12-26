abstract class AnalyticsService {
  Future<void> logEvent(String name, {Map<String, Object>? parameters});

  Future<void> logScreenView(String screenName, {String? screenClass});

  Future<void> setUserId(String? id);

  Future<void> setUserProperty({required String name, required String? value});

  Future<void> setAnalyticsCollectionEnabled(bool enabled);
}

class NoopAnalyticsService implements AnalyticsService {
  const NoopAnalyticsService();

  @override
  Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {}

  @override
  Future<void> logScreenView(String screenName, {String? screenClass}) async {}

  @override
  Future<void> setUserId(String? id) async {}

  @override
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {}

  @override
  Future<void> setAnalyticsCollectionEnabled(bool enabled) async {}
}
