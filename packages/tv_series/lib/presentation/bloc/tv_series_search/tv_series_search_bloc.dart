import 'package:bloc/bloc.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/domain/usecases/search_tv_series.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_event.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_state.dart';

class TvSeriesSearchBloc
    extends Bloc<TvSeriesSearchEvent, TvSeriesSearchState> {
  final SearchTvSeries searchTvSeries;

  TvSeriesSearchBloc({required this.searchTvSeries})
      : super(const TvSeriesSearchState()) {
    on<SearchTvSeriesRequested>(_onSearchTvSeriesRequested);
  }

  Future<void> _onSearchTvSeriesRequested(
    SearchTvSeriesRequested event,
    Emitter<TvSeriesSearchState> emit,
  ) async {
    emit(state.copyWith(state: RequestState.Loading));

    final result = await searchTvSeries.execute(event.query);
    result.fold(
      (failure) => emit(state.copyWith(
        state: RequestState.Error,
        message: failure.message,
      )),
      (data) => emit(state.copyWith(
        state: RequestState.Loaded,
        searchResult: data,
      )),
    );
  }
}
