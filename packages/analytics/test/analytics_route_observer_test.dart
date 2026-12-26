import 'package:ditonton_analytics/analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingAnalyticsService implements AnalyticsService {
  final List<String> screenViews = [];

  @override
  Future<void> logScreenView(String screenName, {String? screenClass}) async {
    screenViews.add(screenName);
  }

  @override
  Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {}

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

Route<void> _route(String? name) {
  return MaterialPageRoute<void>(
    builder: (_) => const SizedBox.shrink(),
    settings: RouteSettings(name: name),
  );
}

void main() {
  late RecordingAnalyticsService analytics;
  late AnalyticsRouteObserver observer;

  setUp(() {
    analytics = RecordingAnalyticsService();
    observer = AnalyticsRouteObserver(analytics);
  });

  test('logs screen name without leading slash when top route changes',
      () async {
    observer.didChangeTop(_route('/detail-movie'), null);
    await Future<void>.delayed(Duration.zero);

    expect(analytics.screenViews, ['detail-movie']);
  });

  test('maps default route to home', () async {
    observer.didChangeTop(_route(Navigator.defaultRouteName), null);
    await Future<void>.delayed(Duration.zero);

    expect(analytics.screenViews, ['home']);
  });

  test('ignores routes without a name', () async {
    observer.didChangeTop(_route(null), null);
    await Future<void>.delayed(Duration.zero);

    expect(analytics.screenViews, isEmpty);
  });

  test('logs screen when returning to previous top route', () async {
    observer.didChangeTop(_route('/search'), _route('/detail-movie'));
    await Future<void>.delayed(Duration.zero);

    expect(analytics.screenViews, ['search']);
  });

  test('logs replaced top route', () async {
    observer.didChangeTop(_route('/watchlist-movie'), _route('/search'));
    await Future<void>.delayed(Duration.zero);

    expect(analytics.screenViews, ['watchlist-movie']);
  });
}
