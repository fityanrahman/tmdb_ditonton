import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/presentation/cubit/tv_series_list_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/tv_series_list_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';
import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockGetNowPlayingTvSeries mockGetNowPlayingTvSeries;
  late MockGetPopularTvSeries mockGetPopularTvSeries;
  late MockGetTopRatedTvSeries mockGetTopRatedTvSeries;

  setUp(() {
    mockGetNowPlayingTvSeries = MockGetNowPlayingTvSeries();
    mockGetPopularTvSeries = MockGetPopularTvSeries();
    mockGetTopRatedTvSeries = MockGetTopRatedTvSeries();
  });

  TvSeriesListCubit buildCubit() => TvSeriesListCubit(
        getNowPlayingTvSeries: mockGetNowPlayingTvSeries,
        getPopularTvSeries: mockGetPopularTvSeries,
        getTopRatedTvSeries: mockGetTopRatedTvSeries,
      );

  test('initial state should be empty', () {
    expect(buildCubit().state, const TvSeriesListState());
  });

  blocTest<TvSeriesListCubit, TvSeriesListState>(
    'fetchNowPlayingTvSeries emits loading then loaded',
    build: () {
      when(mockGetNowPlayingTvSeries.execute())
          .thenAnswer((_) async => Right(testTvSeriesList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchNowPlayingTvSeries(),
    expect: () => [
      const TvSeriesListState(nowPlayingState: RequestState.Loading),
      TvSeriesListState(
        nowPlayingState: RequestState.Loaded,
        nowPlayingTvSeries: testTvSeriesList,
      ),
    ],
  );

  blocTest<TvSeriesListCubit, TvSeriesListState>(
    'fetchNowPlayingTvSeries emits error when request fails',
    build: () {
      when(mockGetNowPlayingTvSeries.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchNowPlayingTvSeries(),
    expect: () => [
      const TvSeriesListState(nowPlayingState: RequestState.Loading),
      const TvSeriesListState(
        nowPlayingState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );

  blocTest<TvSeriesListCubit, TvSeriesListState>(
    'fetchPopularTvSeries emits loading then loaded',
    build: () {
      when(mockGetPopularTvSeries.execute())
          .thenAnswer((_) async => Right(testTvSeriesList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchPopularTvSeries(),
    expect: () => [
      const TvSeriesListState(popularTvSeriesState: RequestState.Loading),
      TvSeriesListState(
        popularTvSeriesState: RequestState.Loaded,
        popularTvSeries: testTvSeriesList,
      ),
    ],
  );

  blocTest<TvSeriesListCubit, TvSeriesListState>(
    'fetchPopularTvSeries emits error when request fails',
    build: () {
      when(mockGetPopularTvSeries.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchPopularTvSeries(),
    expect: () => [
      const TvSeriesListState(popularTvSeriesState: RequestState.Loading),
      const TvSeriesListState(
        popularTvSeriesState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );

  blocTest<TvSeriesListCubit, TvSeriesListState>(
    'fetchTopRatedTvSeries emits loading then loaded',
    build: () {
      when(mockGetTopRatedTvSeries.execute())
          .thenAnswer((_) async => Right(testTvSeriesList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchTopRatedTvSeries(),
    expect: () => [
      const TvSeriesListState(topRatedTvSeriesState: RequestState.Loading),
      TvSeriesListState(
        topRatedTvSeriesState: RequestState.Loaded,
        topRatedTvSeries: testTvSeriesList,
      ),
    ],
  );

  blocTest<TvSeriesListCubit, TvSeriesListState>(
    'fetchTopRatedTvSeries emits error when request fails',
    build: () {
      when(mockGetTopRatedTvSeries.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchTopRatedTvSeries(),
    expect: () => [
      const TvSeriesListState(topRatedTvSeriesState: RequestState.Loading),
      const TvSeriesListState(
        topRatedTvSeriesState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
