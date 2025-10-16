import 'package:cached_network_image/cached_network_image.dart';

class ImageService {
  static CachedNetworkImageProvider getImage(String url) {
    return CachedNetworkImageProvider(url);
  }
}
