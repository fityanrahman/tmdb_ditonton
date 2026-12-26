import 'dart:convert';

import 'package:ditonton_core/common/exception.dart';
import 'package:ditonton_core/config/tmdb_config.dart';
import 'package:ditonton_tv_series/data/models/tv_series_detail/tv_series_detail.dart';
import 'package:ditonton_tv_series/data/models/tv_series_list/tv_series_model.dart';
import 'package:ditonton_tv_series/data/models/tv_series_list/tv_series_response.dart';
import 'package:http/http.dart' as http;

abstract class TvSeriesRemoteDataSource {
  Future<List<TvSeriesModel>> getNowPlayingTvSeries();
  Future<List<TvSeriesModel>> getPopularTvSeries();
  Future<List<TvSeriesModel>> getTopRatedTvSeries();
  Future<TvSeriesDetailModel> getTvSeriesDetail(int id);
  Future<List<TvSeriesModel>> getTvSeriesRecommendations(int id);
  Future<List<TvSeriesModel>> searchTvSeries(String query);
}

class TvSeriesRemoteDataSourceImpl implements TvSeriesRemoteDataSource {
  final http.Client client;
  final TmdbConfig tmdbConfig;

  TvSeriesRemoteDataSourceImpl({
    required this.client,
    required this.tmdbConfig,
  });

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
  Future<List<TvSeriesModel>> getNowPlayingTvSeries() async {
    final response = await _get('/tv/airing_today');
    return TvSeriesResponse.fromJson(jsonDecode(response.body)).tvSeriesList;
  }

  @override
  Future<TvSeriesDetailModel> getTvSeriesDetail(int id) async {
    final response = await _get('/tv/$id');
    return TvSeriesDetailModel.fromJson(jsonDecode(response.body));
  }

  @override
  Future<List<TvSeriesModel>> getTvSeriesRecommendations(int id) async {
    final response = await _get('/tv/$id/recommendations');
    return TvSeriesResponse.fromJson(jsonDecode(response.body)).tvSeriesList;
  }

  @override
  Future<List<TvSeriesModel>> getPopularTvSeries() async {
    final response = await _get('/tv/popular');
    return TvSeriesResponse.fromJson(jsonDecode(response.body)).tvSeriesList;
  }

  @override
  Future<List<TvSeriesModel>> getTopRatedTvSeries() async {
    final response = await _get('/tv/top_rated');
    return TvSeriesResponse.fromJson(jsonDecode(response.body)).tvSeriesList;
  }

  @override
  Future<List<TvSeriesModel>> searchTvSeries(String query) async {
    final response = await _get('/search/tv', {'query': query});
    return TvSeriesResponse.fromJson(jsonDecode(response.body)).tvSeriesList;
  }
}
