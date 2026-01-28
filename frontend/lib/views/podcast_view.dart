import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yaquoicesoir/models/podcast.dart';
import 'package:yaquoicesoir/services/api_service.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

class PodcastView extends StatefulWidget {
  final int? initialPodcastId;

  const PodcastView({
    Key? key,
    this.initialPodcastId,
  }) : super(key: key);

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible d\'ouvrir le lien : $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Podcasts & Replay',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: false,
      ),
      body: FutureBuilder<List<Podcast>>(
        future: _podcastsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.pinkAccent));
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.orange),
                  const SizedBox(height: 16),
                  Text(
                    'Erreur de chargement',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                  TextButton(
                    onPressed: _refresh,
                    child: const Text('Réessayer', style: TextStyle(color: Colors.pinkAccent)),
                  ),
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic_none, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun podcast trouvé pour ce soir',
                    style: TextStyle(color: Colors.grey[400], fontSize: 16),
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
            color: Colors.pinkAccent,
            backgroundColor: const Color(0xFF2D2D44),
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
      ),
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
    final isTarget = widget.initialPodcastId != null && 
                     podcast.id == widget.initialPodcastId;
    
    return Container(
      key: isTarget ? _itemKeys[podcast.id] : null,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D44),
        borderRadius: BorderRadius.circular(16),
        border: isTarget 
            ? Border.all(color: Colors.amber, width: 2) 
            : null,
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
                              color: Colors.grey[800],
                              child: const Icon(Icons.music_note, color: Colors.white24),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[800],
                              child: const Icon(Icons.broken_image, color: Colors.white24),
                            ),
                          )
                        : Container(
                            width: 100,
                            height: 100,
                            color: Colors.pinkAccent.withOpacity(0.2),
                            child: const Icon(Icons.mic, color: Colors.pinkAccent, size: 40),
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          podcast.title,
                          style: const TextStyle(
                            color: Colors.white,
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
                              color: Colors.pinkAccent.shade100,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        const SizedBox(height: 8),
                        if (podcast.publishedAt != null)
                          Row(
                            children: [
                              Icon(Icons.calendar_today, size: 12, color: Colors.grey[500]),
                              const SizedBox(width: 4),
                              Text(
                                _formatDate(podcast.publishedAt!),
                                style: TextStyle(
                                  color: Colors.grey[500],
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
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: HtmlWidget(
                    podcast.summary!,
                    textStyle: TextStyle(
                      color: Colors.grey[300],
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
                    child: ElevatedButton.icon(
                      onPressed: () => _launchUrl(podcast.audioUrl ?? podcast.url),
                      icon: const Icon(Icons.play_circle_fill, size: 20),
                      label: const Text('Écouter'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pinkAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  
                  // Website button (if URL is different from audio URL)
                  if (podcast.url != null && podcast.url != podcast.audioUrl) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _launchUrl(podcast.url),
                        icon: const Icon(Icons.language, size: 18),
                        label: const Text('Site web'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.pinkAccent,
                          side: const BorderSide(color: Colors.pinkAccent),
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
                      'https://yaquoicesoir.prigent.site/?podcast#${podcast.id}',
                    ),
                    icon: const Icon(Icons.share, size: 20),
                    tooltip: 'Partager sur WhatsApp',
                    style: IconButton.styleFrom(
                      foregroundColor: const Color(0xFF25D366), // WhatsApp Green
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
