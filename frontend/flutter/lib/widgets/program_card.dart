import 'package:flutter/material.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProgramCard extends StatelessWidget {
  final Programme programme;

  const ProgramCard({Key? key, required this.programme}) : super(key: key);

  String _getChannelLogoUrl(String channelId) {
    final channelLogos = {
      'TF1.fr': 'https://yaquoicesoir.prigent.site/assets/channels/tf1.png',
      'France2.fr':
          'https://yaquoicesoir.prigent.site/assets/channels/france2.png',
      'France3.fr':
          'https://yaquoicesoir.prigent.site/assets/channels/france3.png',
      'CanalPlus.fr':
          'https://yaquoicesoir.prigent.site/assets/channels/canalplus.png',
      'Arte.fr': 'https://yaquoicesoir.prigent.site/assets/channels/arte.png',
      'M6.fr': 'https://yaquoicesoir.prigent.site/assets/channels/m6.png',
      'TMC.fr': 'https://yaquoicesoir.prigent.site/assets/channels/tmc.png',
    };
    return channelLogos[channelId] ??
        'https://yaquoicesoir.prigent.site/assets/channels/placeholder.png';
  }

  String _getCategoryPlaceholder(String categoryType) {
    switch (categoryType) {
      case 'film':
        return 'assets/placeholders/film.svg';
      case 'series':
        return 'assets/placeholders/series.svg';
      case 'sport':
        return 'assets/placeholders/sport.svg';
      case 'documentary':
        return 'assets/placeholders/doc.svg';
      case 'news':
        return 'assets/placeholders/news.svg';
      default:
        return 'assets/placeholders/news.svg';
      // return 'assets/placeholders/default.jpg';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image with Badges
          Stack(
            children: [
              // Programme image with better error handling
              CachedNetworkImage(
                imageUrl: programme.programIconUrl,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 200,
                  color: Colors.grey[300],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 200,
                  color: Colors.grey[300],
                  child: Stack(
                    children: [
                      // Category-based placeholder image
                      Image.asset(
                        _getCategoryPlaceholder(programme.categoryType),
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                      // Fallback content overlay
                      Container(
                        color: Colors.black54,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.tv,
                                  size: 48, color: Colors.white70),
                              const SizedBox(height: 8),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  programme.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                programme.category,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Time Badge
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _formatTime(programme.startTime),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),

              // Channel Logo
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: CachedNetworkImage(
                    imageUrl: _getChannelLogoUrl(programme.channelId),
                    width: 32,
                    height: 32,
                    placeholder: (context, url) => Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.tv, size: 16),
                    ),
                  ),
                ),
              ),

              // Prime Time Slot Indicator
              if (programme.primeTimeSlot > 0)
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getPrimeTimeColor(programme.primeTimeSlot),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Prime ${programme.primeTimeSlot}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // Rest of the content remains the same...
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Channel name and duration
                Row(
                  children: [
                    Text(
                      programme.channelName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${programme.durationMinutes}min',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Title
                Text(
                  programme.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // Description
                Text(
                  programme.description.isEmpty
                      ? 'Aucune description disponible'
                      : programme.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[600]),
                ),

                const SizedBox(height: 8),

                // Category and rating
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(
                      label: Text(programme.category),
                      backgroundColor: _getCategoryColor(programme.category),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(programme.importanceScore.toStringAsFixed(1)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Color _getCategoryColor(String category) {
    if (category.toLowerCase().contains('film')) return Colors.red[100]!;
    if (category.toLowerCase().contains('série')) return Colors.blue[100]!;
    if (category.toLowerCase().contains('sport')) return Colors.green[100]!;
    if (category.toLowerCase().contains('documentaire'))
      return Colors.orange[100]!;
    if (category.toLowerCase().contains('journal')) return Colors.grey[300]!;
    return Colors.blue[100]!;
  }

  Color _getPrimeTimeColor(int slot) {
    switch (slot) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
