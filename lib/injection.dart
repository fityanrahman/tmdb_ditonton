import 'package:ditonton_analytics/injection.dart';
import 'package:ditonton_core/injection.dart';
import 'package:ditonton_movie/data/datasources/movie_database_schema.dart';
import 'package:ditonton_movie/injection.dart';
import 'package:ditonton_tv_series/data/datasources/tv_series_database_schema.dart';
import 'package:ditonton_tv_series/injection.dart';
import 'package:get_it/get_it.dart';

final locator = GetIt.instance;

void init() {
  registerCore(
    locator,
    schemas: const [movieWatchlistSchema, tvSeriesWatchlistSchema],
  );
  registerAnalyticsModule(locator);
  registerMovieModule(locator);
  registerTvSeriesModule(locator);
}
