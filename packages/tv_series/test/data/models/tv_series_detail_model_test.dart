import 'dart:convert';

import 'package:ditonton_core/domain/entities/genre.dart';
import 'package:ditonton_tv_series/data/models/tv_series_detail/tv_series_detail.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart' as domain;
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/tv_series_detail.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../json_reader.dart';

void main() {
  final tTvSeriesDetail = TvSeriesDetail(
    adult: false,
    backdropPath: '/backdrop.jpg',
    genres: [Genre(id: 18, name: 'Drama')],
    id: 1396,
    originalTitle: 'Breaking Bad',
    overview: 'Overview',
    posterPath: '/poster.jpg',
    title: 'Breaking Bad',
    voteAverage: 8.9,
    voteCount: 1000,
    seasons: [
      domain.Season(
        airDate: DateTime(2008, 1, 20),
        episodeCount: 7,
        id: 3572,
        name: 'Season 1',
        overview: 'Season 1 overview',
        posterPath: '/season1.jpg',
        seasonNumber: 1,
        voteAverage: 8.0,
      ),
      domain.Season(
        airDate: DateTime(2013, 9, 29),
        episodeCount: 16,
        id: 62161,
        name: 'Season 5',
        overview: 'Season 5 overview',
        posterPath: '/season5.jpg',
        seasonNumber: 5,
        voteAverage: 9.0,
      ),
    ],
  );

  test('should be a subclass of TvSeriesDetail entity', () async {
    final Map<String, dynamic> jsonMap = json.decode(
      readJson('dummy_data/tv_series_detail.json'),
    );
    final result = TvSeriesDetailModel.fromJson(jsonMap).toEntity();

    expect(result, tTvSeriesDetail);
  });

  test('should map seasons from JSON to Season entities', () async {
    final Map<String, dynamic> jsonMap = json.decode(
      readJson('dummy_data/tv_series_detail.json'),
    );
    final result = TvSeriesDetailModel.fromJson(jsonMap).toEntity();

    expect(result.seasons.length, 2);
    expect(result.seasons.first.name, 'Season 1');
    expect(result.seasons.first.airDate, DateTime(2008, 1, 20));
    expect(result.seasons.first.episodeCount, 7);
    expect(result.seasons.last.name, 'Season 5');
    expect(result.seasons.last.posterPath, '/season5.jpg');
  });
}
