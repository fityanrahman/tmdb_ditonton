import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/presentation/cubit/popular_movies_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/popular_movies_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetPopularMovies mockGetPopularMovies;

  setUp(() {
    mockGetPopularMovies = MockGetPopularMovies();
  });

  PopularMoviesCubit buildCubit() => PopularMoviesCubit(mockGetPopularMovies);

  test('initial state should be empty', () {
    expect(buildCubit().state, const PopularMoviesState());
  });

  blocTest<PopularMoviesCubit, PopularMoviesState>(
    'fetchPopularMovies emits loading then loaded',
    build: () {
      when(mockGetPopularMovies.execute())
          .thenAnswer((_) async => Right(testMovieList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchPopularMovies(),
    expect: () => [
      const PopularMoviesState(state: RequestState.Loading),
      PopularMoviesState(
        state: RequestState.Loaded,
        movies: testMovieList,
      ),
    ],
  );

  blocTest<PopularMoviesCubit, PopularMoviesState>(
    'fetchPopularMovies emits error when request fails',
    build: () {
      when(mockGetPopularMovies.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchPopularMovies(),
    expect: () => [
      const PopularMoviesState(state: RequestState.Loading),
      const PopularMoviesState(
        state: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
