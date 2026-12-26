import 'package:ditonton_core/data/datasources/db/database_helper.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

void registerCore(
  GetIt locator, {
  List<TableSchema> schemas = const [],
  http.Client? httpClient,
}) {
  locator.registerLazySingleton<DatabaseHelper>(
    () => DatabaseHelper(schemas: schemas),
  );
  locator.registerLazySingleton(() => httpClient ?? http.Client());
}
