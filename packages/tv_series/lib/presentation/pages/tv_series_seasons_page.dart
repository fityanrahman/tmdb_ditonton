import 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart';
import 'package:ditonton_tv_series/presentation/widgets/tv_series_season_item.dart';
import 'package:flutter/material.dart';

class TvSeriesSeasonsPage extends StatelessWidget {
  static const ROUTE_NAME = '/tv-series-seasons';

  final List<Season> seasons;

  const TvSeriesSeasonsPage({Key? key, required this.seasons})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('All Seasons'),
      ),
      body: seasons.isEmpty
          ? Center(child: Text('No seasons available'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: seasons.length,
              itemBuilder: (context, index) {
                return TvSeriesSeasonItem(season: seasons[index]);
              },
              separatorBuilder: (context, index) => SizedBox(height: 12),
            ),
    );
  }
}
