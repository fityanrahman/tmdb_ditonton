import 'package:ditonton_core/common/constants.dart';
import 'package:ditonton_core/common/state_enum.dart';
import 'package:ditonton_core/presentation/widgets/home_section_heading.dart';
import 'package:ditonton_core/presentation/widgets/poster_list.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_list/tv_series.dart';
import 'package:ditonton_tv_series/presentation/cubit/tv_series_list_cubit.dart';
import 'package:ditonton_tv_series/presentation/cubit/tv_series_list_state.dart';
import 'package:ditonton_tv_series/presentation/pages/popular_tv_series_page.dart';
import 'package:ditonton_tv_series/presentation/pages/top_rated_tv_series_page.dart';
import 'package:ditonton_tv_series/presentation/pages/tv_series_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TvHomeContent extends StatelessWidget {
  const TvHomeContent();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Airing Today', style: kHeading6),
          BlocBuilder<TvSeriesListCubit, TvSeriesListState>(
            builder: (context, data) {
              return _buildPosterList(
                context,
                data.nowPlayingState,
                data.nowPlayingTvSeries,
              );
            },
          ),
          HomeSectionHeading(
            title: 'Popular',
            onTap: () =>
                Navigator.pushNamed(context, PopularTvSeriesPage.ROUTE_NAME),
          ),
          BlocBuilder<TvSeriesListCubit, TvSeriesListState>(
            builder: (context, data) {
              return _buildPosterList(
                context,
                data.popularTvSeriesState,
                data.popularTvSeries,
              );
            },
          ),
          HomeSectionHeading(
            title: 'Top Rated',
            onTap: () =>
                Navigator.pushNamed(context, TopRatedTvSeriesPage.ROUTE_NAME),
          ),
          BlocBuilder<TvSeriesListCubit, TvSeriesListState>(
            builder: (context, data) {
              return _buildPosterList(
                context,
                data.topRatedTvSeriesState,
                data.topRatedTvSeries,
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
    List<TvSeries> tvSeries,
  ) {
    if (state == RequestState.Loading) {
      return Center(child: CircularProgressIndicator());
    } else if (state == RequestState.Loaded) {
      return PosterList(
        posterPaths: tvSeries.map((series) => series.posterPath).toList(),
        onTap: (index) {
          Navigator.pushNamed(
            context,
            TvSeriesDetailPage.ROUTE_NAME,
            arguments: tvSeries[index].id,
          );
        },
      );
    } else {
      return Text('Failed');
    }
  }
}
