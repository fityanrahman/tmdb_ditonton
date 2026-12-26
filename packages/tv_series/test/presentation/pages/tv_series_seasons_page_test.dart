import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_seasons_page.dart';
import 'package:ditonton_tv_series/presentation/widgets/tv_series_season_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';

void main() {
  Widget _makeTestableWidget(Widget body) {
    return MaterialApp(
      home: body,
    );
  }

  testWidgets('Page should display all seasons', (WidgetTester tester) async {
    await tester.pumpWidget(
      _makeTestableWidget(TvSeriesSeasonsPage(seasons: testSeasons)),
    );

    expect(find.text('All Seasons'), findsOneWidget);
    expect(find.byType(TvSeriesSeasonItem), findsNWidgets(testSeasons.length));
  });

  testWidgets('Season item should display season details',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _makeTestableWidget(TvSeriesSeasonsPage(seasons: testSeasons)),
    );

    expect(find.text('Season 1'), findsOneWidget);
    expect(find.text('2008'), findsOneWidget);
    expect(find.text('7 Episodes'), findsOneWidget);
    expect(find.text('Season 1 overview'), findsOneWidget);
    expect(find.text('Season 5'), findsOneWidget);
    expect(find.text('2013'), findsOneWidget);
    expect(find.text('16 Episodes'), findsOneWidget);
    expect(find.text('Season 5 overview'), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNWidgets(testSeasons.length));
  });

  testWidgets('Page should display empty message when there are no seasons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _makeTestableWidget(TvSeriesSeasonsPage(seasons: const [])),
    );

    expect(find.text('No seasons available'), findsOneWidget);
    expect(find.byType(TvSeriesSeasonItem), findsNothing);
  });
}
