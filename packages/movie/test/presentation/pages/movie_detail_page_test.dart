import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_movie/domain/entities/movie.dart';
import 'package:ditonton_movie/presentation/bloc/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton_movie/presentation/pages/movie_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetMovieDetail mockGetMovieDetail;
  late MockGetMovieRecommendations mockGetMovieRecommendations;
  late MockGetWatchListStatus mockGetWatchListStatus;
  late MockSaveWatchlist mockSaveWatchlist;
  late MockRemoveWatchlist mockRemoveWatchlist;

  setUp(() {
    mockGetMovieDetail = MockGetMovieDetail();
    mockGetMovieRecommendations = MockGetMovieRecommendations();
    mockGetWatchListStatus = MockGetWatchListStatus();
    mockSaveWatchlist = MockSaveWatchlist();
    mockRemoveWatchlist = MockRemoveWatchlist();
  });

  MovieDetailBloc _buildBloc() => MovieDetailBloc(
        getMovieDetail: mockGetMovieDetail,
        getMovieRecommendations: mockGetMovieRecommendations,
        getWatchListStatus: mockGetWatchListStatus,
        saveWatchlist: mockSaveWatchlist,
        removeWatchlist: mockRemoveWatchlist,
      );

  Widget _makeTestableWidget(Widget body) {
    return BlocProvider<MovieDetailBloc>(
      create: (_) => _buildBloc(),
      child: MaterialApp(
        home: body,
      ),
    );
  }

  void _arrangeLoaded({required bool isAdded}) {
    when(mockGetMovieDetail.execute(1))
        .thenAnswer((_) async => Right(testMovieDetail));
    when(mockGetMovieRecommendations.execute(1))
        .thenAnswer((_) async => Right(<Movie>[]));
    when(mockGetWatchListStatus.execute(1))
        .thenAnswer((_) async => isAdded);
  }

  Future<void> _pumpDetail(WidgetTester tester) async {
    await tester.pumpWidget(_makeTestableWidget(MovieDetailPage(id: 1)));
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  testWidgets(
      'Watchlist button should display add icon when movie not added to watchlist',
      (WidgetTester tester) async {
    _arrangeLoaded(isAdded: false);

    await _pumpDetail(tester);

    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets(
      'Watchlist button should display check icon when movie is added to watchlist',
      (WidgetTester tester) async {
    _arrangeLoaded(isAdded: true);

    await _pumpDetail(tester);

    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets(
      'Watchlist button should display Snackbar when added to watchlist',
      (WidgetTester tester) async {
    _arrangeLoaded(isAdded: false);
    when(mockSaveWatchlist.execute(testMovieDetail))
        .thenAnswer((_) async => const Right('Added to Watchlist'));

    await _pumpDetail(tester);
    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Added to Watchlist'), findsOneWidget);
  });

  testWidgets(
      'Watchlist button should display AlertDialog when add to watchlist failed',
      (WidgetTester tester) async {
    _arrangeLoaded(isAdded: false);
    when(mockSaveWatchlist.execute(testMovieDetail))
        .thenAnswer((_) async => Left(ServerFailure('Failed')));

    await _pumpDetail(tester);
    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    await tester.pump();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
  });
}
