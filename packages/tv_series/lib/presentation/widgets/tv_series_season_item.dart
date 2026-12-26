import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton_core/common/constants.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_detail/season.dart';
import 'package:flutter/material.dart';

class TvSeriesSeasonItem extends StatelessWidget {
  final Season season;

  const TvSeriesSeasonItem({Key? key, required this.season}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final posterPath = season.posterPath;
    final year = season.airDate == null ? '-' : '${season.airDate!.year}';
    final episodeCount =
        season.episodeCount == null ? '-' : '${season.episodeCount} Episodes';
    final overview =
        season.overview == null || season.overview!.isEmpty
            ? '-'
            : season.overview!;

    return Container(
      decoration: BoxDecoration(
        color: kOxfordBlue,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            height: 150,
            child: posterPath == null || posterPath.isEmpty
                ? Container(
                    color: kPrussianBlue,
                    alignment: Alignment.center,
                    child: Icon(Icons.image_not_supported),
                  )
                : CachedNetworkImage(
                    imageUrl: '$BASE_IMAGE_URL$posterPath',
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => Icon(Icons.error),
                  ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    season.name ?? '-',
                    style: kHeading6,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today, size: 14),
                          SizedBox(width: 4),
                          Text(year, style: kSubtitle),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.video_library_outlined, size: 14),
                          SizedBox(width: 4),
                          Text(episodeCount, style: kSubtitle),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    overview,
                    style: kBodyText,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
