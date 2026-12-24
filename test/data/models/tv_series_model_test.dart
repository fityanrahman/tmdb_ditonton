import 'dart:convert';

import 'package:ditonton/tv_series/data/models/tv_series_list/tv_series_model.dart';
import 'package:ditonton/tv_series/data/models/tv_series_list/tv_series_response.dart';
import 'package:ditonton/tv_series/domain/entities/tv_series_list/tv_series.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../json_reader.dart';

void main() {
  final tTvSeriesModel = TvSeriesModel(
    adult: false,
    backdropPath: '/backdrop.jpg',
    genreIds: [18, 80],
    id: 1396,
    originalTitle: 'Breaking Bad',
    overview: 'Overview',
    popularity: 100.0,
    posterPath: '/poster.jpg',
    releaseDate: '2008-01-20',
    name: 'Breaking Bad',
    voteAverage: 8.9,
    voteCount: 1000,
  );

  final tTvSeries = TvSeries(
    adult: false,
    backdropPath: '/backdrop.jpg',
    genreIds: [18, 80],
    id: 1396,
    originalTitle: 'Breaking Bad',
    overview: 'Overview',
    popularity: 100.0,
    posterPath: '/poster.jpg',
    releaseDate: '2008-01-20',
    name: 'Breaking Bad',
    voteAverage: 8.9,
    voteCount: 1000,
  );

  test('should be a subclass of TvSeries entity', () async {
    final result = tTvSeriesModel.toEntity();
    expect(result, tTvSeries);
  });

  test('should return a valid model from JSON', () async {
    final Map<String, dynamic> jsonMap = json.decode(
      readJson('dummy_data/tv_series_popular.json'),
    );
    final result = TvSeriesResponse.fromJson(jsonMap);

    expect(result.tvSeriesList, [tTvSeriesModel]);
  });
}
