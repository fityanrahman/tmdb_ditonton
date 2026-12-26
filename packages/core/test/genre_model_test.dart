import 'package:ditonton_core/data/models/genre_model.dart';
import 'package:ditonton_core/domain/entities/genre.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('GenreModel.fromJson and toJson should round-trip', () {
    final json = {'id': 28, 'name': 'Action'};

    final model = GenreModel.fromJson(json);

    expect(model.id, 28);
    expect(model.name, 'Action');
    expect(model.toJson(), json);
  });

  test('GenreModel.toEntity should return Genre with the same values', () {
    final model = GenreModel(id: 28, name: 'Action');

    final entity = model.toEntity();

    expect(entity, Genre(id: 28, name: 'Action'));
  });
}
