import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton_movie/presentation/provider/movie_search_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/tv_series_search_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../../helpers/shell_mocks.mocks.dart';

void main() {
  late MockMovieSearchNotifier mockMovieSearchNotifier;
  late MockTvSeriesSearchNotifier mockTvSeriesSearchNotifier;

  setUp(() {
    mockMovieSearchNotifier = MockMovieSearchNotifier();
    mockTvSeriesSearchNotifier = MockTvSeriesSearchNotifier();
  });

  Widget _makeTestableWidget(Widget body) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MovieSearchNotifier>.value(
          value: mockMovieSearchNotifier,
        ),
        ChangeNotifierProvider<TvSeriesSearchNotifier>.value(
          value: mockTvSeriesSearchNotifier,
        ),
      ],
      child: MaterialApp(
        home: body,
      ),
    );
  }

  testWidgets('Search page should search movies by default',
      (WidgetTester tester) async {
    when(mockMovieSearchNotifier.state).thenReturn(RequestState.Empty);

    await tester.pumpWidget(_makeTestableWidget(SearchPage()));
    await tester.enterText(find.byType(TextField), 'Spider-Man');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    verify(mockMovieSearchNotifier.fetchMovieSearch('Spider-Man')).called(1);
  });

  testWidgets('Search page should search TV series when selected',
      (WidgetTester tester) async {
    when(mockMovieSearchNotifier.state).thenReturn(RequestState.Empty);
    when(mockTvSeriesSearchNotifier.state).thenReturn(RequestState.Empty);

    await tester.pumpWidget(_makeTestableWidget(SearchPage()));
    await tester.tap(find.text('TV Series'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Breaking Bad');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    verify(mockTvSeriesSearchNotifier.fetchTvSeriesSearch('Breaking Bad'))
        .called(1);
  });
}
