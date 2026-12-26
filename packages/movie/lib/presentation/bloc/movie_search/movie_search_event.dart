import 'package:equatable/equatable.dart';

abstract class MovieSearchEvent extends Equatable {
  const MovieSearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchMoviesRequested extends MovieSearchEvent {
  final String query;

  const SearchMoviesRequested(this.query);

  @override
  List<Object?> get props => [query];
}
