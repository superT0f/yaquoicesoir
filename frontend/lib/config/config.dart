import 'channels.dart';

class AppConfig {
  static const String baseUrl = 'https://yaquoicesoir.prigent.site';
  static const String apiBaseUrl = '$baseUrl/api';
  static const String assetsBaseUrl = '$baseUrl/assets/images'; 
  static Map<String, String> get channelLogos => Channels.channelLogos;
  
  // Placeholder images
  static const Map<String, String> placeholderImages = {
    'film': '$assetsBaseUrl/placeholders/film.svg',
    'series': '$assetsBaseUrl/placeholders/series.svg',
    'sport': '$assetsBaseUrl/placeholders/sport.svg',
    'documentary': '$assetsBaseUrl/placeholders/doc.svg',
    'news': '$assetsBaseUrl/placeholders/news.svg',
    'default': '$assetsBaseUrl/placeholders/default.jpg',
  };
}