class Channel {
  final String id;
  final String name;
  final bool popular;
  String logoUrl = "";

  Channel({
    required this.id,
    required this.name,
    required this.popular,
  }){
    var nameNormalized = name.replaceAll(' ', '');
    logoUrl = "assets/images/$nameNormalized.png";
  }

  static List<Channel> allChannels = [
    Channel(id: 'TF1.fr', name: 'TF1', popular: true),
    Channel(id: 'France2.fr', name: 'France 2', popular: true),
    Channel(id: 'France3.fr', name: 'France 3', popular: false),
    Channel(id: 'CanalPlus.fr', name: 'Canal+', popular: true),
    Channel(id: 'Arte.fr', name: 'Arte', popular: false),
    Channel(id: 'M6.fr', name: 'M6', popular: true),
    Channel(id: 'TMC.fr', name: 'TMC', popular: true),
  ];
}