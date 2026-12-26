import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_detail/tv_series_detail_bloc.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_detail/tv_series_detail_event.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_detail/tv_series_detail_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';
import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockGetTvSeriesDetail mockGetTvSeriesDetail;
  late MockGetTvSeriesRecommendations mockGetTvSeriesRecommendations;
  late MockGetWatchListStatus mockGetWatchListStatus;
  late MockSaveWatchlist mockSaveWatchlist;
  late MockRemoveWatchlist mockRemoveWatchlist;

  setUp(() {
    mockGetTvSeriesDetail = MockGetTvSeriesDetail();
    mockGetTvSeriesRecommendations = MockGetTvSeriesRecommendations();
    mockGetWatchListStatus = MockGetWatchListStatus();
    mockSaveWatchlist = MockSaveWatchlist();
    mockRemoveWatchlist = MockRemoveWatchlist();
  });

  TvSeriesDetailBloc buildBloc() => TvSeriesDetailBloc(
        getTvSeriesDetail: mockGetTvSeriesDetail,
        getTvSeriesRecommendations: mockGetTvSeriesRecommendations,
        getWatchListStatus: mockGetWatchListStatus,
        saveWatchlist: mockSaveWatchlist,
        removeWatchlist: mockRemoveWatchlist,
      );

  test('initial state should be empty', () {
    expect(buildBloc().state, const TvSeriesDetailState());
  });

  blocTest<TvSeriesDetailBloc, TvSeriesDetailState>(
    'fetchTvSeriesDetail emits loading, detail loaded, then recommendations loaded',
    build: () {
      when(mockGetTvSeriesDetail.execute(1))
          .thenAnswer((_) async => Right(testTvSeriesDetail));
      when(mockGetTvSeriesRecommendations.execute(1))
          .thenAnswer((_) async => Right(testTvSeriesList));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const FetchTvSeriesDetail(1)),
    expect: () => [
      const TvSeriesDetailState(tvSeriesState: RequestState.Loading),
      TvSeriesDetailState(
        tvSeries: testTvSeriesDetail,
        tvSeriesState: RequestState.Loaded,
        recommendationState: RequestState.Loading,
      ),
      TvSeriesDetailState(
        tvSeries: testTvSeriesDetail,
        tvSeriesState: RequestState.Loaded,
        recommendationState: RequestState.Loaded,
        tvSeriesRecommendations: testTvSeriesList,
      ),
    ],
    verify: (_) {
      verify(mockGetTvSeriesDetail.execute(1)).called(1);
      verify(mockGetTvSeriesRecommendations.execute(1)).called(1);
    },
  );

  blocTest<TvSeriesDetailBloc, TvSeriesDetailState>(
    'fetchTvSeriesDetail emits error when detail request fails',
    build: () {
      when(mockGetTvSeriesDetail.execute(1))
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const FetchTvSeriesDetail(1)),
    expect: () => [
      const TvSeriesDetailState(tvSeriesState: RequestState.Loading),
      const TvSeriesDetailState(
        tvSeriesState: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
    verify: (_) => verifyNever(mockGetTvSeriesRecommendations.execute(any)),
  );

  blocTest<TvSeriesDetailBloc, TvSeriesDetailState>(
    'loadWatchlistStatus emits updated watchlist status',
    build: () {
      when(mockGetWatchListStatus.execute(1)).thenAnswer((_) async => true);
      return buildBloc();
    },
    act: (bloc) => bloc.add(const LoadWatchlistStatus(1)),
    expect: () => [const TvSeriesDetailState(isAddedToWatchlist: true)],
  );

  blocTest<TvSeriesDetailBloc, TvSeriesDetailState>(
    'addToWatchlist emits success message and updated watchlist status',
    build: () {
      when(mockSaveWatchlist.execute(testTvSeriesDetail))
          .thenAnswer((_) async => const Right('Added to Watchlist'));
      when(mockGetWatchListStatus.execute(testTvSeriesDetail.id))
          .thenAnswer((_) async => true);
      return buildBloc();
    },
    act: (bloc) => bloc.add(AddToWatchlist(testTvSeriesDetail)),
    expect: () => [
      const TvSeriesDetailState(
        watchlistMessage: 'Added to Watchlist',
        isAddedToWatchlist: true,
      ),
    ],
  );

  blocTest<TvSeriesDetailBloc, TvSeriesDetailState>(
    'addToWatchlist emits failure message when saving fails',
    build: () {
      when(mockSaveWatchlist.execute(testTvSeriesDetail))
          .thenAnswer((_) async => Left(ServerFailure('Failed')));
      when(mockGetWatchListStatus.execute(testTvSeriesDetail.id))
          .thenAnswer((_) async => false);
      return buildBloc();
    },
    act: (bloc) => bloc.add(AddToWatchlist(testTvSeriesDetail)),
    expect: () => [
      const TvSeriesDetailState(watchlistMessage: 'Failed'),
    ],
  );

  blocTest<TvSeriesDetailBloc, TvSeriesDetailState>(
    'removeFromWatchlist emits success message and updated watchlist status',
    build: () {
      when(mockRemoveWatchlist.execute(testTvSeriesDetail))
          .thenAnswer((_) async => const Right('Removed from Watchlist'));
      when(mockGetWatchListStatus.execute(testTvSeriesDetail.id))
          .thenAnswer((_) async => false);
      return buildBloc();
    },
    act: (bloc) => bloc.add(RemoveFromWatchlist(testTvSeriesDetail)),
    expect: () => [
      const TvSeriesDetailState(watchlistMessage: 'Removed from Watchlist'),
    ],
  );
}
