import 'package:ditonton_core/data/datasources/db/database_helper.dart';

const String tvSeriesWatchlistTable = 'watchlist_tv_series';

const TableSchema tvSeriesWatchlistSchema = TableSchema(
  name: tvSeriesWatchlistTable,
  introducedInVersion: 2,
  createSql: '''
      CREATE TABLE watchlist_tv_series (
        id INTEGER PRIMARY KEY,
        name TEXT,
        overview TEXT,
        posterPath TEXT
      );
    ''',
);
