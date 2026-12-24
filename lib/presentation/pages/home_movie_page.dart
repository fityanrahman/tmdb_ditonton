import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/provider/movie_list_notifier.dart';
import 'package:ditonton/presentation/widgets/movie_home_content.dart';
import 'package:ditonton/tv_series/presentation/provider/tv_series_list_notifier.dart';
import 'package:ditonton/tv_series/presentation/widgets/tv_home_content.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

enum ShowType { movies, tvSeries }

class HomeMoviePage extends StatefulWidget {
  @override
  _HomeMoviePageState createState() => _HomeMoviePageState();
}

class _HomeMoviePageState extends State<HomeMoviePage> {
  ShowType _showType = ShowType.movies;
  bool _isTvSeriesLoaded = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => Provider.of<MovieListNotifier>(context, listen: false)
        ..fetchNowPlayingMovies()
        ..fetchPopularMovies()
        ..fetchTopRatedMovies(),
    );
  }

    void _showMovies() {
    if (_showType != ShowType.movies) {
      setState(() => _showType = ShowType.movies);
    }
  }

  void _showTvSeries() {
    if (_showType == ShowType.tvSeries) {
      return;
    }
    setState(() => _showType = ShowType.tvSeries);
    if (!_isTvSeriesLoaded) {
      _isTvSeriesLoaded = true;
      Future.microtask(
        () => Provider.of<TvSeriesNotifier>(context, listen: false)
          ..fetchNowPlayingTvSeries()
          ..fetchPopularTvSeries()
          ..fetchTopRatedTvSeries(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              currentAccountPicture: CircleAvatar(
                backgroundImage: AssetImage('assets/circle-g.png'),
                backgroundColor: Colors.grey.shade900,
              ),
              accountName: Text('Ditonton'),
              accountEmail: Text('ditonton@dicoding.com'),
              decoration: BoxDecoration(color: Colors.grey.shade900),
            ),
            ListTile(
              leading: Icon(Icons.movie),
              title: Text('Movies'),
              selected: _showType == ShowType.movies,
              onTap: () {
                _showMovies();
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.tv),
              title: Text('TV Series'),
              selected: _showType == ShowType.tvSeries,
              onTap: () {
                _showTvSeries();
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.save_alt),
              title: Text('Watchlist'),
              onTap: () {
                Navigator.pushNamed(context, WatchlistMoviesPage.ROUTE_NAME);
              },
            ),
            ListTile(
              onTap: () {
                Navigator.pushNamed(context, AboutPage.ROUTE_NAME);
              },
              leading: Icon(Icons.info_outline),
              title: Text('About'),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: Text('Ditonton'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, SearchPage.ROUTE_NAME);
            },
            icon: Icon(Icons.search),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _showType == ShowType.movies
            ? const MovieHomeContent()
            : const TvHomeContent(),
      ),
    );
  }
}
