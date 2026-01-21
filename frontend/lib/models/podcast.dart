class Podcast {
  final int id;
  final String title;
  final String? summary;
  final String? url;
  final String? imageUrl;
  final String? audioUrl;
  final String? podcastTitle;
  final DateTime? publishedAt;

  Podcast({
    required this.id,
    required this.title,
    this.summary,
    this.url,
    this.imageUrl,
    this.audioUrl,
    this.podcastTitle,
    this.publishedAt,
  });

  factory Podcast.fromJson(Map<String, dynamic> json) {
    return Podcast(
      id: json['id'],
      title: json['title'],
      summary: json['summary'],
      url: json['url'],
      imageUrl: json['image_url'],
      audioUrl: json['audio_url'],
      podcastTitle: json['podcast_title'],
      publishedAt: json['published_at'] != null 
          ? DateTime.parse(json['published_at'])
          : null,
    );
  }
}
