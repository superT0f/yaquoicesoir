import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ImageService {
  static CachedNetworkImageProvider getImage(String url) {
    return CachedNetworkImageProvider(
      url,
      headers: const {
        'User-Agent': 'YaQuoiCeSoir/1.0',
      },
    );
  }
}