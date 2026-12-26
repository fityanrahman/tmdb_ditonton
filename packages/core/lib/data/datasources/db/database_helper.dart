import 'package:sqflite/sqflite.dart';

class TableSchema {
  final String name;
  final String createSql;
  final int introducedInVersion;

  const TableSchema({
    required this.name,
    required this.createSql,
    this.introducedInVersion = 1,
  });
}

class DatabaseHelper {
  static DatabaseHelper? _databaseHelper;
  static Database? _database;

  final List<TableSchema> schemas;

  DatabaseHelper._instance(this.schemas) {
    _databaseHelper = this;
  }

  factory DatabaseHelper({List<TableSchema> schemas = const []}) {
    return _databaseHelper ?? DatabaseHelper._instance(schemas);
  }

  int get _databaseVersion {
    var version = 1;
    for (final schema in schemas) {
      if (schema.introducedInVersion > version) {
        version = schema.introducedInVersion;
      }
    }
    return version;
  }

  Future<Database?> get database async {
    if (_database == null) {
      _database = await _initDb();
    }
    return _database;
  }

  Future<Database> _initDb() async {
    final path = await getDatabasesPath();
    final databasePath = '$path/ditonton.db';

    return openDatabase(
      databasePath,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    for (final schema in schemas) {
      if (schema.introducedInVersion <= version) {
        await db.execute(schema.createSql);
      }
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    for (final schema in schemas) {
      if (schema.introducedInVersion > oldVersion &&
          schema.introducedInVersion <= newVersion) {
        await db.execute(schema.createSql);
      }
    }
  }

  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    return await db!.insert(table, values);
  }

  Future<int> remove(String table, int id) async {
    final db = await database;
    return await db!.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, dynamic>?> queryById(String table, int id) async {
    final db = await database;
    final results = await db!.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await database;
    return await db!.query(table);
  }
}
