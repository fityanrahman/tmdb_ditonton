import 'package:dartz/dartz.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton_movie/domain/entities/movie.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_bloc.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_list/tv_series.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/shell_mocks.mocks.dart';

void main() {
  late MockSearchMovies mockSearchMovies;
  late MockSearchTvSeries mockSearchTvSeries;
  late MovieSearchBloc movieSearchBloc;
  late TvSeriesSearchBloc tvSeriesSearchBloc;

  setUp(() {
    mockSearchMovies = MockSearchMovies();
    mockSearchTvSeries = MockSearchTvSeries();
    movieSearchBloc = MovieSearchBloc(searchMovies: mockSearchMovies);
    tvSeriesSearchBloc =
        TvSeriesSearchBloc(searchTvSeries: mockSearchTvSeries);
  });

  tearDown(() async {
    await movieSearchBloc.close();
    await tvSeriesSearchBloc.close();
  });

  Widget _makeTestableWidget(Widget body) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MovieSearchBloc>.value(value: movieSearchBloc),
        BlocProvider<TvSeriesSearchBloc>.value(value: tvSeriesSearchBloc),
      ],
      child: MaterialApp(
        home: body,
      ),
    );
  }

  testWidgets('Search page should search movies by default',
      (WidgetTester tester) async {
    when(mockSearchMovies.execute('Spider-Man'))
        .thenAnswer((_) async => Right(<Movie>[]));

    await tester.pumpWidget(_makeTestableWidget(SearchPage()));
    await tester.enterText(find.byType(TextField), 'Spider-Man');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump();

    verify(mockSearchMovies.execute('Spider-Man')).called(1);
  });

  testWidgets('Search page should search TV series when selected',
      (WidgetTester tester) async {
    when(mockSearchTvSeries.execute('Breaking Bad'))
        .thenAnswer((_) async => Right(<TvSeries>[]));

    await tester.pumpWidget(_makeTestableWidget(SearchPage()));
    await tester.tap(find.text('TV Series'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Breaking Bad');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump();

    verify(mockSearchTvSeries.execute('Breaking Bad')).called(1);
  });
}
