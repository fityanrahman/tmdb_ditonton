import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton_core/common/constants.dart';
import 'package:flutter/material.dart';

class PosterList extends StatelessWidget {
  final List<String?> posterPaths;
  final ValueChanged<int> onTap;

  PosterList({
    required this.posterPaths,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(8),
            child: InkWell(
              onTap: () => onTap(index),
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                child: CachedNetworkImage(
                  imageUrl: '$BASE_IMAGE_URL${posterPaths[index]}',
                  placeholder: (context, url) =>
                      Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => Icon(Icons.error),
                ),
              ),
            ),
          );
        },
        itemCount: posterPaths.length,
      ),
    );
  }
}
