import 'dart:convert';

import 'package:ditonton_core/domain/entities/genre.dart';
import 'package:ditonton_tv_series/data/models/tv_series_detail/tv_series_detail.dart';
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
  );

  test('should be a subclass of TvSeriesDetail entity', () async {
    final Map<String, dynamic> jsonMap = json.decode(
      readJson('dummy_data/tv_series_detail.json'),
    );
    final result = TvSeriesDetailModel.fromJson(jsonMap).toEntity();

    expect(result, tTvSeriesDetail);
  });
}
