import 'package:ditonton/injection.dart' as di;
import 'package:ditonton_analytics/analytics.dart';
import 'package:ditonton_core/analytics/analytics_service.dart';
import 'package:ditonton_core/analytics/crashlytics_service.dart';
import 'package:ditonton_core/config/tmdb_config.dart';
import 'package:ditonton_core/injection.dart';
import 'package:ditonton_movie/data/datasources/movie_database_schema.dart';
import 'package:ditonton_movie/injection.dart';
import 'package:ditonton_tv_series/data/datasources/tv_series_database_schema.dart';
import 'package:ditonton_tv_series/injection.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

const testTmdbConfig = TmdbConfig(apiKey: 'test-api-key');

Future<void> configureTestDependencies(http.Client httpClient) async {
  await di.locator.reset();

  registerCore(
    di.locator,
    schemas: const [movieWatchlistSchema, tvSeriesWatchlistSchema],
    httpClient: httpClient,
  );
  di.locator.registerLazySingleton<AnalyticsService>(
    () => const NoopAnalyticsService(),
  );
  di.locator.registerLazySingleton<CrashlyticsService>(
    () => const NoopCrashlyticsService(),
  );
  di.locator.registerLazySingleton<AnalyticsRouteObserver>(
    () => AnalyticsRouteObserver(di.locator<AnalyticsService>()),
  );
  registerMovieModule(di.locator, tmdbConfig: testTmdbConfig);
  registerTvSeriesModule(di.locator, tmdbConfig: testTmdbConfig);
}

Future<void> resetWatchlistDatabase() async {
  final databasesPath = await getDatabasesPath();
  await deleteDatabase('$databasesPath/ditonton.db');
}
