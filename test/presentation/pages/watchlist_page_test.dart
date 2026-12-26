import 'package:dartz/dartz.dart';
import 'package:ditonton/presentation/pages/watchlist_page.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_movie/presentation/cubit/watchlist_movie_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/watchlist_tv_series_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/shell_mocks.mocks.dart';

void main() {
  late MockGetWatchlistMovies mockGetWatchlistMovies;
  late MockGetWatchlistTvSeries mockGetWatchlistTvSeries;
  late WatchlistMovieCubit watchlistMovieCubit;
  late WatchlistTvSeriesCubit watchlistTvSeriesCubit;

  setUp(() {
    mockGetWatchlistMovies = MockGetWatchlistMovies();
    mockGetWatchlistTvSeries = MockGetWatchlistTvSeries();
    watchlistMovieCubit =
        WatchlistMovieCubit(getWatchlistMovies: mockGetWatchlistMovies);
    watchlistTvSeriesCubit = WatchlistTvSeriesCubit(
      getWatchlistTvSeries: mockGetWatchlistTvSeries,
    );
  });

  tearDown(() async {
    await watchlistMovieCubit.close();
    await watchlistTvSeriesCubit.close();
  });

  Widget _makeTestableWidget(Widget body) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WatchlistMovieCubit>.value(value: watchlistMovieCubit),
        BlocProvider<WatchlistTvSeriesCubit>.value(
          value: watchlistTvSeriesCubit,
        ),
      ],
      child: MaterialApp(
        home: body,
      ),
    );
  }

  testWidgets('Watchlist page should show movie error message by default',
      (WidgetTester tester) async {
    when(mockGetWatchlistMovies.execute())
        .thenAnswer((_) async => Left(ServerFailure('Movie error')));

    await tester.pumpWidget(_makeTestableWidget(WatchlistPage()));
    await tester.pump();
    await tester.pump();

    expect(find.text('Movie error'), findsOneWidget);
  });

  testWidgets('Watchlist page should switch to TV series watchlist',
      (WidgetTester tester) async {
    when(mockGetWatchlistMovies.execute())
        .thenAnswer((_) async => Left(ServerFailure('Movie error')));
    when(mockGetWatchlistTvSeries.execute())
        .thenAnswer((_) async => Left(ServerFailure('TV series error')));

    await tester.pumpWidget(_makeTestableWidget(WatchlistPage()));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('TV Series'));
    await tester.pump();
    await tester.pump();

    expect(find.text('TV series error'), findsOneWidget);
    verify(mockGetWatchlistTvSeries.execute()).called(1);
  });
}
