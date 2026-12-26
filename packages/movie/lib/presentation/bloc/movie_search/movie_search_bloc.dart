import 'package:bloc/bloc.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/domain/usecases/search_movies.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_event.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_state.dart';

class MovieSearchBloc extends Bloc<MovieSearchEvent, MovieSearchState> {
  final SearchMovies searchMovies;

  MovieSearchBloc({required this.searchMovies})
      : super(const MovieSearchState()) {
    on<SearchMoviesRequested>(_onSearchMoviesRequested);
  }

  Future<void> _onSearchMoviesRequested(
    SearchMoviesRequested event,
    Emitter<MovieSearchState> emit,
  ) async {
    emit(state.copyWith(state: RequestState.Loading));

    final result = await searchMovies.execute(event.query);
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
