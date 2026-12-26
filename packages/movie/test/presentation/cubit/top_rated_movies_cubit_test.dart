import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/presentation/cubit/top_rated_movies_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/top_rated_movies_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetTopRatedMovies mockGetTopRatedMovies;

  setUp(() {
    mockGetTopRatedMovies = MockGetTopRatedMovies();
  });

  TopRatedMoviesCubit buildCubit() =>
      TopRatedMoviesCubit(getTopRatedMovies: mockGetTopRatedMovies);

  test('initial state should be empty', () {
    expect(buildCubit().state, const TopRatedMoviesState());
  });

  blocTest<TopRatedMoviesCubit, TopRatedMoviesState>(
    'fetchTopRatedMovies emits loading then loaded',
    build: () {
      when(mockGetTopRatedMovies.execute())
          .thenAnswer((_) async => Right(testMovieList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchTopRatedMovies(),
    expect: () => [
      const TopRatedMoviesState(state: RequestState.Loading),
      TopRatedMoviesState(
        state: RequestState.Loaded,
        movies: testMovieList,
      ),
    ],
  );

  blocTest<TopRatedMoviesCubit, TopRatedMoviesState>(
    'fetchTopRatedMovies emits error when request fails',
    build: () {
      when(mockGetTopRatedMovies.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchTopRatedMovies(),
    expect: () => [
      const TopRatedMoviesState(state: RequestState.Loading),
      const TopRatedMoviesState(
        state: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
