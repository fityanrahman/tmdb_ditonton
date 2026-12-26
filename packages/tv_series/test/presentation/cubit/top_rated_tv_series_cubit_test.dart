import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/presentation/cubit/top_rated_tv_series_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/top_rated_tv_series_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';
import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockGetTopRatedTvSeries mockGetTopRatedTvSeries;

  setUp(() {
    mockGetTopRatedTvSeries = MockGetTopRatedTvSeries();
  });

  TopRatedTvSeriesCubit buildCubit() =>
      TopRatedTvSeriesCubit(getTopRatedTvSeries: mockGetTopRatedTvSeries);

  test('initial state should be empty', () {
    expect(buildCubit().state, const TopRatedTvSeriesState());
  });

  blocTest<TopRatedTvSeriesCubit, TopRatedTvSeriesState>(
    'fetchTopRatedTvSeries emits loading then loaded',
    build: () {
      when(mockGetTopRatedTvSeries.execute())
          .thenAnswer((_) async => Right(testTvSeriesList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchTopRatedTvSeries(),
    expect: () => [
      const TopRatedTvSeriesState(state: RequestState.Loading),
      TopRatedTvSeriesState(
        state: RequestState.Loaded,
        tvSeries: testTvSeriesList,
      ),
    ],
  );

  blocTest<TopRatedTvSeriesCubit, TopRatedTvSeriesState>(
    'fetchTopRatedTvSeries emits error when request fails',
    build: () {
      when(mockGetTopRatedTvSeries.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchTopRatedTvSeries(),
    expect: () => [
      const TopRatedTvSeriesState(state: RequestState.Loading),
      const TopRatedTvSeriesState(
        state: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
