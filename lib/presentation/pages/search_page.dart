import 'package:ditonton_core/common/constants.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/presentation/provider/movie_search_notifier.dart';
import 'package:ditonton_movie/presentation/widgets/movie_card_list.dart';
import 'package:ditonton_tv_series/presentation/provider/tv_series_search_notifier.dart';
import 'package:ditonton_tv_series/presentation/widgets/tv_series_card_list.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
      Provider.of<MovieSearchNotifier>(context, listen: false)
          .fetchMovieSearch(query);
    } else {
      Provider.of<TvSeriesSearchNotifier>(context, listen: false)
          .fetchTvSeriesSearch(query);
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
              Consumer<MovieSearchNotifier>(
                builder: (context, data, child) {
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
              Consumer<TvSeriesSearchNotifier>(
                builder: (context, data, child) {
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
