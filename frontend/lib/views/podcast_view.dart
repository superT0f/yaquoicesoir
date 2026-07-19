import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yaquoicesoir/models/podcast.dart';
import 'package:yaquoicesoir/services/api_service.dart';
import 'package:yaquoicesoir/config/config.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

class PodcastView extends StatefulWidget {
  final int? initialPodcastId;

  const PodcastView({
    super.key,
    this.initialPodcastId,
  });

  @override
  State<PodcastView> createState() => _PodcastViewState();
}

class _PodcastViewState extends State<PodcastView> {
  final ApiService _apiService = ApiService();
  late Future<List<Podcast>> _podcastsFuture;
  final Map<int, GlobalKey> _itemKeys = {};
  bool _hasScrolledToInitial = false;

  @override
  void initState() {
    super.initState();
    _podcastsFuture = _apiService.getPodcasts();
  }

  Future<void> _refresh() async {
    setState(() {
      _podcastsFuture = _apiService.getPodcasts();
    });
  }

  Future<void> _launchUrl(String? url) async {
    if (url == null) return;
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible d\'ouvrir le lien : $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return FutureBuilder<List<Podcast>>(
      future: _podcastsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: cs.error),
                const SizedBox(height: 16),
                Text(
                  'Erreur de chargement',
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
                TextButton(
                  onPressed: _refresh,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mic_none, size: 64, color: cs.onSurfaceVariant),
                const SizedBox(height: 16),
                Text(
                  'Aucun podcast trouvé pour ce soir',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 16),
                ),
              ],
            ),
          );
        }

        final podcasts = snapshot.data!;

        // Trigger scroll after build if needed
        if (widget.initialPodcastId != null && !_hasScrolledToInitial) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _scrollToInitialPodcast();
            }
          });
        }

        return RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: podcasts.map((podcast) {
                // Assign a key to the target podcast
                if (podcast.id == widget.initialPodcastId) {
                  _itemKeys[podcast.id] = GlobalKey();
                }
                return _buildPodcastCard(podcast);
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  void _scrollToInitialPodcast() {
    if (widget.initialPodcastId == null) return;

    final key = _itemKeys[widget.initialPodcastId];
    if (key != null && key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        alignment: 0.5, // Center the item
      );

      setState(() {
        _hasScrolledToInitial = true;
      });
    }
  }

  Widget _buildPodcastCard(Podcast podcast) {
    final cs = Theme.of(context).colorScheme;
    final isTarget = widget.initialPodcastId != null &&
        podcast.id == widget.initialPodcastId;

    return Container(
      key: isTarget ? _itemKeys[podcast.id] : null,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: isTarget ? Border.all(color: Colors.amber, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: isTarget
                ? Colors.amber.withOpacity(0.3)
                : Colors.black.withOpacity(0.2),
            blurRadius: isTarget ? 15 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: podcast.imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: podcast.imageUrl!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: cs.surfaceContainerHighest,
                              child: Icon(Icons.music_note,
                                  color: cs.onSurfaceVariant),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: cs.surfaceContainerHighest,
                              child: Icon(Icons.broken_image,
                                  color: cs.onSurfaceVariant),
                            ),
                          )
                        : Container(
                            width: 100,
                            height: 100,
                            color: cs.primaryContainer,
                            child: Icon(Icons.mic,
                                color: cs.onPrimaryContainer, size: 40),
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          podcast.title,
                          style: TextStyle(
                            color: cs.onSurface,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        if (podcast.podcastTitle != null)
                          Text(
                            podcast.podcastTitle!,
                            style: TextStyle(
                              color: cs.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        const SizedBox(height: 8),
                        if (podcast.publishedAt != null)
                          Row(
                            children: [
                              Icon(Icons.calendar_today,
                                  size: 12, color: cs.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text(
                                _formatDate(podcast.publishedAt!),
                                style: TextStyle(
                                  color: cs.onSurfaceVariant,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),

              // Summary section
              if (podcast.summary != null && podcast.summary!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: HtmlWidget(
                    podcast.summary!,
                    textStyle: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontSize: 13,
                      height: 1.4,
                    ),
                    onTapUrl: (url) async {
                      await _launchUrl(url);
                      return true;
                    },
                  ),
                ),
              ],

              // Action buttons
              const SizedBox(height: 12),
              Row(
                children: [
                  // Listen button
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          _launchUrl(podcast.audioUrl ?? podcast.url),
                      icon: const Icon(Icons.play_circle_fill, size: 20),
                      label: const Text('Écouter'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),

                  // Website button (if URL is different from audio URL)
                  if (podcast.url != null &&
                      podcast.url != podcast.audioUrl) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _launchUrl(podcast.url),
                        icon: const Icon(Icons.language, size: 18),
                        label: const Text('Site web'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _shareToWhatsApp(
                      'Écoute ce podcast : ${podcast.title}',
                      '${AppConfig.baseUrl}/?podcast#${podcast.id}',
                    ),
                    icon: const Icon(Icons.share, size: 20),
                    tooltip: 'Partager sur WhatsApp',
                    style: IconButton.styleFrom(
                      foregroundColor:
                          const Color(0xFF25D366), // WhatsApp Green
                      backgroundColor: const Color(0xFF25D366).withOpacity(0.1),
                      padding: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareToWhatsApp(String text, String? url) async {
    if (url == null) return;
    final message = '$text $url';
    final whatsappUrl = 'https://wa.me/?text=${Uri.encodeComponent(message)}';
    await _launchUrl(whatsappUrl);
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return "Aujourd'hui";
    if (diff.inDays == 1) return "Hier";
    return "${date.day}/${date.month}/${date.year}";
  }
}
