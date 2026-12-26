import 'package:ditonton_movie/domain/usecases/get_watchlist_movies.dart';
import 'package:ditonton_movie/domain/usecases/search_movies.dart';
import 'package:ditonton_tv_series/domain/usecases/get_watchlist_tv_series.dart';
import 'package:ditonton_tv_series/domain/usecases/search_tv_series.dart';
import 'package:mockito/annotations.dart';

@GenerateMocks([
  SearchMovies,
  SearchTvSeries,
  GetWatchlistMovies,
  GetWatchlistTvSeries,
])
void main() {}
