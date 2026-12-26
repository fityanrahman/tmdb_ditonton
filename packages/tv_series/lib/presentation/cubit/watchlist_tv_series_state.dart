import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_list/tv_series.dart';
import 'package:equatable/equatable.dart';

class WatchlistTvSeriesState extends Equatable {
  final List<TvSeries> watchlistTvSeries;
  final RequestState watchlistState;
  final String message;

  const WatchlistTvSeriesState({
    this.watchlistTvSeries = const [],
    this.watchlistState = RequestState.Empty,
    this.message = '',
  });

  WatchlistTvSeriesState copyWith({
    List<TvSeries>? watchlistTvSeries,
    RequestState? watchlistState,
    String? message,
  }) {
    return WatchlistTvSeriesState(
      watchlistTvSeries: watchlistTvSeries ?? this.watchlistTvSeries,
      watchlistState: watchlistState ?? this.watchlistState,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [watchlistTvSeries, watchlistState, message];
}
