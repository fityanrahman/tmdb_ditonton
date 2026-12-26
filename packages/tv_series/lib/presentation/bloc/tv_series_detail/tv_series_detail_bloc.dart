import 'package:bloc/bloc.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/domain/usecases/get_tv_series_detail.dart';
import 'package:ditonton_tv_series/domain/usecases/get_tv_series_recommendations.dart';
import 'package:ditonton_tv_series/domain/usecases/get_watchlist_status.dart';
import 'package:ditonton_tv_series/domain/usecases/remove_watchlist.dart';
import 'package:ditonton_tv_series/domain/usecases/save_watchlist.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_detail/tv_series_detail_event.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_detail/tv_series_detail_state.dart';

class TvSeriesDetailBloc
    extends Bloc<TvSeriesDetailEvent, TvSeriesDetailState> {
  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final GetTvSeriesDetail getTvSeriesDetail;
  final GetTvSeriesRecommendations getTvSeriesRecommendations;
  final GetWatchListStatus getWatchListStatus;
  final SaveWatchlist saveWatchlist;
  final RemoveWatchlist removeWatchlist;

  TvSeriesDetailBloc({
    required this.getTvSeriesDetail,
    required this.getTvSeriesRecommendations,
    required this.getWatchListStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  }) : super(const TvSeriesDetailState()) {
    on<FetchTvSeriesDetail>(_onFetchTvSeriesDetail);
    on<LoadWatchlistStatus>(_onLoadWatchlistStatus);
    on<AddToWatchlist>(_onAddToWatchlist);
    on<RemoveFromWatchlist>(_onRemoveFromWatchlist);
  }

  Future<void> _onFetchTvSeriesDetail(
    FetchTvSeriesDetail event,
    Emitter<TvSeriesDetailState> emit,
  ) async {
    emit(state.copyWith(tvSeriesState: RequestState.Loading));

    final detailResult = await getTvSeriesDetail.execute(event.id);
    await detailResult.fold<Future<void>>(
      (failure) async {
        emit(state.copyWith(
          tvSeriesState: RequestState.Error,
          message: failure.message,
        ));
      },
      (tvSeries) async {
        emit(state.copyWith(
          tvSeries: tvSeries,
          tvSeriesState: RequestState.Loaded,
          recommendationState: RequestState.Loading,
        ));

        final recommendationResult =
            await getTvSeriesRecommendations.execute(event.id);
        recommendationResult.fold(
          (failure) => emit(state.copyWith(
            recommendationState: RequestState.Error,
            message: failure.message,
          )),
          (tvSeriesList) => emit(state.copyWith(
            recommendationState: RequestState.Loaded,
            tvSeriesRecommendations: tvSeriesList,
          )),
        );
      },
    );
  }

  Future<void> _onLoadWatchlistStatus(
    LoadWatchlistStatus event,
    Emitter<TvSeriesDetailState> emit,
  ) async {
    final result = await getWatchListStatus.execute(event.id);
    emit(state.copyWith(isAddedToWatchlist: result));
  }

  Future<void> _onAddToWatchlist(
    AddToWatchlist event,
    Emitter<TvSeriesDetailState> emit,
  ) async {
    final result = await saveWatchlist.execute(event.tvSeries);
    var message = '';
    result.fold(
      (failure) => message = failure.message,
      (successMessage) => message = successMessage,
    );
    final status = await getWatchListStatus.execute(event.tvSeries.id);
    emit(state.copyWith(
      watchlistMessage: message,
      isAddedToWatchlist: status,
    ));
  }

  Future<void> _onRemoveFromWatchlist(
    RemoveFromWatchlist event,
    Emitter<TvSeriesDetailState> emit,
  ) async {
    final result = await removeWatchlist.execute(event.tvSeries);
    var message = '';
    result.fold(
      (failure) => message = failure.message,
      (successMessage) => message = successMessage,
    );
    final status = await getWatchListStatus.execute(event.tvSeries.id);
    emit(state.copyWith(
      watchlistMessage: message,
      isAddedToWatchlist: status,
    ));
  }
}
