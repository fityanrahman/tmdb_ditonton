import 'package:ditonton/data/datasources/db/database_helper.dart';
import 'package:ditonton/presentation/provider/watchlist_movie_notifier.dart';
import 'package:ditonton/presentation/provider/movie_search_notifier.dart';
import 'package:ditonton/tv_series/data/datasources/tv_series_local_data_source.dart';
import 'package:ditonton/tv_series/data/datasources/tv_series_remote_data_source.dart';
import 'package:ditonton/tv_series/domain/repositories/tv_series_repository.dart';
import 'package:ditonton/tv_series/domain/usecases/get_now_playing_tv_series.dart';
import 'package:ditonton/tv_series/domain/usecases/get_popular_tv_series.dart';
import 'package:ditonton/tv_series/domain/usecases/get_top_rated_tv_series.dart';
import 'package:ditonton/tv_series/domain/usecases/get_tv_series_detail.dart';
import 'package:ditonton/tv_series/domain/usecases/get_tv_series_recommendations.dart';
import 'package:ditonton/tv_series/domain/usecases/get_watchlist_status.dart';
import 'package:ditonton/tv_series/domain/usecases/get_watchlist_tv_series.dart';
import 'package:ditonton/tv_series/domain/usecases/remove_watchlist.dart';
import 'package:ditonton/tv_series/domain/usecases/save_watchlist.dart';
import 'package:ditonton/tv_series/domain/usecases/search_tv_series.dart';
import 'package:ditonton/tv_series/presentation/provider/popular_tv_series_notifier.dart';
import 'package:ditonton/tv_series/presentation/provider/top_rated_tv_series_notifier.dart';
import 'package:ditonton/tv_series/presentation/provider/tv_series_detail_notifier.dart';
import 'package:ditonton/tv_series/presentation/provider/tv_series_list_notifier.dart';
import 'package:ditonton/tv_series/presentation/provider/tv_series_search_notifier.dart';
import 'package:ditonton/tv_series/presentation/provider/watchlist_tv_series_notifier.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';

@GenerateMocks([
  TvSeriesRepository,
  TvSeriesRemoteDataSource,
  TvSeriesLocalDataSource,
  DatabaseHelper,
  GetNowPlayingTvSeries,
  GetPopularTvSeries,
  GetTopRatedTvSeries,
  GetTvSeriesDetail,
  GetTvSeriesRecommendations,
  SearchTvSeries,
  SaveWatchlist,
  RemoveWatchlist,
  GetWatchListStatus,
  GetWatchlistTvSeries,
  TvSeriesNotifier,
  PopularTvSeriesNotifier,
  TopRatedTvSeriesNotifier,
  TvSeriesDetailNotifier,
  TvSeriesSearchNotifier,
  WatchlistTvSeriesNotifier,
  WatchlistMovieNotifier,
  MovieSearchNotifier,
], customMocks: [
  MockSpec<http.Client>(as: #MockHttpClient)
])
void main() {}
