import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_list/tv_series.dart';
import 'package:equatable/equatable.dart';

class TvSeriesListState extends Equatable {
  final RequestState nowPlayingState;
  final List<TvSeries> nowPlayingTvSeries;
  final RequestState popularTvSeriesState;
  final List<TvSeries> popularTvSeries;
  final RequestState topRatedTvSeriesState;
  final List<TvSeries> topRatedTvSeries;
  final String message;

  const TvSeriesListState({
    this.nowPlayingState = RequestState.Empty,
    this.nowPlayingTvSeries = const [],
    this.popularTvSeriesState = RequestState.Empty,
    this.popularTvSeries = const [],
    this.topRatedTvSeriesState = RequestState.Empty,
    this.topRatedTvSeries = const [],
    this.message = '',
  });

  TvSeriesListState copyWith({
    RequestState? nowPlayingState,
    List<TvSeries>? nowPlayingTvSeries,
    RequestState? popularTvSeriesState,
    List<TvSeries>? popularTvSeries,
    RequestState? topRatedTvSeriesState,
    List<TvSeries>? topRatedTvSeries,
    String? message,
  }) {
    return TvSeriesListState(
      nowPlayingState: nowPlayingState ?? this.nowPlayingState,
      nowPlayingTvSeries: nowPlayingTvSeries ?? this.nowPlayingTvSeries,
      popularTvSeriesState:
          popularTvSeriesState ?? this.popularTvSeriesState,
      popularTvSeries: popularTvSeries ?? this.popularTvSeries,
      topRatedTvSeriesState:
          topRatedTvSeriesState ?? this.topRatedTvSeriesState,
      topRatedTvSeries: topRatedTvSeries ?? this.topRatedTvSeries,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
        nowPlayingState,
        nowPlayingTvSeries,
        popularTvSeriesState,
        popularTvSeries,
        topRatedTvSeriesState,
        topRatedTvSeries,
        message,
      ];
}
