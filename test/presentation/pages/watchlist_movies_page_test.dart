import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/provider/watchlist_movie_notifier.dart';
import 'package:ditonton/tv_series/presentation/provider/watchlist_tv_series_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockWatchlistMovieNotifier mockMovieNotifier;
  late MockWatchlistTvSeriesNotifier mockTvSeriesNotifier;

  setUp(() {
    mockMovieNotifier = MockWatchlistMovieNotifier();
    mockTvSeriesNotifier = MockWatchlistTvSeriesNotifier();
  });

  Widget _makeTestableWidget(Widget body) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<WatchlistMovieNotifier>.value(
          value: mockMovieNotifier,
        ),
        ChangeNotifierProvider<WatchlistTvSeriesNotifier>.value(
          value: mockTvSeriesNotifier,
        ),
      ],
      child: MaterialApp(
        home: body,
      ),
    );
  }

  testWidgets('Watchlist page should show movie error message by default',
      (WidgetTester tester) async {
    when(mockMovieNotifier.watchlistState).thenReturn(RequestState.Error);
    when(mockMovieNotifier.message).thenReturn('Movie error');

    await tester.pumpWidget(_makeTestableWidget(WatchlistMoviesPage()));

    expect(find.text('Movie error'), findsOneWidget);
  });

  testWidgets('Watchlist page should switch to TV series watchlist',
      (WidgetTester tester) async {
    when(mockMovieNotifier.watchlistState).thenReturn(RequestState.Error);
    when(mockMovieNotifier.message).thenReturn('Movie error');
    when(mockTvSeriesNotifier.watchlistState).thenReturn(RequestState.Error);
    when(mockTvSeriesNotifier.message).thenReturn('TV series error');

    await tester.pumpWidget(_makeTestableWidget(WatchlistMoviesPage()));
    await tester.tap(find.text('TV Series'));
    await tester.pump();

    expect(find.text('TV series error'), findsOneWidget);
    verify(mockTvSeriesNotifier.fetchWatchlistTvSeries()).called(1);
  });
}
