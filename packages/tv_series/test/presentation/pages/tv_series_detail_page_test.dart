import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/tv_series_detail.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_list/tv_series.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_detail/tv_series_detail_bloc.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_detail_page.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_seasons_page.dart';
import 'package:ditonton_tv_series/presentation/widgets/tv_series_season_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';
import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockGetTvSeriesDetail mockGetTvSeriesDetail;
  late MockGetTvSeriesRecommendations mockGetTvSeriesRecommendations;
  late MockGetWatchListStatus mockGetWatchListStatus;
  late MockSaveWatchlist mockSaveWatchlist;
  late MockRemoveWatchlist mockRemoveWatchlist;

  setUp(() {
    mockGetTvSeriesDetail = MockGetTvSeriesDetail();
    mockGetTvSeriesRecommendations = MockGetTvSeriesRecommendations();
    mockGetWatchListStatus = MockGetWatchListStatus();
    mockSaveWatchlist = MockSaveWatchlist();
    mockRemoveWatchlist = MockRemoveWatchlist();
  });

  TvSeriesDetailBloc _buildBloc() => TvSeriesDetailBloc(
        getTvSeriesDetail: mockGetTvSeriesDetail,
        getTvSeriesRecommendations: mockGetTvSeriesRecommendations,
        getWatchListStatus: mockGetWatchListStatus,
        saveWatchlist: mockSaveWatchlist,
        removeWatchlist: mockRemoveWatchlist,
      );

  Widget _makeTestableWidget(Widget body) {
    return BlocProvider<TvSeriesDetailBloc>(
      create: (_) => _buildBloc(),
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

  void _arrangeLoaded(
    TvSeriesDetail tvSeries, {
    required bool isAdded,
  }) {
    when(mockGetTvSeriesDetail.execute(1))
        .thenAnswer((_) async => Right(tvSeries));
    when(mockGetTvSeriesRecommendations.execute(1))
        .thenAnswer((_) async => Right(<TvSeries>[]));
    when(mockGetWatchListStatus.execute(1))
        .thenAnswer((_) async => isAdded);
  }

  Future<void> _pumpDetail(WidgetTester tester) async {
    await tester.pumpWidget(_makeTestableWidget(TvSeriesDetailPage(id: 1)));
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  testWidgets(
      'Watchlist button should display add icon when tv series not added to watchlist',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetail, isAdded: false);

    await _pumpDetail(tester);

    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets(
      'Watchlist button should display check icon when tv series is added to watchlist',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetail, isAdded: true);

    await _pumpDetail(tester);

    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets(
      'Watchlist button should display Snackbar when added to watchlist',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetail, isAdded: false);
    when(mockSaveWatchlist.execute(testTvSeriesDetail))
        .thenAnswer((_) async => const Right('Added to Watchlist'));

    await _pumpDetail(tester);
    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Added to Watchlist'), findsOneWidget);
  });

  testWidgets(
      'Watchlist button should display AlertDialog when add to watchlist failed',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetail, isAdded: false);
    when(mockSaveWatchlist.execute(testTvSeriesDetail))
        .thenAnswer((_) async => Left(ServerFailure('Failed')));

    await _pumpDetail(tester);
    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
  });

  testWidgets('Should display last season section with last season item',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetailWithSeasons, isAdded: false);

    await _pumpDetail(tester);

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
    _arrangeLoaded(testTvSeriesDetail, isAdded: false);

    await _pumpDetail(tester);

    expect(find.text('Last season'), findsNothing);
    expect(find.text('View All Season'), findsNothing);
  });

  testWidgets(
      'Should navigate to all seasons page and display all seasons when View All Season is pressed',
      (WidgetTester tester) async {
    _arrangeLoaded(testTvSeriesDetailWithSeasons, isAdded: false);

    await _pumpDetail(tester);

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
