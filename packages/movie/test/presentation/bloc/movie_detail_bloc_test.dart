import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/presentation/bloc/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton_movie/presentation/bloc/movie_detail/movie_detail_event.dart';
import 'package:ditonton_movie/presentation/bloc/movie_detail/movie_detail_state.dart';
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

  MovieDetailBloc buildBloc() => MovieDetailBloc(
        getMovieDetail: mockGetMovieDetail,
        getMovieRecommendations: mockGetMovieRecommendations,
        getWatchListStatus: mockGetWatchListStatus,
        saveWatchlist: mockSaveWatchlist,
        removeWatchlist: mockRemoveWatchlist,
      );

  test('initial state should be empty', () {
    expect(buildBloc().state, const MovieDetailState());
  });

  blocTest<MovieDetailBloc, MovieDetailState>(
    'fetchMovieDetail emits loading, detail loaded, then recommendations loaded',
    build: () {
      when(mockGetMovieDetail.execute(1))
          .thenAnswer((_) async => Right(testMovieDetail));
      when(mockGetMovieRecommendations.execute(1))
          .thenAnswer((_) async => Right(testMovieList));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const FetchMovieDetail(1)),
    expect: () => [
      const MovieDetailState(movieState: RequestState.Loading),
      MovieDetailState(
        movie: testMovieDetail,
        movieState: RequestState.Loaded,
        recommendationState: RequestState.Loading,
      ),
      MovieDetailState(
        movie: testMovieDetail,
        movieState: RequestState.Loaded,
        recommendationState: RequestState.Loaded,
        movieRecommendations: testMovieList,
      ),
    ],
    verify: (_) {
      verify(mockGetMovieDetail.execute(1)).called(1);
      verify(mockGetMovieRecommendations.execute(1)).called(1);
    },
  );

  blocTest<MovieDetailBloc, MovieDetailState>(
    'fetchMovieDetail emits error when detail request fails',
    build: () {
      when(mockGetMovieDetail.execute(1))
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const FetchMovieDetail(1)),
    expect: () => [
      const MovieDetailState(movieState: RequestState.Loading),
      const MovieDetailState(
        movieState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
    verify: (_) => verifyNever(mockGetMovieRecommendations.execute(any)),
  );

  blocTest<MovieDetailBloc, MovieDetailState>(
    'fetchMovieDetail emits recommendation error when recommendations fail',
    build: () {
      when(mockGetMovieDetail.execute(1))
          .thenAnswer((_) async => Right(testMovieDetail));
      when(mockGetMovieRecommendations.execute(1))
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const FetchMovieDetail(1)),
    expect: () => [
      const MovieDetailState(movieState: RequestState.Loading),
      MovieDetailState(
        movie: testMovieDetail,
        movieState: RequestState.Loaded,
        recommendationState: RequestState.Loading,
      ),
      MovieDetailState(
        movie: testMovieDetail,
        movieState: RequestState.Loaded,
        recommendationState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );

  blocTest<MovieDetailBloc, MovieDetailState>(
    'loadWatchlistStatus emits updated watchlist status',
    build: () {
      when(mockGetWatchListStatus.execute(1)).thenAnswer((_) async => true);
      return buildBloc();
    },
    act: (bloc) => bloc.add(const LoadWatchlistStatus(1)),
    expect: () => [const MovieDetailState(isAddedToWatchlist: true)],
  );

  blocTest<MovieDetailBloc, MovieDetailState>(
    'addToWatchlist emits success message and updated watchlist status',
    build: () {
      when(mockSaveWatchlist.execute(testMovieDetail))
          .thenAnswer((_) async => const Right('Added to Watchlist'));
      when(mockGetWatchListStatus.execute(testMovieDetail.id))
          .thenAnswer((_) async => true);
      return buildBloc();
    },
    act: (bloc) => bloc.add(AddToWatchlist(testMovieDetail)),
    expect: () => [
      const MovieDetailState(
        watchlistMessage: 'Added to Watchlist',
        isAddedToWatchlist: true,
      ),
    ],
  );

  blocTest<MovieDetailBloc, MovieDetailState>(
    'addToWatchlist emits failure message when saving fails',
    build: () {
      when(mockSaveWatchlist.execute(testMovieDetail))
          .thenAnswer((_) async => Left(ServerFailure('Failed')));
      when(mockGetWatchListStatus.execute(testMovieDetail.id))
          .thenAnswer((_) async => false);
      return buildBloc();
    },
    act: (bloc) => bloc.add(AddToWatchlist(testMovieDetail)),
    expect: () => [
      const MovieDetailState(watchlistMessage: 'Failed'),
    ],
  );

  blocTest<MovieDetailBloc, MovieDetailState>(
    'removeFromWatchlist emits success message and updated watchlist status',
    build: () {
      when(mockRemoveWatchlist.execute(testMovieDetail))
          .thenAnswer((_) async => const Right('Removed from Watchlist'));
      when(mockGetWatchListStatus.execute(testMovieDetail.id))
          .thenAnswer((_) async => false);
      return buildBloc();
    },
    act: (bloc) => bloc.add(RemoveFromWatchlist(testMovieDetail)),
    expect: () => [
      const MovieDetailState(watchlistMessage: 'Removed from Watchlist'),
    ],
  );
}
