import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/presentation/cubit/movie_list_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/movie_list_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetNowPlayingMovies mockGetNowPlayingMovies;
  late MockGetPopularMovies mockGetPopularMovies;
  late MockGetTopRatedMovies mockGetTopRatedMovies;

  setUp(() {
    mockGetNowPlayingMovies = MockGetNowPlayingMovies();
    mockGetPopularMovies = MockGetPopularMovies();
    mockGetTopRatedMovies = MockGetTopRatedMovies();
  });

  MovieListCubit buildCubit() => MovieListCubit(
        getNowPlayingMovies: mockGetNowPlayingMovies,
        getPopularMovies: mockGetPopularMovies,
        getTopRatedMovies: mockGetTopRatedMovies,
      );

  test('initial state should be empty', () {
    expect(buildCubit().state, const MovieListState());
  });

  blocTest<MovieListCubit, MovieListState>(
    'fetchNowPlayingMovies emits loading then loaded',
    build: () {
      when(mockGetNowPlayingMovies.execute())
          .thenAnswer((_) async => Right(testMovieList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchNowPlayingMovies(),
    expect: () => [
      const MovieListState(nowPlayingState: RequestState.Loading),
      MovieListState(
        nowPlayingState: RequestState.Loaded,
        nowPlayingMovies: testMovieList,
      ),
    ],
  );

  blocTest<MovieListCubit, MovieListState>(
    'fetchNowPlayingMovies emits error when request fails',
    build: () {
      when(mockGetNowPlayingMovies.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchNowPlayingMovies(),
    expect: () => [
      const MovieListState(nowPlayingState: RequestState.Loading),
      const MovieListState(
        nowPlayingState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );

  blocTest<MovieListCubit, MovieListState>(
    'fetchPopularMovies emits loading then loaded',
    build: () {
      when(mockGetPopularMovies.execute())
          .thenAnswer((_) async => Right(testMovieList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchPopularMovies(),
    expect: () => [
      const MovieListState(popularMoviesState: RequestState.Loading),
      MovieListState(
        popularMoviesState: RequestState.Loaded,
        popularMovies: testMovieList,
      ),
    ],
  );

  blocTest<MovieListCubit, MovieListState>(
    'fetchPopularMovies emits error when request fails',
    build: () {
      when(mockGetPopularMovies.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchPopularMovies(),
    expect: () => [
      const MovieListState(popularMoviesState: RequestState.Loading),
      const MovieListState(
        popularMoviesState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );

  blocTest<MovieListCubit, MovieListState>(
    'fetchTopRatedMovies emits loading then loaded',
    build: () {
      when(mockGetTopRatedMovies.execute())
          .thenAnswer((_) async => Right(testMovieList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchTopRatedMovies(),
    expect: () => [
      const MovieListState(topRatedMoviesState: RequestState.Loading),
      MovieListState(
        topRatedMoviesState: RequestState.Loaded,
        topRatedMovies: testMovieList,
      ),
    ],
  );

  blocTest<MovieListCubit, MovieListState>(
    'fetchTopRatedMovies emits error when request fails',
    build: () {
      when(mockGetTopRatedMovies.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchTopRatedMovies(),
    expect: () => [
      const MovieListState(topRatedMoviesState: RequestState.Loading),
      const MovieListState(
        topRatedMoviesState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
