import 'package:ditonton_analytics/injection.dart';
import 'package:ditonton_core/config/tmdb_config.dart';
import 'package:ditonton_core/injection.dart';
import 'package:ditonton_core/network/pinned_http_client.dart';
import 'package:ditonton_movie/data/datasources/movie_database_schema.dart';
import 'package:ditonton_movie/injection.dart';
import 'package:ditonton_tv_series/data/datasources/tv_series_database_schema.dart';
import 'package:ditonton_tv_series/injection.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

final locator = GetIt.instance;

const tmdbConfig = TmdbConfig(apiKey: String.fromEnvironment('TMDB_API_KEY'));

Future<void> init() async {
  if (tmdbConfig.apiKey.isEmpty) {
    throw StateError(
      'TMDB_API_KEY is not configured. Run with '
      '--dart-define=TMDB_API_KEY=<key> or '
      '--dart-define-from-file=config/tmdb.json',
    );
  }

  final certificateData = await rootBundle.load(
    'certificates/themoviedb_org.pem',
  );
  final pinnedHttpClient = createPinnedHttpClient(
    certificateBytes: certificateData.buffer.asUint8List(
      certificateData.offsetInBytes,
      certificateData.lengthInBytes,
    ),
  );

  registerCore(
    locator,
    schemas: const [movieWatchlistSchema, tvSeriesWatchlistSchema],
    httpClient: pinnedHttpClient,
  );
  registerAnalyticsModule(locator);
  registerMovieModule(locator, tmdbConfig: tmdbConfig);
  registerTvSeriesModule(locator, tmdbConfig: tmdbConfig);
}
