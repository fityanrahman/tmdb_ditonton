import 'package:ditonton_core/data/datasources/db/database_helper.dart';

const String movieWatchlistTable = 'watchlist';

const TableSchema movieWatchlistSchema = TableSchema(
  name: movieWatchlistTable,
  introducedInVersion: 1,
  createSql: '''
      CREATE TABLE watchlist (
        id INTEGER PRIMARY KEY,
        title TEXT,
        overview TEXT,
        posterPath TEXT
      );
    ''',
);
