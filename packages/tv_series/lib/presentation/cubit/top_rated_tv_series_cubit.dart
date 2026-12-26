import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/domain/usecases/get_top_rated_tv_series.dart';
import 'package:ditonton_tv_series/presentation/cubit/top_rated_tv_series_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TopRatedTvSeriesCubit extends Cubit<TopRatedTvSeriesState> {
  final GetTopRatedTvSeries getTopRatedTvSeries;

  TopRatedTvSeriesCubit({required this.getTopRatedTvSeries})
      : super(const TopRatedTvSeriesState());

  Future<void> fetchTopRatedTvSeries() async {
    emit(state.copyWith(state: RequestState.Loading));

    final result = await getTopRatedTvSeries.execute();
    result.fold(
      (failure) => emit(state.copyWith(
        state: RequestState.Error,
        message: failure.message,
      )),
      (tvSeriesData) => emit(state.copyWith(
        state: RequestState.Loaded,
        tvSeries: tvSeriesData,
      )),
    );
  }
}
