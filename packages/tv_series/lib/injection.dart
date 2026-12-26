import 'package:ditonton_tv_series/data/datasources/tv_series_local_data_source.dart';
import 'package:ditonton_tv_series/data/datasources/tv_series_remote_data_source.dart';
import 'package:ditonton_tv_series/data/repositories/tv_series_repository_impl.dart';
import 'package:ditonton_tv_series/domain/repositories/tv_series_repository.dart';
import 'package:ditonton_tv_series/domain/usecases/get_now_playing_tv_series.dart';
import 'package:ditonton_tv_series/domain/usecases/get_popular_tv_series.dart';
import 'package:ditonton_tv_series/domain/usecases/get_top_rated_tv_series.dart';
import 'package:ditonton_tv_series/domain/usecases/get_tv_series_detail.dart';
import 'package:ditonton_tv_series/domain/usecases/get_tv_series_recommendations.dart';
import 'package:ditonton_tv_series/domain/usecases/get_watchlist_status.dart';
import 'package:ditonton_tv_series/domain/usecases/get_watchlist_tv_series.dart';
import 'package:ditonton_tv_series/domain/usecases/remove_watchlist.dart';
import 'package:ditonton_tv_series/domain/usecases/save_watchlist.dart';
import 'package:ditonton_tv_series/domain/usecases/search_tv_series.dart';
import 'package:ditonton_tv_series/presentation/provider/popular_tv_series_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/top_rated_tv_series_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/tv_series_detail_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/tv_series_list_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/tv_series_search_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/watchlist_tv_series_notifier.dart';
import 'package:get_it/get_it.dart';

void registerTvSeriesModule(GetIt locator) {
  // providers
  locator.registerFactory(
    () => TvSeriesNotifier(
      getNowPlayingTvSeries: locator(),
      getPopularTvSeries: locator(),
      getTopRatedTvSeries: locator(),
    ),
  );
  locator.registerFactory(() => PopularTvSeriesNotifier(locator()));
  locator.registerFactory(
    () => TopRatedTvSeriesNotifier(getTopRatedTvSeries: locator()),
  );
  locator.registerFactory(
    () => TvSeriesDetailNotifier(
      getTvSeriesDetail: locator(),
      getTvSeriesRecommendations: locator(),
      getWatchListStatus: locator(),
      saveWatchlist: locator(),
      removeWatchlist: locator(),
    ),
  );
  locator.registerFactory(
    () => TvSeriesSearchNotifier(searchTvSeries: locator()),
  );
  locator.registerFactory(
    () => WatchlistTvSeriesNotifier(getWatchlistTvSeries: locator()),
  );

  // use cases
  locator.registerLazySingleton(() => GetNowPlayingTvSeries(locator()));
  locator.registerLazySingleton(() => GetPopularTvSeries(locator()));
  locator.registerLazySingleton(() => GetTopRatedTvSeries(locator()));
  locator.registerLazySingleton(() => GetTvSeriesDetail(locator()));
  locator.registerLazySingleton(() => GetTvSeriesRecommendations(locator()));
  locator.registerLazySingleton(() => SearchTvSeries(locator()));
  locator.registerLazySingleton(() => GetWatchListStatus(locator()));
  locator.registerLazySingleton(() => SaveWatchlist(locator()));
  locator.registerLazySingleton(() => RemoveWatchlist(locator()));
  locator.registerLazySingleton(() => GetWatchlistTvSeries(locator()));

  // repository
  locator.registerLazySingleton<TvSeriesRepository>(
    () => TvSeriesRepositoryImpl(
      remoteDataSource: locator(),
      localDataSource: locator(),
    ),
  );

  // data sources
  locator.registerLazySingleton<TvSeriesRemoteDataSource>(
    () => TvSeriesRemoteDataSourceImpl(client: locator()),
  );
  locator.registerLazySingleton<TvSeriesLocalDataSource>(
    () => TvSeriesLocalDataSourceImpl(databaseHelper: locator()),
  );
}
