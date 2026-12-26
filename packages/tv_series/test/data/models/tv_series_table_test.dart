import 'package:ditonton_tv_series/data/models/tv_series_table.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';

void main() {
  test('fromEntity should return TvSeriesTable from TvSeriesDetail', () {
    final result = TvSeriesTable.fromEntity(testTvSeriesDetail);
    expect(result, testTvSeriesTable);
  });

  test('fromMap should return TvSeriesTable from map', () {
    final result = TvSeriesTable.fromMap(testTvSeriesMap);
    expect(result, testTvSeriesTable);
  });

  test('toEntity should return TvSeries from TvSeriesTable', () {
    final result = testTvSeriesTable.toEntity();
    expect(result, testWatchlistTvSeries);
  });

  test('toJson should return map containing proper data', () {
    final result = testTvSeriesTable.toJson();
    expect(result, testTvSeriesMap);
  });
}
