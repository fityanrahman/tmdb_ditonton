import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/presentation/cubit/popular_tv_series_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/popular_tv_series_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';
import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockGetPopularTvSeries mockGetPopularTvSeries;

  setUp(() {
    mockGetPopularTvSeries = MockGetPopularTvSeries();
  });

  PopularTvSeriesCubit buildCubit() =>
      PopularTvSeriesCubit(mockGetPopularTvSeries);

  test('initial state should be empty', () {
    expect(buildCubit().state, const PopularTvSeriesState());
  });

  blocTest<PopularTvSeriesCubit, PopularTvSeriesState>(
    'fetchPopularTvSeries emits loading then loaded',
    build: () {
      when(mockGetPopularTvSeries.execute())
          .thenAnswer((_) async => Right(testTvSeriesList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchPopularTvSeries(),
    expect: () => [
      const PopularTvSeriesState(state: RequestState.Loading),
      PopularTvSeriesState(
        state: RequestState.Loaded,
        tvSeries: testTvSeriesList,
      ),
    ],
  );

  blocTest<PopularTvSeriesCubit, PopularTvSeriesState>(
    'fetchPopularTvSeries emits error when request fails',
    build: () {
      when(mockGetPopularTvSeries.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchPopularTvSeries(),
    expect: () => [
      const PopularTvSeriesState(state: RequestState.Loading),
      const PopularTvSeriesState(
        state: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
