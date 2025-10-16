import 'package:flutter/material.dart';
import 'package:yaquoicesoir/config/config.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProgramCard extends StatelessWidget {
  final Programme programme;
  final VoidCallback? onTap;

  const ProgramCard({super.key, required this.programme, this.onTap});
  String _getChannelLogoUrl(String channelId) {
    return AppConfig.channelLogos[channelId] ??
        '${AppConfig.assetsBaseUrl}/placeholder.png';
  }

  Color _getCategoryColor(BuildContext context, String category) {
    final colors = Theme.of(context).colorScheme;
    if (category.toLowerCase().contains('film')) return colors.errorContainer;
    if (category.toLowerCase().contains('série')) {
      return colors.primaryContainer;
    }
    if (category.toLowerCase().contains('sport')) {
      return colors.tertiaryContainer;
    }
    if (category.toLowerCase().contains('documentaire')) {
      return colors.secondaryContainer;
    }
    return colors.surfaceContainerHighest;
  }

  Color _getCategoryTextColor(BuildContext context, String category) {
    final colors = Theme.of(context).colorScheme;
    if (category.toLowerCase().contains('film')) return colors.onErrorContainer;
    if (category.toLowerCase().contains('série')) {
      return colors.onPrimaryContainer;
    }
    if (category.toLowerCase().contains('sport')) {
      return colors.onTertiaryContainer;
    }
    if (category.toLowerCase().contains('documentaire')) {
      return colors.onSecondaryContainer;
    }
    return colors.onSurfaceVariant;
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

  IconData _getCategoryIcon(String categoryType) {
    switch (categoryType) {
      case 'film':
        return Icons.movie;
      case 'series':
        return Icons.tv;
      case 'sport':
        return Icons.sports;
      case 'documentary':
        return Icons.document_scanner;
      case 'news':
        return Icons.article;
      default:
        return Icons.live_tv;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with channel info and time
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Channel logo
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Hero(
                        tag:
                            'program-image-${programme.channelId}-${programme.startTime}',
                        child: CachedNetworkImage(
                          imageUrl: programme.programIconUrl,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.grey.shade300,
                            child: const Center(
                                child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey.shade200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _getCategoryIcon(programme.categoryType),
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  programme.category,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          programme.channelName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${_formatTime(programme.startTime)} - ${_formatTime(programme.stopTime)} • ${programme.durationMinutes}min',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Prime time badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getPrimeTimeColor(programme.primeTimeSlot),
                      borderRadius: BorderRadius.circular(12),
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
                ],
              ),
            ),

            // Programme image
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(12)),
                child: Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: programme.programIconUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey.shade300,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey.shade200,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getCategoryIcon(programme.categoryType),
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              programme.category,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Gradient overlay for better text readability
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    // Title on image
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Text(
                        programme.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              blurRadius: 4,
                              color: Colors.black87,
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Footer with category and rating
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(context, programme.category),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      programme.category,
                      style: TextStyle(
                        color:
                            _getCategoryTextColor(context, programme.category),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        programme.importanceScore.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
