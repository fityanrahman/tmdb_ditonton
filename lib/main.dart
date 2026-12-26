import 'package:ditonton_analytics/analytics.dart';
import 'package:ditonton_core/common/constants.dart';
import 'package:ditonton_core/common/utils.dart';
import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton_movie/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/home_page.dart';
import 'package:ditonton_movie/presentation/pages/popular_movies_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton_movie/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_page.dart';
import 'package:ditonton_movie/presentation/provider/movie_detail_notifier.dart';
import 'package:ditonton_movie/presentation/provider/movie_list_notifier.dart';
import 'package:ditonton_movie/presentation/provider/movie_search_notifier.dart';
import 'package:ditonton_movie/presentation/provider/popular_movies_notifier.dart';
import 'package:ditonton_movie/presentation/provider/top_rated_movies_notifier.dart';
import 'package:ditonton_movie/presentation/provider/watchlist_movie_notifier.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart';
import 'package:ditonton_tv_series/presentation/pages/popular_tv_series_page.dart';
import 'package:ditonton_tv_series/presentation/pages/top_rated_tv_series_page.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_detail_page.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_seasons_page.dart';
import 'package:ditonton_tv_series/presentation/provider/popular_tv_series_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/top_rated_tv_series_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/tv_series_detail_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/tv_series_list_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/tv_series_search_notifier.dart';
import 'package:ditonton_tv_series/presentation/provider/watchlist_tv_series_notifier.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ditonton/injection.dart' as di;

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  di.init();
  await setupCrashlytics(di.locator<CrashlyticsService>());
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.locator<MovieListNotifier>()),
        ChangeNotifierProvider(
          create: (_) => di.locator<MovieDetailNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<MovieSearchNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<TopRatedMoviesNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<PopularMoviesNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<WatchlistMovieNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<TvSeriesNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<PopularTvSeriesNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<TopRatedTvSeriesNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<TvSeriesDetailNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<TvSeriesSearchNotifier>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.locator<WatchlistTvSeriesNotifier>(),
        ),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData.dark().copyWith(
          colorScheme: kColorScheme,
          primaryColor: kRichBlack,
          scaffoldBackgroundColor: kRichBlack,
          textTheme: kTextTheme,
          drawerTheme: kDrawerTheme,
        ),
        home: HomePage(),
        navigatorObservers: [
          routeObserver,
          di.locator<AnalyticsRouteObserver>(),
        ],
        onGenerateRoute: (RouteSettings settings) {
          switch (settings.name) {
            case '/home':
              return MaterialPageRoute(
                builder: (_) => HomePage(),
                settings: settings,
              );
            case PopularMoviesPage.ROUTE_NAME:
              return CupertinoPageRoute(
                builder: (_) => PopularMoviesPage(),
                settings: settings,
              );
            case TopRatedMoviesPage.ROUTE_NAME:
              return CupertinoPageRoute(
                builder: (_) => TopRatedMoviesPage(),
                settings: settings,
              );
            case MovieDetailPage.ROUTE_NAME:
              final id = settings.arguments as int;
              return MaterialPageRoute(
                builder: (_) => MovieDetailPage(id: id),
                settings: settings,
              );
            case PopularTvSeriesPage.ROUTE_NAME:
              return CupertinoPageRoute(
                builder: (_) => PopularTvSeriesPage(),
                settings: settings,
              );
            case TopRatedTvSeriesPage.ROUTE_NAME:
              return CupertinoPageRoute(
                builder: (_) => TopRatedTvSeriesPage(),
                settings: settings,
              );
            case TvSeriesDetailPage.ROUTE_NAME:
              final id = settings.arguments as int;
              return MaterialPageRoute(
                builder: (_) => TvSeriesDetailPage(id: id),
                settings: settings,
              );
            case TvSeriesSeasonsPage.ROUTE_NAME:
              final seasons = settings.arguments as List<Season>;
              return MaterialPageRoute(
                builder: (_) => TvSeriesSeasonsPage(seasons: seasons),
                settings: settings,
              );
            case SearchPage.ROUTE_NAME:
              return CupertinoPageRoute(
                builder: (_) => SearchPage(),
                settings: settings,
              );
            case WatchlistPage.ROUTE_NAME:
              return MaterialPageRoute(
                builder: (_) => WatchlistPage(),
                settings: settings,
              );
            case AboutPage.ROUTE_NAME:
              return MaterialPageRoute(
                builder: (_) => AboutPage(),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) {
                  return Scaffold(
                    body: Center(child: Text('Page not found :(')),
                  );
                },
                settings: settings,
              );
          }
        },
      ),
    );
  }
}
