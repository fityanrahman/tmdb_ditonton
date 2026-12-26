import 'package:equatable/equatable.dart';

abstract class TvSeriesSearchEvent extends Equatable {
  const TvSeriesSearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchTvSeriesRequested extends TvSeriesSearchEvent {
  final String query;

  const SearchTvSeriesRequested(this.query);

  @override
  List<Object?> get props => [query];
}
