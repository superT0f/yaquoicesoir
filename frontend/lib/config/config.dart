import 'package:flutter/foundation.dart';
import 'channels.dart';

class AppConfig {
  // Use localhost for development, production URL for release builds
  static String get baseUrl => kDebugMode 
    ? 'http://localhost:8000'
    : 'https://yaquoicesoir.prigent.site';
  
  static String get apiBaseUrl => '$baseUrl/api';
  static String get assetsBaseUrl => '$baseUrl/assets/images'; 
  static Map<String, String> get channelLogos => Channels.channelLogos;
  
  // Placeholder images
  static Map<String, String> get placeholderImages => {
    'film': '$assetsBaseUrl/placeholders/film.svg',
    'series': '$assetsBaseUrl/placeholders/series.svg',
    'sport': '$assetsBaseUrl/placeholders/sport.svg',
    'documentary': '$assetsBaseUrl/placeholders/doc.svg',
    'news': '$assetsBaseUrl/placeholders/news.svg',
    'default': '$assetsBaseUrl/placeholders/default.jpg',
  };
}