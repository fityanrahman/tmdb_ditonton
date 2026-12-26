import 'package:ditonton_core/domain/entities/genre.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart';
import 'package:equatable/equatable.dart';

export 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart';

class TvSeriesDetail extends Equatable {
  TvSeriesDetail({
    required this.adult,
    required this.backdropPath,
    required this.genres,
    required this.id,
    required this.originalTitle,
    required this.overview,
    required this.posterPath,
    required this.title,
    required this.voteAverage,
    required this.voteCount,
    this.seasons = const [],
  });

  final bool adult;
  final String? backdropPath;
  final List<Genre> genres;
  final int id;
  final String originalTitle;
  final String overview;
  final String posterPath;
  final String title;
  final double voteAverage;
  final int voteCount;
  final List<Season> seasons;

  @override
  List<Object?> get props => [
    adult,
    backdropPath,
    genres,
    id,
    originalTitle,
    overview,
    posterPath,
    title,
    voteAverage,
    voteCount,
    seasons,
  ];
}
