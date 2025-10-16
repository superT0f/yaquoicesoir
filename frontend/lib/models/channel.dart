import '../config/channels.dart';

class Channel {
  final String id;
  final String name;
  final bool popular;
  String logoUrl = "";

  Channel({
    required this.id,
    required this.name,
    required this.popular,
  }) {
    final channelConfig = Channels.getById(id);
    logoUrl = "assets/images/${channelConfig?.logoFileName ?? 'placeholder.png'}";
  }

  static List<Channel> get allChannels {
    return Channels.allChannels.map((config) => Channel(
      id: config.id,
      name: config.name,
      popular: config.popular,
    )).toList();
  }
}