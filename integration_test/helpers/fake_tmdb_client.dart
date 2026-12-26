import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const fakeMovieId = 42;
const fakeMovieTitle = 'Fake Movie';
const fakeMovieOverview = 'A fake movie for integration testing';
const fakeTvSeriesId = 99;
const fakeTvSeriesTitle = 'Fake Series';

class FakeTmdbClient {
  final List<String> requestedPaths = [];

  late final http.Client client = MockClient((request) async {
    requestedPaths.add(request.url.path);

    if (request.url.path == '/3/movie/now_playing' ||
        request.url.path == '/3/movie/popular' ||
        request.url.path == '/3/movie/top_rated' ||
        request.url.path == '/3/search/movie') {
      return _jsonResponse({
        'results': [_fakeMovieJson],
      });
    }

    if (request.url.path == '/3/tv/airing_today' ||
        request.url.path == '/3/tv/popular' ||
        request.url.path == '/3/tv/top_rated' ||
        request.url.path == '/3/search/tv') {
      return _jsonResponse({
        'results': [_fakeTvSeriesJson],
      });
    }

    if (request.url.path == '/3/movie/$fakeMovieId') {
      return _jsonResponse(_fakeMovieDetailJson);
    }

    if (request.url.path == '/3/movie/$fakeMovieId/recommendations' ||
        request.url.path == '/3/tv/$fakeTvSeriesId/recommendations') {
      return _jsonResponse({'results': <Map<String, dynamic>>[]});
    }

    if (request.url.path == '/3/tv/$fakeTvSeriesId') {
      return _jsonResponse(_fakeTvSeriesDetailJson);
    }

    return http.Response('Not Found', 404);
  });

  http.Response _jsonResponse(Map<String, dynamic> body) {
    return http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }
}

const Map<String, dynamic> _fakeMovieJson = {
  'adult': false,
  'backdrop_path': '/fake_backdrop.jpg',
  'genre_ids': [28],
  'id': fakeMovieId,
  'original_title': fakeMovieTitle,
  'overview': fakeMovieOverview,
  'popularity': 10.0,
  'poster_path': '/fake_movie.jpg',
  'release_date': '2024-01-01',
  'title': fakeMovieTitle,
  'video': false,
  'vote_average': 7.5,
  'vote_count': 100,
};

const Map<String, dynamic> _fakeTvSeriesJson = {
  'adult': false,
  'backdrop_path': '/fake_tv_backdrop.jpg',
  'genre_ids': [18],
  'id': fakeTvSeriesId,
  'original_name': fakeTvSeriesTitle,
  'overview': 'A fake TV series for integration testing',
  'popularity': 20.0,
  'poster_path': '/fake_series.jpg',
  'release_date': '2023-05-05',
  'name': fakeTvSeriesTitle,
  'vote_average': 8.1,
  'vote_count': 200,
};

const Map<String, dynamic> _fakeMovieDetailJson = {
  'adult': false,
  'backdrop_path': '/fake_backdrop.jpg',
  'budget': 1000,
  'genres': [
    {'id': 28, 'name': 'Action'},
  ],
  'homepage': 'https://example.com',
  'id': fakeMovieId,
  'imdb_id': 'tt0000001',
  'original_language': 'en',
  'original_title': fakeMovieTitle,
  'overview': fakeMovieOverview,
  'popularity': 10.0,
  'poster_path': '/fake_movie.jpg',
  'release_date': '2024-01-01',
  'revenue': 5000,
  'runtime': 120,
  'status': 'Released',
  'tagline': 'Fake tagline',
  'title': fakeMovieTitle,
  'video': false,
  'vote_average': 7.5,
  'vote_count': 100,
};

const Map<String, dynamic> _fakeTvSeriesDetailJson = {
  'adult': false,
  'backdrop_path': '/fake_tv_backdrop.jpg',
  'created_by': [],
  'episode_run_time': [45],
  'first_air_date': '2023-05-05',
  'genres': [
    {'id': 18, 'name': 'Drama'},
  ],
  'homepage': 'https://example.com',
  'id': fakeTvSeriesId,
  'in_production': false,
  'languages': ['en'],
  'last_air_date': '2023-08-08',
  'last_episode_to_air': null,
  'name': fakeTvSeriesTitle,
  'next_episode_to_air': null,
  'networks': [],
  'number_of_episodes': 10,
  'number_of_seasons': 1,
  'origin_country': ['US'],
  'original_language': 'en',
  'original_name': fakeTvSeriesTitle,
  'overview': 'A fake TV series for integration testing',
  'popularity': 20.0,
  'poster_path': '/fake_series.jpg',
  'production_companies': [],
  'production_countries': [],
  'seasons': [
    {
      'air_date': '2023-05-05',
      'episode_count': 10,
      'id': 1,
      'name': 'Season 1',
      'overview': 'Season 1 overview',
      'poster_path': '/season1.jpg',
      'season_number': 1,
      'vote_average': 8.0,
    },
  ],
  'spoken_languages': [],
  'status': 'Ended',
  'tagline': 'Fake tagline',
  'type': 'Scripted',
  'vote_average': 8.1,
  'vote_count': 200,
};
