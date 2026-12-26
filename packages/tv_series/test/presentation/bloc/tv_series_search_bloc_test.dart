import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_bloc.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_event.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';
import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockSearchTvSeries mockSearchTvSeries;

  setUp(() {
    mockSearchTvSeries = MockSearchTvSeries();
  });

  TvSeriesSearchBloc buildBloc() =>
      TvSeriesSearchBloc(searchTvSeries: mockSearchTvSeries);

  test('initial state should be empty', () {
    expect(buildBloc().state, const TvSeriesSearchState());
  });

  blocTest<TvSeriesSearchBloc, TvSeriesSearchState>(
    'search tv series emits loading then loaded',
    build: () {
      when(mockSearchTvSeries.execute('Breaking Bad'))
          .thenAnswer((_) async => Right(testTvSeriesList));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const SearchTvSeriesRequested('Breaking Bad')),
    expect: () => [
      const TvSeriesSearchState(state: RequestState.Loading),
      TvSeriesSearchState(
        state: RequestState.Loaded,
        searchResult: testTvSeriesList,
      ),
    ],
    verify: (_) =>
        verify(mockSearchTvSeries.execute('Breaking Bad')).called(1),
  );

  blocTest<TvSeriesSearchBloc, TvSeriesSearchState>(
    'search tv series emits error when request fails',
    build: () {
      when(mockSearchTvSeries.execute('Breaking Bad'))
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const SearchTvSeriesRequested('Breaking Bad')),
    expect: () => [
      const TvSeriesSearchState(state: RequestState.Loading),
      const TvSeriesSearchState(
        state: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
