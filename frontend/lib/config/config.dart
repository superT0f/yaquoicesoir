class AppConfig {
  static const String baseUrl = 'https://yaquoicesoir.prigent.site';
  static const String apiBaseUrl = '$baseUrl/api';
  static const String assetsBaseUrl = '$baseUrl/assets/images';
  
  // Channel logo URLs
  static const Map<String, String> channelLogos = {
    'TF1.fr': '$assetsBaseUrl/tf1.png',
    'France2.fr': '$assetsBaseUrl/france2.png',
    'France3.fr': '$assetsBaseUrl/france3.png',
    'CanalPlus.fr': '$assetsBaseUrl/canalplus.png',
    'Arte.fr': '$assetsBaseUrl/arte.png',
    'M6.fr': '$assetsBaseUrl/m6.png',
    'TMC.fr': '$assetsBaseUrl/tmc.png',
  };
  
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