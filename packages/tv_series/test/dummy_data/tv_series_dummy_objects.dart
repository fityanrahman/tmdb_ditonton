import 'package:ditonton_core/domain/entities/genre.dart';
import 'package:ditonton_tv_series/data/models/tv_series_table.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/tv_series_detail.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_list/tv_series.dart';

final testTvSeries = TvSeries(
  adult: false,
  backdropPath: 'backdropPath',
  genreIds: [1, 2, 3],
  id: 1,
  originalTitle: 'originalTitle',
  overview: 'overview',
  popularity: 1,
  posterPath: 'posterPath',
  releaseDate: 'releaseDate',
  name: 'name',
  voteAverage: 1,
  voteCount: 1,
);

final testTvSeriesList = [testTvSeries];

final testTvSeriesDetail = TvSeriesDetail(
  adult: false,
  backdropPath: 'backdropPath',
  genres: [Genre(id: 1, name: 'Action')],
  id: 1,
  originalTitle: 'originalTitle',
  overview: 'overview',
  posterPath: 'posterPath',
  title: 'title',
  voteAverage: 1,
  voteCount: 1,
);

final testSeasons = [
  Season(
    airDate: DateTime(2008, 1, 20),
    episodeCount: 7,
    id: 3572,
    name: 'Season 1',
    overview: 'Season 1 overview',
    posterPath: '/season1.jpg',
    seasonNumber: 1,
    voteAverage: 8.0,
  ),
  Season(
    airDate: DateTime(2013, 9, 29),
    episodeCount: 16,
    id: 62161,
    name: 'Season 5',
    overview: 'Season 5 overview',
    posterPath: '/season5.jpg',
    seasonNumber: 5,
    voteAverage: 9.0,
  ),
];

final testTvSeriesDetailWithSeasons = TvSeriesDetail(
  adult: false,
  backdropPath: 'backdropPath',
  genres: [Genre(id: 1, name: 'Action')],
  id: 1,
  originalTitle: 'originalTitle',
  overview: 'overview',
  posterPath: 'posterPath',
  title: 'title',
  voteAverage: 1,
  voteCount: 1,
  seasons: testSeasons,
);

final testWatchlistTvSeries = TvSeries.watchlist(
  id: 1,
  name: 'title',
  posterPath: 'posterPath',
  overview: 'overview',
);

final testTvSeriesTable = TvSeriesTable(
  id: 1,
  name: 'title',
  posterPath: 'posterPath',
  overview: 'overview',
);

final testTvSeriesMap = {
  'id': 1,
  'name': 'title',
  'overview': 'overview',
  'posterPath': 'posterPath',
};
