import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/tv_series_detail.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_list/tv_series.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_detail_page.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_seasons_page.dart';
import 'package:ditonton_tv_series/presentation/provider/tv_series_detail_notifier.dart';
import 'package:ditonton_tv_series/presentation/widgets/tv_series_season_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';
import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockTvSeriesDetailNotifier mockNotifier;

  setUp(() {
    mockNotifier = MockTvSeriesDetailNotifier();
  });

  Widget _makeTestableWidget(Widget body) {
    return ChangeNotifierProvider<TvSeriesDetailNotifier>.value(
      value: mockNotifier,
      child: MaterialApp(
        home: body,
        onGenerateRoute: (settings) {
          if (settings.name == TvSeriesSeasonsPage.ROUTE_NAME) {
            return MaterialPageRoute(
              builder: (_) => TvSeriesSeasonsPage(
                seasons: settings.arguments as List<Season>,
              ),
              settings: settings,
            );
          }
          return null;
        },
      ),
    );
  }

  void _arrangeLoaded(TvSeriesDetail tvSeries) {
    when(mockNotifier.tvSeriesState).thenReturn(RequestState.Loaded);
    when(mockNotifier.tvSeries).thenReturn(tvSeries);
    when(mockNotifier.recommendationState).thenReturn(RequestState.Loaded);
    when(mockNotifier.tvSeriesRecommendations).thenReturn(<TvSeries>[]);
  }

  testWidgets(
      'Watchlist button should display add icon when tv series not added to watchlist',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetail);
    when(mockNotifier.isAddedToWatchlist).thenReturn(false);

    final watchlistButtonIcon = find.byIcon(Icons.add);

    await tester.pumpWidget(_makeTestableWidget(TvSeriesDetailPage(id: 1)));

    expect(watchlistButtonIcon, findsOneWidget);
  });

  testWidgets(
      'Watchlist button should display check icon when tv series is added to watchlist',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetail);
    when(mockNotifier.isAddedToWatchlist).thenReturn(true);

    final watchlistButtonIcon = find.byIcon(Icons.check);

    await tester.pumpWidget(_makeTestableWidget(TvSeriesDetailPage(id: 1)));

    expect(watchlistButtonIcon, findsOneWidget);
  });

  testWidgets(
      'Watchlist button should display Snackbar when added to watchlist',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetail);
    when(mockNotifier.isAddedToWatchlist).thenReturn(false);
    when(mockNotifier.watchlistMessage).thenReturn('Added to Watchlist');

    final watchlistButton = find.byType(FilledButton);

    await tester.pumpWidget(_makeTestableWidget(TvSeriesDetailPage(id: 1)));

    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(watchlistButton);
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Added to Watchlist'), findsOneWidget);
  });

  testWidgets(
      'Watchlist button should display AlertDialog when add to watchlist failed',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetail);
    when(mockNotifier.isAddedToWatchlist).thenReturn(false);
    when(mockNotifier.watchlistMessage).thenReturn('Failed');

    final watchlistButton = find.byType(FilledButton);

    await tester.pumpWidget(_makeTestableWidget(TvSeriesDetailPage(id: 1)));

    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(watchlistButton);
    await tester.pump();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
  });

  testWidgets('Should display last season section with last season item',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetailWithSeasons);
    when(mockNotifier.isAddedToWatchlist).thenReturn(false);

    await tester.pumpWidget(_makeTestableWidget(TvSeriesDetailPage(id: 1)));

    expect(find.text('Last season'), findsOneWidget);
    expect(find.text('Season 5'), findsOneWidget);
    expect(find.text('Season 1'), findsNothing);
    expect(find.text('2013'), findsOneWidget);
    expect(find.text('16 Episodes'), findsOneWidget);
    expect(find.text('Season 5 overview'), findsOneWidget);

    final seasonItemFinder = find.byType(TvSeriesSeasonItem);
    expect(seasonItemFinder, findsOneWidget);

    final seasonItem = tester.widget<TvSeriesSeasonItem>(seasonItemFinder);
    expect(seasonItem.season.name, 'Season 5');
    expect(seasonItem.season.posterPath, '/season5.jpg');

    expect(
      find.descendant(
        of: seasonItemFinder,
        matching: find.byType(CachedNetworkImage),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Should not display last season section when seasons is empty',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetail);
    when(mockNotifier.isAddedToWatchlist).thenReturn(false);

    await tester.pumpWidget(_makeTestableWidget(TvSeriesDetailPage(id: 1)));

    expect(find.text('Last season'), findsNothing);
    expect(find.text('View All Season'), findsNothing);
  });

  testWidgets(
      'Should navigate to all seasons page and display all seasons when View All Season is pressed',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetailWithSeasons);
    when(mockNotifier.isAddedToWatchlist).thenReturn(false);

    await tester.pumpWidget(_makeTestableWidget(TvSeriesDetailPage(id: 1)));

    final viewAllButton = find.text('View All Season');
    expect(viewAllButton, findsOneWidget);

    await tester.ensureVisible(viewAllButton);
    await tester.pump();
    await tester.tap(viewAllButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(TvSeriesSeasonsPage), findsOneWidget);
    expect(find.text('All Seasons'), findsOneWidget);
    expect(find.text('Season 1'), findsOneWidget);
    expect(find.text('Season 5'), findsOneWidget);
  });
}
