import 'package:ditonton_core/common/constants.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_bloc.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_event.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_state.dart';
import 'package:ditonton_movie/presentation/widgets/movie_card_list.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_bloc.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_event.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_state.dart';
import 'package:ditonton_tv_series/presentation/widgets/tv_series_card_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum SearchType { movie, tvSeries }

class SearchPage extends StatefulWidget {
  static const ROUTE_NAME = '/search';

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  SearchType _searchType = SearchType.movie;

  void _onSearch(String query) {
    if (_searchType == SearchType.movie) {
      context.read<MovieSearchBloc>().add(SearchMoviesRequested(query));
    } else {
      context.read<TvSeriesSearchBloc>().add(SearchTvSeriesRequested(query));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Search'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ChoiceChip(
                  label: Text('Movies'),
                  selected: _searchType == SearchType.movie,
                  onSelected: (_) {
                    setState(() {
                      _searchType = SearchType.movie;
                    });
                  },
                ),
                SizedBox(width: 8),
                ChoiceChip(
                  label: Text('TV Series'),
                  selected: _searchType == SearchType.tvSeries,
                  onSelected: (_) {
                    setState(() {
                      _searchType = SearchType.tvSeries;
                    });
                  },
                ),
              ],
            ),
            SizedBox(height: 16),
            TextField(
              onSubmitted: _onSearch,
              decoration: InputDecoration(
                hintText: 'Search title',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
            ),
            SizedBox(height: 16),
            Text(
              'Search Result',
              style: kHeading6,
            ),
            if (_searchType == SearchType.movie)
              BlocBuilder<MovieSearchBloc, MovieSearchState>(
                builder: (context, data) {
                  if (data.state == RequestState.Loading) {
                    return Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (data.state == RequestState.Loaded) {
                    final result = data.searchResult;
                    return Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemBuilder: (context, index) {
                          final movie = data.searchResult[index];
                          return MovieCard(movie);
                        },
                        itemCount: result.length,
                      ),
                    );
                  } else {
                    return Expanded(
                      child: Container(),
                    );
                  }
                },
              )
            else
              BlocBuilder<TvSeriesSearchBloc, TvSeriesSearchState>(
                builder: (context, data) {
                  if (data.state == RequestState.Loading) {
                    return Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (data.state == RequestState.Loaded) {
                    final result = data.searchResult;
                    return Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemBuilder: (context, index) {
                          final tvSeries = data.searchResult[index];
                          return TvSeriesCard(tvSeries);
                        },
                        itemCount: result.length,
                      ),
                    );
                  } else {
                    return Expanded(
                      child: Container(),
                    );
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
