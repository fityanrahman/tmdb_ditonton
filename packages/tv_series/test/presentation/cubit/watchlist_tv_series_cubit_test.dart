import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/presentation/cubit/watchlist_tv_series_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/watchlist_tv_series_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';
import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockGetWatchlistTvSeries mockGetWatchlistTvSeries;

  setUp(() {
    mockGetWatchlistTvSeries = MockGetWatchlistTvSeries();
  });

  WatchlistTvSeriesCubit buildCubit() =>
      WatchlistTvSeriesCubit(getWatchlistTvSeries: mockGetWatchlistTvSeries);

  test('initial state should be empty', () {
    expect(buildCubit().state, const WatchlistTvSeriesState());
  });

  blocTest<WatchlistTvSeriesCubit, WatchlistTvSeriesState>(
    'fetchWatchlistTvSeries emits loading then loaded',
    build: () {
      when(mockGetWatchlistTvSeries.execute())
          .thenAnswer((_) async => Right(testTvSeriesList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchWatchlistTvSeries(),
    expect: () => [
      const WatchlistTvSeriesState(watchlistState: RequestState.Loading),
      WatchlistTvSeriesState(
        watchlistState: RequestState.Loaded,
        watchlistTvSeries: testTvSeriesList,
      ),
    ],
  );

  blocTest<WatchlistTvSeriesCubit, WatchlistTvSeriesState>(
    'fetchWatchlistTvSeries emits error when request fails',
    build: () {
      when(mockGetWatchlistTvSeries.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchWatchlistTvSeries(),
    expect: () => [
      const WatchlistTvSeriesState(watchlistState: RequestState.Loading),
      const WatchlistTvSeriesState(
        watchlistState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
