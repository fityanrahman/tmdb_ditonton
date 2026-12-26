import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/domain/usecases/get_watchlist_movies.dart';
import 'package:ditonton_movie/presentation/cubit/watchlist_movie_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WatchlistMovieCubit extends Cubit<WatchlistMovieState> {
  final GetWatchlistMovies getWatchlistMovies;

  WatchlistMovieCubit({required this.getWatchlistMovies})
      : super(const WatchlistMovieState());

  Future<void> fetchWatchlistMovies() async {
    emit(state.copyWith(watchlistState: RequestState.Loading));

    final result = await getWatchlistMovies.execute();
    result.fold(
      (failure) => emit(state.copyWith(
        watchlistState: RequestState.Error,
        message: failure.message,
      )),
      (moviesData) => emit(state.copyWith(
        watchlistState: RequestState.Loaded,
        watchlistMovies: moviesData,
      )),
    );
  }
}
