import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/domain/usecases/get_now_playing_tv_series.dart';
import 'package:ditonton_tv_series/domain/usecases/get_popular_tv_series.dart';
import 'package:ditonton_tv_series/domain/usecases/get_top_rated_tv_series.dart';
import 'package:ditonton_tv_series/presentation/cubit/tv_series_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TvSeriesListCubit extends Cubit<TvSeriesListState> {
  final GetNowPlayingTvSeries getNowPlayingTvSeries;
  final GetPopularTvSeries getPopularTvSeries;
  final GetTopRatedTvSeries getTopRatedTvSeries;

  TvSeriesListCubit({
    required this.getNowPlayingTvSeries,
    required this.getPopularTvSeries,
    required this.getTopRatedTvSeries,
  }) : super(const TvSeriesListState());

  Future<void> fetchNowPlayingTvSeries() async {
    emit(state.copyWith(nowPlayingState: RequestState.Loading));

    final result = await getNowPlayingTvSeries.execute();
    result.fold(
      (failure) => emit(state.copyWith(
        nowPlayingState: RequestState.Error,
        message: failure.message,
      )),
      (tvSeriesData) => emit(state.copyWith(
        nowPlayingState: RequestState.Loaded,
        nowPlayingTvSeries: tvSeriesData,
      )),
    );
  }

  Future<void> fetchPopularTvSeries() async {
    emit(state.copyWith(popularTvSeriesState: RequestState.Loading));

    final result = await getPopularTvSeries.execute();
    result.fold(
      (failure) => emit(state.copyWith(
        popularTvSeriesState: RequestState.Error,
        message: failure.message,
      )),
      (tvSeriesData) => emit(state.copyWith(
        popularTvSeriesState: RequestState.Loaded,
        popularTvSeries: tvSeriesData,
      )),
    );
  }

  Future<void> fetchTopRatedTvSeries() async {
    emit(state.copyWith(topRatedTvSeriesState: RequestState.Loading));

    final result = await getTopRatedTvSeries.execute();
    result.fold(
      (failure) => emit(state.copyWith(
        topRatedTvSeriesState: RequestState.Error,
        message: failure.message,
      )),
      (tvSeriesData) => emit(state.copyWith(
        topRatedTvSeriesState: RequestState.Loaded,
        topRatedTvSeries: tvSeriesData,
      )),
    );
  }
}
