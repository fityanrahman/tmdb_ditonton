import 'package:ditonton/main.dart' as app;
import 'package:ditonton_core/presentation/widgets/poster_list.dart';
import 'package:ditonton_movie/presentation/widgets/movie_card_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/fake_tmdb_client.dart';
import 'helpers/test_app_dependencies.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('complete movie search, detail, and watchlist flow', (
    WidgetTester tester,
  ) async {
    await resetWatchlistDatabase();
    final fakeTmdb = FakeTmdbClient();
    await configureTestDependencies(fakeTmdb.client);

    await tester.pumpWidget(app.MyApp());

    await pumpUntil(
      tester,
      () => find.text('Now Playing').evaluate().isNotEmpty,
      description: 'movie home content',
    );
    await pumpUntil(
      tester,
      () => find.byType(PosterList).evaluate().length == 3,
      description: 'movie poster sections',
    );

    // Switch to TV series via the drawer.
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('TV Series'));
    await tester.pump(const Duration(milliseconds: 400));

    await pumpUntil(
      tester,
      () => find.text('Airing Today').evaluate().isNotEmpty,
      description: 'TV home content',
    );
    await pumpUntil(
      tester,
      () => find.byType(PosterList).evaluate().length == 3,
      description: 'TV poster sections',
    );
    expect(fakeTmdb.requestedPaths, contains('/3/tv/airing_today'));

    // Search for the fake movie.
    await tester.tap(find.byIcon(Icons.search));
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntil(
      tester,
      () => find.text('Search Result').evaluate().isNotEmpty,
      description: 'search page',
    );

    await tester.enterText(find.byType(TextField), fakeMovieTitle);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await pumpUntil(
      tester,
      () => find.byType(MovieCard).evaluate().isNotEmpty,
      description: 'movie search result',
    );

    // Open the movie detail page and add it to the watchlist.
    await tester.tap(find.byType(MovieCard));
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntil(
      tester,
      () => find.text(fakeMovieOverview).evaluate().isNotEmpty,
      description: 'movie detail content',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Watchlist'));
    await tester.pump();
    await pumpUntil(
      tester,
      () => find.text('Added to Watchlist').evaluate().isNotEmpty,
      description: 'add watchlist snackbar',
    );

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntil(
      tester,
      () => find.text('Search Result').evaluate().isNotEmpty,
      description: 'search page after detail',
    );

    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntil(
      tester,
      () => find.text('Ditonton').evaluate().isNotEmpty,
      description: 'home page after search',
    );

    // Open watchlist and verify the movie was persisted in SQLite.
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Watchlist'));
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntil(
      tester,
      () => find.byType(MovieCard).evaluate().isNotEmpty,
      description: 'movie in watchlist',
    );
    expect(find.byType(MovieCard), findsOneWidget);
    expect(find.text(fakeMovieTitle), findsOneWidget);

    // Open the movie from the watchlist and remove it.
    await tester.tap(find.byType(MovieCard));
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntil(
      tester,
      () => find.byIcon(Icons.check).evaluate().isNotEmpty,
      description: 'watchlist status loaded on detail',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Watchlist'));
    await tester.pump();
    await pumpUntil(
      tester,
      () => find.text('Removed from Watchlist').evaluate().isNotEmpty,
      description: 'remove watchlist snackbar',
    );

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntil(
      tester,
      () => find.byType(MovieCard).evaluate().isEmpty,
      description: 'watchlist empty after removal',
    );
    expect(find.byType(MovieCard), findsNothing);
  });
}

Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  required String description,
  Duration timeout = const Duration(seconds: 15),
}) async {
  final end = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(end)) {
      fail('Timed out waiting for $description');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}
