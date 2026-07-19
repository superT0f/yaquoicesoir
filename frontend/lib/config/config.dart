import 'package:flutter/foundation.dart';
import 'channels.dart';

class AppConfig {
  // Use localhost for development, production URL for release builds
  static String get baseUrl => kDebugMode
      ? 'http://localhost:8000'
      : 'https://yaquoicesoir.prigent.tech';

  static String get apiBaseUrl => '$baseUrl/api';
  static String get assetsBaseUrl => '$baseUrl/assets/images';
  static Map<String, String> get channelLogos => Channels.channelLogos;

  // Placeholder images
  static Map<String, String> get placeholderImages => {
        'film': '$assetsBaseUrl/placeholders/film.png',
        'series': '$assetsBaseUrl/placeholders/series.png',
        'sport': '$assetsBaseUrl/placeholders/sport.png',
        'documentary': '$assetsBaseUrl/placeholders/doc.png',
        'news': '$assetsBaseUrl/placeholders/news.png',
        'default': '$assetsBaseUrl/placeholders/default.jpg',
      };
}
