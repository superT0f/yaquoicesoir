class Programme {
  final int id;
  final String channelId;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime stopTime;
  final String category;
  final int durationMinutes;
  final String channelIcon;
  final String programIconUrl;
  final int primeTimeSlot;
  final double importanceScore;
  final String channelName;
  final String categoryType;
  
  DateTime get endTime => stopTime;

  Programme({
    required this.id,
    required this.channelId,
    required this.title,
    required this.description,
    required this.startTime,
    required this.stopTime,
    required this.category,
    required this.durationMinutes,
    required this.channelIcon,
    required this.programIconUrl,
    required this.primeTimeSlot,
    required this.importanceScore,
    required this.channelName,
    required this.categoryType,
  });

  factory Programme.fromJson(Map<String, dynamic> json) {
    return Programme(
      id: json['id'] ?? 0,
      channelId: json['channel_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      startTime: DateTime.parse(json['start_time']),
      stopTime: DateTime.parse(json['stop_time']),
      category: json['category'] ?? '',
      durationMinutes: json['duration_minutes'] ?? 0,
      channelIcon: json['icon_url'] ?? '',
      programIconUrl: json['program_icon_url'] ?? '',
      primeTimeSlot: json['prime_time_slot'] ?? 1,
      importanceScore: (json['importance_score'] ?? 0).toDouble(),
      channelName: json['channel'] ?? '',
      categoryType: json['category_type'] ?? 'default',
    );
  }
}