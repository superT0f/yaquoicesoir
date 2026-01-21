import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yaquoicesoir/models/podcast.dart';
import 'package:yaquoicesoir/services/api_service.dart';

class PodcastView extends StatefulWidget {
  const PodcastView({Key? key}) : super(key: key);

  @override
  State<PodcastView> createState() => _PodcastViewState();
}

class _PodcastViewState extends State<PodcastView> {
  final ApiService _apiService = ApiService();
  late Future<List<Podcast>> _podcastsFuture;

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

          return RefreshIndicator(
            onRefresh: _refresh,
            color: Colors.pinkAccent,
            backgroundColor: const Color(0xFF2D2D44),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: podcasts.length,
              itemBuilder: (context, index) {
                final podcast = podcasts[index];
                return _buildPodcastCard(podcast);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildPodcastCard(Podcast podcast) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D44),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _launchUrl(podcast.audioUrl ?? podcast.url),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: podcast.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: podcast.imageUrl!,
                          width: 80,
                          height: 80,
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
                          width: 80,
                          height: 80,
                          color: Colors.pinkAccent.withOpacity(0.2),
                          child: const Icon(Icons.mic, color: Colors.pinkAccent, size: 32),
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
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (podcast.podcastTitle != null)
                        Text(
                          podcast.podcastTitle!,
                          style: TextStyle(
                            color: Colors.pinkAccent.shade100,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.play_circle_fill, size: 20, color: Colors.pinkAccent),
                          const SizedBox(width: 6),
                          Text(
                            'Écouter',
                            style: TextStyle(
                              color: Colors.grey[300],
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          if (podcast.publishedAt != null)
                            Text(
                              _formatDate(podcast.publishedAt!),
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 10,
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
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return "Aujourd'hui";
    if (diff.inDays == 1) return "Hier";
    return "${date.day}/${date.month}/${date.year}";
  }
}
