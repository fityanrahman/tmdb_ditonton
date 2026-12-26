import 'package:bloc/bloc.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/domain/usecases/get_movie_detail.dart';
import 'package:ditonton_movie/domain/usecases/get_movie_recommendations.dart';
import 'package:ditonton_movie/domain/usecases/get_watchlist_status.dart';
import 'package:ditonton_movie/domain/usecases/remove_watchlist.dart';
import 'package:ditonton_movie/domain/usecases/save_watchlist.dart';
import 'package:ditonton_movie/presentation/bloc/movie_detail/movie_detail_event.dart';
import 'package:ditonton_movie/presentation/bloc/movie_detail/movie_detail_state.dart';

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final GetMovieDetail getMovieDetail;
  final GetMovieRecommendations getMovieRecommendations;
  final GetWatchListStatus getWatchListStatus;
  final SaveWatchlist saveWatchlist;
  final RemoveWatchlist removeWatchlist;

  MovieDetailBloc({
    required this.getMovieDetail,
    required this.getMovieRecommendations,
    required this.getWatchListStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  }) : super(const MovieDetailState()) {
    on<FetchMovieDetail>(_onFetchMovieDetail);
    on<LoadWatchlistStatus>(_onLoadWatchlistStatus);
    on<AddToWatchlist>(_onAddToWatchlist);
    on<RemoveFromWatchlist>(_onRemoveFromWatchlist);
  }

  Future<void> _onFetchMovieDetail(
    FetchMovieDetail event,
    Emitter<MovieDetailState> emit,
  ) async {
    emit(state.copyWith(movieState: RequestState.Loading));

    final detailResult = await getMovieDetail.execute(event.id);
    await detailResult.fold<Future<void>>(
      (failure) async {
        emit(state.copyWith(
          movieState: RequestState.Error,
          message: failure.message,
        ));
      },
      (movie) async {
        emit(state.copyWith(
          movie: movie,
          movieState: RequestState.Loaded,
          recommendationState: RequestState.Loading,
        ));

        final recommendationResult =
            await getMovieRecommendations.execute(event.id);
        recommendationResult.fold(
          (failure) => emit(state.copyWith(
            recommendationState: RequestState.Error,
            message: failure.message,
          )),
          (movies) => emit(state.copyWith(
            recommendationState: RequestState.Loaded,
            movieRecommendations: movies,
          )),
        );
      },
    );
  }

  Future<void> _onLoadWatchlistStatus(
    LoadWatchlistStatus event,
    Emitter<MovieDetailState> emit,
  ) async {
    final result = await getWatchListStatus.execute(event.id);
    emit(state.copyWith(isAddedToWatchlist: result));
  }

  Future<void> _onAddToWatchlist(
    AddToWatchlist event,
    Emitter<MovieDetailState> emit,
  ) async {
    final result = await saveWatchlist.execute(event.movie);
    var message = '';
    result.fold(
      (failure) => message = failure.message,
      (successMessage) => message = successMessage,
    );
    final status = await getWatchListStatus.execute(event.movie.id);
    emit(state.copyWith(
      watchlistMessage: message,
      isAddedToWatchlist: status,
    ));
  }

  Future<void> _onRemoveFromWatchlist(
    RemoveFromWatchlist event,
    Emitter<MovieDetailState> emit,
  ) async {
    final result = await removeWatchlist.execute(event.movie);
    var message = '';
    result.fold(
      (failure) => message = failure.message,
      (successMessage) => message = successMessage,
    );
    final status = await getWatchListStatus.execute(event.movie.id);
    emit(state.copyWith(
      watchlistMessage: message,
      isAddedToWatchlist: status,
    ));
  }
}
