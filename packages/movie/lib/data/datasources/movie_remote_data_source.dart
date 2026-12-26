import 'dart:convert';

import 'package:ditonton_core/common/exception.dart';
import 'package:ditonton_core/config/tmdb_config.dart';
import 'package:ditonton_movie/data/models/movie_detail_model.dart';
import 'package:ditonton_movie/data/models/movie_model.dart';
import 'package:ditonton_movie/data/models/movie_response.dart';
import 'package:http/http.dart' as http;

abstract class MovieRemoteDataSource {
  Future<List<MovieModel>> getNowPlayingMovies();
  Future<List<MovieModel>> getPopularMovies();
  Future<List<MovieModel>> getTopRatedMovies();
  Future<MovieDetailResponse> getMovieDetail(int id);
  Future<List<MovieModel>> getMovieRecommendations(int id);
  Future<List<MovieModel>> searchMovies(String query);
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final http.Client client;
  final TmdbConfig tmdbConfig;

  MovieRemoteDataSourceImpl({required this.client, required this.tmdbConfig});

  Future<http.Response> _get(
    String path, [
    Map<String, String>? queryParameters,
  ]) async {
    final response = await client.get(
      tmdbConfig.buildUri(path, queryParameters),
    );
    if (response.statusCode == 200) {
      return response;
    }
    throw ServerException();
  }

  @override
  Future<List<MovieModel>> getNowPlayingMovies() async {
    final response = await _get('/movie/now_playing');
    return MovieResponse.fromJson(jsonDecode(response.body)).movieList;
  }

  @override
  Future<MovieDetailResponse> getMovieDetail(int id) async {
    final response = await _get('/movie/$id');
    return MovieDetailResponse.fromJson(jsonDecode(response.body));
  }

  @override
  Future<List<MovieModel>> getMovieRecommendations(int id) async {
    final response = await _get('/movie/$id/recommendations');
    return MovieResponse.fromJson(jsonDecode(response.body)).movieList;
  }

  @override
  Future<List<MovieModel>> getPopularMovies() async {
    final response = await _get('/movie/popular');
    return MovieResponse.fromJson(jsonDecode(response.body)).movieList;
  }

  @override
  Future<List<MovieModel>> getTopRatedMovies() async {
    final response = await _get('/movie/top_rated');
    return MovieResponse.fromJson(jsonDecode(response.body)).movieList;
  }

  @override
  Future<List<MovieModel>> searchMovies(String query) async {
    final response = await _get('/search/movie', {'query': query});
    return MovieResponse.fromJson(jsonDecode(response.body)).movieList;
  }
}
