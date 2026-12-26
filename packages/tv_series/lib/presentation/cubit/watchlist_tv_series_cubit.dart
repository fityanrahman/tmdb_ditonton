import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/domain/usecases/get_watchlist_tv_series.dart';
import 'package:ditonton_tv_series/presentation/cubit/watchlist_tv_series_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WatchlistTvSeriesCubit extends Cubit<WatchlistTvSeriesState> {
  final GetWatchlistTvSeries getWatchlistTvSeries;

  WatchlistTvSeriesCubit({required this.getWatchlistTvSeries})
      : super(const WatchlistTvSeriesState());

  Future<void> fetchWatchlistTvSeries() async {
    emit(state.copyWith(watchlistState: RequestState.Loading));

    final result = await getWatchlistTvSeries.execute();
    result.fold(
      (failure) => emit(state.copyWith(
        watchlistState: RequestState.Error,
        message: failure.message,
      )),
      (tvSeriesData) => emit(state.copyWith(
        watchlistState: RequestState.Loaded,
        watchlistTvSeries: tvSeriesData,
      )),
    );
  }
}
