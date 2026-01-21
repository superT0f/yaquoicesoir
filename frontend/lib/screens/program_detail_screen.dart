import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:yaquoicesoir/config/channels.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/config.dart';

class ProgramDetailScreen extends StatelessWidget {
  final Programme programme;

  const ProgramDetailScreen({super.key, required this.programme});

  String _getChannelLogoUrl(String channelId) {
    final channelConfig = Channels.getById(channelId);
    if (channelConfig != null) {
      return '${AppConfig.assetsBaseUrl}/${channelConfig.logoFileName}';
    }
    return '${AppConfig.assetsBaseUrl}/placeholder.png';
  }

  Future<void> _launchLiveUrl(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      throw 'Impossible d\'ouvrir le direct: $url';
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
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

  Color _getPrimeTimeColor(int slot) {
    switch (slot) {
      case 1:
        return Colors.red.shade100;
      case 2:
        return Colors.orange.shade100;
      case 3:
        return Colors.blue.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  Widget _buildProgramImage(BuildContext context) {
    final imageUrl = '${AppConfig.baseUrl}/images/progs/${programme.id}.png';
    return GestureDetector(
      onTap: () {
        // Show full-screen image when tapped
        _showFullScreenImage(context);
      },
      child: Hero(
        tag: 'program-image-${programme.channelId}-${programme.startTime}',
        child: Container(
          height: 250,
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: Colors.grey.shade300,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _getCategoryIcon(programme.categoryType),
                      size: 64,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      programme.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey.shade200,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _getCategoryIcon(programme.categoryType),
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      programme.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context) {
    final imageUrl = '${AppConfig.baseUrl}/images/progs/${programme.id}.png';
    Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (BuildContext context, _, __) {
          return FullScreenImage(
            imageUrl: imageUrl,
            title: programme.title,
            categoryType: programme.categoryType,
            tag: 'program-image-${programme.channelId}-${programme.startTime}',
          );
        },
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final channelConfig = Channels.getById(programme.channelId);
    final hasLiveUrl = channelConfig?.liveUrl?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          programme.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Program Image
            _buildProgramImage(context),

            // Channel Info
            Row(
              children: [
                // Channel Logo
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: CachedNetworkImage(
                      imageUrl: _getChannelLogoUrl(programme.channelId),
                      fit: BoxFit.contain,
                      placeholder: (context, url) => Container(
                        color: Colors.grey.shade100,
                        child: const Icon(Icons.tv, color: Colors.grey),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey.shade100,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.tv, size: 20, color: Colors.grey),
                            Text(
                              programme.channelName.substring(0, 2),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ],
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
                        '${_formatTime(programme.startTime)} - ${_formatTime(programme.stopTime)}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                if (hasLiveUrl) ...[
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => _launchLiveUrl(channelConfig!.liveUrl!),
                    icon: const Icon(Icons.live_tv, size: 16),
                    label: const Text('Direct'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              programme.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // Description
            Text(
              programme.description.isEmpty
                  ? 'Aucune description disponible'
                  : programme.description,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),

            const SizedBox(height: 20),

            // Metadata Chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text(programme.category),
                  backgroundColor:
                      _getCategoryColor(context, programme.category),
                ),
                Chip(
                  label: Text('${programme.durationMinutes} min'),
                ),
                Chip(
                  label: Text('Prime ${programme.primeTimeSlot}'),
                  backgroundColor: _getPrimeTimeColor(programme.primeTimeSlot),
                ),
                Chip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, size: 16),
                      const SizedBox(width: 4),
                      Text(programme.importanceScore.toStringAsFixed(1)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Full Screen Image Widget
class FullScreenImage extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String categoryType;
  final String tag;

  const FullScreenImage({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.categoryType,
    required this.tag,
  });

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full screen image
          Center(
            child: Hero(
              tag: tag,
              child: InteractiveViewer(
                panEnabled: true,
                minScale: 0.5,
                maxScale: 3.0,
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => Container(
                    color: Colors.grey.shade900,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getCategoryIcon(categoryType),
                          size: 100,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey.shade900,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getCategoryIcon(categoryType),
                          size: 100,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Image non disponible',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Close button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Title at bottom
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
