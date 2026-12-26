import 'dart:async';

import 'package:ditonton_core/analytics/analytics_service.dart';
import 'package:flutter/widgets.dart';

class AnalyticsRouteObserver extends NavigatorObserver {
  AnalyticsRouteObserver(this._analytics);

  final AnalyticsService _analytics;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    final routeName = topRoute.settings.name;
    if (routeName == null || routeName.isEmpty) return;

    unawaited(
      _analytics.logScreenView(
        _normalizeScreenName(routeName),
        screenClass: topRoute is PageRoute
            ? topRoute.runtimeType.toString()
            : null,
      ),
    );
  }

  String _normalizeScreenName(String routeName) {
    if (routeName == Navigator.defaultRouteName) {
      return 'home';
    }
    return routeName.replaceFirst(RegExp(r'^/'), '');
  }
}
