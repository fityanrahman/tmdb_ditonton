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
import 'package:ditonton_movie/presentation/bloc/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton_movie/presentation/bloc/movie_search/movie_search_bloc.dart';
import 'package:ditonton_movie/presentation/cubit/movie_list_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/popular_movies_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/top_rated_movies_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/watchlist_movie_cubit.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_detail/tv_series_detail_bloc.dart';
import 'package:ditonton_tv_series/presentation/bloc/tv_series_search/tv_series_search_bloc.dart';
import 'package:ditonton_tv_series/presentation/cubit/popular_tv_series_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/top_rated_tv_series_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/tv_series_list_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/watchlist_tv_series_cubit.dart';
import 'package:ditonton_tv_series/presentation/pages/popular_tv_series_page.dart';
import 'package:ditonton_tv_series/presentation/pages/top_rated_tv_series_page.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_detail_page.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_seasons_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.locator<MovieListCubit>()),
        BlocProvider(create: (_) => di.locator<MovieDetailBloc>()),
        BlocProvider(create: (_) => di.locator<MovieSearchBloc>()),
        BlocProvider(create: (_) => di.locator<TopRatedMoviesCubit>()),
        BlocProvider(create: (_) => di.locator<PopularMoviesCubit>()),
        BlocProvider(create: (_) => di.locator<WatchlistMovieCubit>()),
        BlocProvider(create: (_) => di.locator<TvSeriesListCubit>()),
        BlocProvider(create: (_) => di.locator<PopularTvSeriesCubit>()),
        BlocProvider(create: (_) => di.locator<TopRatedTvSeriesCubit>()),
        BlocProvider(create: (_) => di.locator<TvSeriesDetailBloc>()),
        BlocProvider(create: (_) => di.locator<TvSeriesSearchBloc>()),
        BlocProvider(create: (_) => di.locator<WatchlistTvSeriesCubit>()),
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
