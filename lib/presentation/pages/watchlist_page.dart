import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_core/common/utils.dart';
import 'package:ditonton_movie/presentation/cubit/watchlist_movie_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/watchlist_movie_state.dart';
import 'package:ditonton_movie/presentation/widgets/movie_card_list.dart';
import 'package:ditonton_tv_series/presentation/cubit/watchlist_tv_series_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/watchlist_tv_series_state.dart';
import 'package:ditonton_tv_series/presentation/widgets/tv_series_card_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum WatchlistType { movies, tvSeries }

class WatchlistPage extends StatefulWidget {
  static const ROUTE_NAME = '/watchlist-movie';

  @override
  _WatchlistPageState createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage>
    with RouteAware {
  WatchlistType _watchlistType = WatchlistType.movies;

  void _fetchSelectedWatchlist() {
    if (_watchlistType == WatchlistType.movies) {
      context.read<WatchlistMovieCubit>().fetchWatchlistMovies();
    } else {
      context.read<WatchlistTvSeriesCubit>().fetchWatchlistTvSeries();
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _fetchSelectedWatchlist());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  void didPopNext() {
    _fetchSelectedWatchlist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Watchlist'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ChoiceChip(
                  label: Text('Movies'),
                  selected: _watchlistType == WatchlistType.movies,
                  onSelected: (_) {
                    setState(() {
                      _watchlistType = WatchlistType.movies;
                    });
                    _fetchSelectedWatchlist();
                  },
                ),
                SizedBox(width: 8),
                ChoiceChip(
                  label: Text('TV Series'),
                  selected: _watchlistType == WatchlistType.tvSeries,
                  onSelected: (_) {
                    setState(() {
                      _watchlistType = WatchlistType.tvSeries;
                    });
                    _fetchSelectedWatchlist();
                  },
                ),
              ],
            ),
            SizedBox(height: 8),
            Expanded(
              child: _watchlistType == WatchlistType.movies
                  ? BlocBuilder<WatchlistMovieCubit, WatchlistMovieState>(
                      builder: (context, data) {
                        if (data.watchlistState == RequestState.Loading) {
                          return Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (data.watchlistState ==
                            RequestState.Loaded) {
                          return ListView.builder(
                            itemBuilder: (context, index) {
                              final movie = data.watchlistMovies[index];
                              return MovieCard(movie);
                            },
                            itemCount: data.watchlistMovies.length,
                          );
                        } else {
                          return Center(
                            key: Key('error_message'),
                            child: Text(data.message),
                          );
                        }
                      },
                    )
                  : BlocBuilder<WatchlistTvSeriesCubit,
                      WatchlistTvSeriesState>(
                      builder: (context, data) {
                        if (data.watchlistState == RequestState.Loading) {
                          return Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (data.watchlistState ==
                            RequestState.Loaded) {
                          return ListView.builder(
                            itemBuilder: (context, index) {
                              final tvSeries =
                                  data.watchlistTvSeries[index];
                              return TvSeriesCard(tvSeries);
                            },
                            itemCount: data.watchlistTvSeries.length,
                          );
                        } else {
                          return Center(
                            key: Key('error_message'),
                            child: Text(data.message),
                          );
                        }
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }
}
