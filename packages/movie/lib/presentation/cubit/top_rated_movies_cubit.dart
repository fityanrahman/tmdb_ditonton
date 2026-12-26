import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/domain/usecases/get_top_rated_movies.dart';
import 'package:ditonton_movie/presentation/cubit/top_rated_movies_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TopRatedMoviesCubit extends Cubit<TopRatedMoviesState> {
  final GetTopRatedMovies getTopRatedMovies;

  TopRatedMoviesCubit({required this.getTopRatedMovies})
      : super(const TopRatedMoviesState());

  Future<void> fetchTopRatedMovies() async {
    emit(state.copyWith(state: RequestState.Loading));

    final result = await getTopRatedMovies.execute();
    result.fold(
      (failure) => emit(state.copyWith(
        state: RequestState.Error,
        message: failure.message,
      )),
      (moviesData) => emit(state.copyWith(
        state: RequestState.Loaded,
        movies: moviesData,
      )),
    );
  }
}
