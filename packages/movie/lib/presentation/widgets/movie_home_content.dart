import 'package:ditonton_core/common/constants.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_movie/domain/entities/movie.dart';
import 'package:ditonton_movie/presentation/cubit/movie_list_cubit.dart';
import 'package:ditonton_movie/presentation/cubit/movie_list_state.dart';
import 'package:ditonton_movie/presentation/pages/movie_detail_page.dart';
import 'package:ditonton_movie/presentation/pages/popular_movies_page.dart';
import 'package:ditonton_movie/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton_core/presentation/widgets/home_section_heading.dart';
import 'package:ditonton_core/presentation/widgets/poster_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MovieHomeContent extends StatelessWidget {
  const MovieHomeContent();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Now Playing', style: kHeading6),
          BlocBuilder<MovieListCubit, MovieListState>(
            builder: (context, data) {
              return _buildPosterList(
                context,
                data.nowPlayingState,
                data.nowPlayingMovies,
              );
            },
          ),
          HomeSectionHeading(
            title: 'Popular',
            onTap: () =>
                Navigator.pushNamed(context, PopularMoviesPage.ROUTE_NAME),
          ),
          BlocBuilder<MovieListCubit, MovieListState>(
            builder: (context, data) {
              return _buildPosterList(
                context,
                data.popularMoviesState,
                data.popularMovies,
              );
            },
          ),
          HomeSectionHeading(
            title: 'Top Rated',
            onTap: () =>
                Navigator.pushNamed(context, TopRatedMoviesPage.ROUTE_NAME),
          ),
          BlocBuilder<MovieListCubit, MovieListState>(
            builder: (context, data) {
              return _buildPosterList(
                context,
                data.topRatedMoviesState,
                data.topRatedMovies,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPosterList(
    BuildContext context,
    RequestState state,
    List<Movie> movies,
  ) {
    if (state == RequestState.Loading) {
      return Center(child: CircularProgressIndicator());
    } else if (state == RequestState.Loaded) {
      return PosterList(
        posterPaths: movies.map((movie) => movie.posterPath).toList(),
        onTap: (index) {
          Navigator.pushNamed(
            context,
            MovieDetailPage.ROUTE_NAME,
            arguments: movies[index].id,
          );
        },
      );
    } else {
      return Text('Failed');
    }
  }
}
