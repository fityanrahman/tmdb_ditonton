import 'dart:convert';

import 'package:ditonton_core/common/exception.dart';
import 'package:ditonton_core/config/tmdb_config.dart';
import 'package:ditonton_tv_series/data/datasources/tv_series_remote_data_source.dart';
import 'package:ditonton_tv_series/data/models/tv_series_detail/tv_series_detail.dart';
import 'package:ditonton_tv_series/data/models/tv_series_list/tv_series_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';

import '../../helpers/test_helper_tv.mocks.dart';
import '../../json_reader.dart';

void main() {
  const testTmdbConfig = TmdbConfig(apiKey: 'test-api-key');

  Uri _expectedUri(String path, [Map<String, String>? query]) {
    return Uri.https('api.themoviedb.org', '/3$path', {
      'api_key': testTmdbConfig.apiKey,
      if (query != null) ...query,
    });
  }

  late TvSeriesRemoteDataSourceImpl dataSource;
  late MockHttpClient mockHttpClient;

  setUp(() {
    mockHttpClient = MockHttpClient();
    dataSource = TvSeriesRemoteDataSourceImpl(
      client: mockHttpClient,
      tmdbConfig: testTmdbConfig,
    );
  });

  group('get Now Playing TV Series', () {
    final tTvSeriesList = TvSeriesResponse.fromJson(
      json.decode(readJson('dummy_data/tv_series_now_playing.json')),
    ).tvSeriesList;

    test(
      'should return list of TvSeries Model when response code is 200',
      () async {
        when(mockHttpClient.get(_expectedUri('/tv/airing_today'))).thenAnswer(
          (_) async => http.Response(
            readJson('dummy_data/tv_series_now_playing.json'),
            200,
          ),
        );

        final result = await dataSource.getNowPlayingTvSeries();

        expect(result, equals(tTvSeriesList));
      },
    );

    test(
      'should throw ServerException when response code is 404 or other',
      () async {
        when(mockHttpClient.get(_expectedUri('/tv/airing_today')))
            .thenAnswer((_) async => http.Response('Not Found', 404));

        final call = dataSource.getNowPlayingTvSeries();

        expect(() => call, throwsA(isA<ServerException>()));
      },
    );
  });

  group('get Popular TV Series', () {
    final tTvSeriesList = TvSeriesResponse.fromJson(
      json.decode(readJson('dummy_data/tv_series_popular.json')),
    ).tvSeriesList;

    test(
      'should return list of tv series when response is success (200)',
      () async {
        when(mockHttpClient.get(_expectedUri('/tv/popular'))).thenAnswer(
          (_) async =>
              http.Response(readJson('dummy_data/tv_series_popular.json'), 200),
        );

        final result = await dataSource.getPopularTvSeries();

        expect(result, tTvSeriesList);
      },
    );

    test(
      'should throw ServerException when response code is 404 or other',
      () async {
        when(mockHttpClient.get(_expectedUri('/tv/popular')))
            .thenAnswer((_) async => http.Response('Not Found', 404));

        final call = dataSource.getPopularTvSeries();

        expect(() => call, throwsA(isA<ServerException>()));
      },
    );
  });

  group('get Top Rated TV Series', () {
    final tTvSeriesList = TvSeriesResponse.fromJson(
      json.decode(readJson('dummy_data/tv_series_top_rated.json')),
    ).tvSeriesList;

    test('should return list of tv series when response code is 200', () async {
      when(mockHttpClient.get(_expectedUri('/tv/top_rated'))).thenAnswer(
        (_) async =>
            http.Response(readJson('dummy_data/tv_series_top_rated.json'), 200),
      );

      final result = await dataSource.getTopRatedTvSeries();

      expect(result, tTvSeriesList);
    });

    test(
      'should throw ServerException when response code other than 200',
      () async {
        when(mockHttpClient.get(_expectedUri('/tv/top_rated')))
            .thenAnswer((_) async => http.Response('Not Found', 404));

        final call = dataSource.getTopRatedTvSeries();

        expect(() => call, throwsA(isA<ServerException>()));
      },
    );
  });

  group('get TV Series Detail', () {
    final tId = 1396;
    final tTvSeriesDetail = TvSeriesDetailModel.fromJson(
      json.decode(readJson('dummy_data/tv_series_detail.json')),
    ).toEntity();

    test('should return tv series detail when response code is 200', () async {
      when(mockHttpClient.get(_expectedUri('/tv/$tId'))).thenAnswer(
        (_) async =>
            http.Response(readJson('dummy_data/tv_series_detail.json'), 200),
      );

      final result = await dataSource.getTvSeriesDetail(tId);

      expect(result.toEntity(), equals(tTvSeriesDetail));
    });

    test(
      'should throw ServerException when response code is 404 or other',
      () async {
        when(mockHttpClient.get(_expectedUri('/tv/$tId')))
            .thenAnswer((_) async => http.Response('Not Found', 404));

        final call = dataSource.getTvSeriesDetail(tId);

        expect(() => call, throwsA(isA<ServerException>()));
      },
    );
  });

  group('get TV Series Recommendations', () {
    final tId = 1396;
    final tTvSeriesList = TvSeriesResponse.fromJson(
      json.decode(readJson('dummy_data/tv_series_recommendations.json')),
    ).tvSeriesList;

    test('should return list of tv series when response code is 200', () async {
      when(mockHttpClient.get(_expectedUri('/tv/$tId/recommendations')))
          .thenAnswer(
            (_) async => http.Response(
              readJson('dummy_data/tv_series_recommendations.json'),
              200,
            ),
          );

      final result = await dataSource.getTvSeriesRecommendations(tId);

      expect(result, equals(tTvSeriesList));
    });

    test(
      'should throw ServerException when response code is 404 or other',
      () async {
        when(mockHttpClient.get(_expectedUri('/tv/$tId/recommendations')))
            .thenAnswer((_) async => http.Response('Not Found', 404));

        final call = dataSource.getTvSeriesRecommendations(tId);

        expect(() => call, throwsA(isA<ServerException>()));
      },
    );
  });

  group('search TV Series', () {
    final tQuery = 'Breaking Bad';
    final tSearchResult = TvSeriesResponse.fromJson(
      json.decode(readJson('dummy_data/search_tv_series.json')),
    ).tvSeriesList;

    test('should return list of tv series when response code is 200', () async {
      when(
        mockHttpClient.get(_expectedUri('/search/tv', {'query': tQuery})),
      ).thenAnswer(
        (_) async =>
            http.Response(readJson('dummy_data/search_tv_series.json'), 200),
      );

      final result = await dataSource.searchTvSeries(tQuery);

      expect(result, tSearchResult);
    });

    test(
      'should throw ServerException when response code is other than 200',
      () async {
        when(mockHttpClient.get(_expectedUri('/search/tv', {'query': tQuery})))
            .thenAnswer((_) async => http.Response('Not Found', 404));

        final call = dataSource.searchTvSeries(tQuery);

        expect(() => call, throwsA(isA<ServerException>()));
      },
    );
  });
}
