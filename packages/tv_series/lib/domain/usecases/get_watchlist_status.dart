import 'package:ditonton_tv_series/domain/repositories/tv_series_repository.dart';

class GetWatchListStatus {
  final TvSeriesRepository repository;

  GetWatchListStatus(this.repository);

  Future<bool> execute(int id) async {
    return repository.isAddedToWatchlist(id);
  }
}
