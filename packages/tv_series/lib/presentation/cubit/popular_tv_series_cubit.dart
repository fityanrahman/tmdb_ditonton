import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/domain/usecases/get_popular_tv_series.dart';
import 'package:ditonton_tv_series/presentation/cubit/popular_tv_series_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PopularTvSeriesCubit extends Cubit<PopularTvSeriesState> {
  final GetPopularTvSeries getPopularTvSeries;

  PopularTvSeriesCubit(this.getPopularTvSeries)
      : super(const PopularTvSeriesState());

  Future<void> fetchPopularTvSeries() async {
    emit(state.copyWith(state: RequestState.Loading));

    final result = await getPopularTvSeries.execute();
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
