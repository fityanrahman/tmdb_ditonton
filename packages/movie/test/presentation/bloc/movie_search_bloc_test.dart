import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_bloc.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_event.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockSearchMovies mockSearchMovies;

  setUp(() {
    mockSearchMovies = MockSearchMovies();
  });

  MovieSearchBloc buildBloc() => MovieSearchBloc(searchMovies: mockSearchMovies);

  test('initial state should be empty', () {
    expect(buildBloc().state, const MovieSearchState());
  });

  blocTest<MovieSearchBloc, MovieSearchState>(
    'search movies emits loading then loaded',
    build: () {
      when(mockSearchMovies.execute('Spider-Man'))
          .thenAnswer((_) async => Right(testMovieList));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const SearchMoviesRequested('Spider-Man')),
    expect: () => [
      const MovieSearchState(state: RequestState.Loading),
      MovieSearchState(
        state: RequestState.Loaded,
        searchResult: testMovieList,
      ),
    ],
    verify: (_) => verify(mockSearchMovies.execute('Spider-Man')).called(1),
  );

  blocTest<MovieSearchBloc, MovieSearchState>(
    'search movies emits error when request fails',
    build: () {
      when(mockSearchMovies.execute('Spider-Man'))
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const SearchMoviesRequested('Spider-Man')),
    expect: () => [
      const MovieSearchState(state: RequestState.Loading),
      const MovieSearchState(
        state: RequestState.Error,
        message: 'Server Failure',
      ),
    ],
  );
}
