import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/presentation/cubit/watchlist_movie_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/watchlist_movie_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetWatchlistMovies mockGetWatchlistMovies;

  setUp(() {
    mockGetWatchlistMovies = MockGetWatchlistMovies();
  });

  WatchlistMovieCubit buildCubit() =>
      WatchlistMovieCubit(getWatchlistMovies: mockGetWatchlistMovies);

  test('initial state should be empty', () {
    expect(buildCubit().state, const WatchlistMovieState());
  });

  blocTest<WatchlistMovieCubit, WatchlistMovieState>(
    'fetchWatchlistMovies emits loading then loaded',
    build: () {
      when(mockGetWatchlistMovies.execute())
          .thenAnswer((_) async => Right(testMovieList));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchWatchlistMovies(),
    expect: () => [
      const WatchlistMovieState(watchlistState: RequestState.Loading),
      WatchlistMovieState(
        watchlistState: RequestState.Loaded,
        watchlistMovies: testMovieList,
      ),
    ],
  );

  blocTest<WatchlistMovieCubit, WatchlistMovieState>(
    'fetchWatchlistMovies emits error when request fails',
    build: () {
      when(mockGetWatchlistMovies.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchWatchlistMovies(),
    expect: () => [
      const WatchlistMovieState(watchlistState: RequestState.Loading),
      const WatchlistMovieState(
        watchlistState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
