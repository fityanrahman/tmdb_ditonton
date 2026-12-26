import 'package:ditonton_core/config/tmdb_config.dart';
import 'package:ditonton_movie/data/datasources/movie_local_data_source.dart';
import 'package:ditonton_movie/data/datasources/movie_remote_data_source.dart';
import 'package:ditonton_movie/data/repositories/movie_repository_impl.dart';
import 'package:ditonton_movie/domain/repositories/movie_repository.dart';
import 'package:ditonton_movie/domain/usecases/get_movie_detail.dart';
import 'package:ditonton_movie/domain/usecases/get_movie_recommendations.dart';
import 'package:ditonton_movie/domain/usecases/get_now_playing_movies.dart';
import 'package:ditonton_movie/domain/usecases/get_popular_movies.dart';
import 'package:ditonton_movie/domain/usecases/get_top_rated_movies.dart';
import 'package:ditonton_movie/domain/usecases/get_watchlist_movies.dart';
import 'package:ditonton_movie/domain/usecases/get_watchlist_status.dart';
import 'package:ditonton_movie/domain/usecases/remove_watchlist.dart';
import 'package:ditonton_movie/domain/usecases/save_watchlist.dart';
import 'package:ditonton_movie/domain/usecases/search_movies.dart';
import 'package:ditonton_movie/presentation/bloc/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_bloc.dart';
import 'package:ditonton_movie/presentation/cubit/movie_list_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/popular_movies_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/top_rated_movies_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/watchlist_movie_cubit.dart';
import 'package:get_it/get_it.dart';

void registerMovieModule(GetIt locator, {required TmdbConfig tmdbConfig}) {
  // blocs & cubits
  locator.registerFactory(
    () => MovieListCubit(
      getNowPlayingMovies: locator(),
      getPopularMovies: locator(),
      getTopRatedMovies: locator(),
    ),
  );
  locator.registerFactory(
    () => MovieDetailBloc(
      getMovieDetail: locator(),
      getMovieRecommendations: locator(),
      getWatchListStatus: locator(),
      saveWatchlist: locator(),
      removeWatchlist: locator(),
    ),
  );
  locator.registerFactory(() => MovieSearchBloc(searchMovies: locator()));
  locator.registerFactory(() => PopularMoviesCubit(locator()));
  locator.registerFactory(
    () => TopRatedMoviesCubit(getTopRatedMovies: locator()),
  );
  locator.registerFactory(
    () => WatchlistMovieCubit(getWatchlistMovies: locator()),
  );

  // use cases
  locator.registerLazySingleton(() => GetNowPlayingMovies(locator()));
  locator.registerLazySingleton(() => GetPopularMovies(locator()));
  locator.registerLazySingleton(() => GetTopRatedMovies(locator()));
  locator.registerLazySingleton(() => GetMovieDetail(locator()));
  locator.registerLazySingleton(() => GetMovieRecommendations(locator()));
  locator.registerLazySingleton(() => SearchMovies(locator()));
  locator.registerLazySingleton(() => GetWatchListStatus(locator()));
  locator.registerLazySingleton(() => SaveWatchlist(locator()));
  locator.registerLazySingleton(() => RemoveWatchlist(locator()));
  locator.registerLazySingleton(() => GetWatchlistMovies(locator()));

  // repository
  locator.registerLazySingleton<MovieRepository>(
    () => MovieRepositoryImpl(
      remoteDataSource: locator(),
      localDataSource: locator(),
    ),
  );

  // data sources
  locator.registerLazySingleton<MovieRemoteDataSource>(
    () => MovieRemoteDataSourceImpl(client: locator(), tmdbConfig: tmdbConfig),
  );
  locator.registerLazySingleton<MovieLocalDataSource>(
    () => MovieLocalDataSourceImpl(databaseHelper: locator()),
  );
}
