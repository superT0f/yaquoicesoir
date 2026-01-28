import 'package:yaquoicesoir/config/config.dart';

class ChannelConfig {
  final String id;
  final String name;
  final bool popular;
  final String logoFileName;
  final String? liveUrl;

  const ChannelConfig({
    required this.id,
    required this.name,
    required this.popular,
    required this.logoFileName,
    this.liveUrl = '',
  });
}

class Channels {
  static const List<ChannelConfig> allChannels = [
    ChannelConfig(
        id: 'TF1.fr',
        name: 'TF1',
        popular: true,
        logoFileName: 'tf1.png',
        liveUrl: 'https://www.tf1.fr/tf1/direct'),
    ChannelConfig(
        id: 'France2.fr',
        name: 'France 2',
        popular: true,
        logoFileName: 'france2.png',
        liveUrl: 'https://www.france.tv/france-2/direct.html'),
    ChannelConfig(
        id: 'France3.fr',
        name: 'France 3',
        popular: true,
        logoFileName: 'france3.png',
        liveUrl: 'https://www.france.tv/france-3/direct.html'),
    ChannelConfig(
        id: 'CanalPlus.fr',
        name: 'Canal +',
        popular: true,
        logoFileName: 'canalplus.png',
        liveUrl: 'https://www.canalplus.com/live'),
    ChannelConfig(
        id: 'France5.fr',
        name: 'France 5',
        popular: true,
        logoFileName: 'france5.png',
        liveUrl: 'https://www.france.tv/france-5/direct.html'),
    ChannelConfig(
        id: 'M6.fr',
        name: 'M6',
        popular: true,
        logoFileName: 'm6.png',
        liveUrl: 'https://www.6play.fr/m6/direct'),
    ChannelConfig(
        id: 'Arte.fr',
        name: 'Arte',
        popular: true,
        logoFileName: 'arte.png',
        liveUrl: 'https://www.arte.tv/fr/direct/'),
    ChannelConfig(
        id: 'C8.fr',
        name: 'C8',
        popular: true,
        logoFileName: 'C8.png',
        liveUrl: 'https://www.canalplus.com/live/c8'),
    ChannelConfig(
        id: 'W9.fr',
        name: 'W9',
        popular: true,
        logoFileName: 'W9.png',
        liveUrl: 'https://www.6play.fr/w9/direct'),
    ChannelConfig(
        id: 'TMC.fr',
        name: 'TMC',
        popular: true,
        logoFileName: 'tmc.png',
        liveUrl: 'https://www.tf1.fr/tmc/direct'),
    ChannelConfig(
        id: 'NT1.fr',
        name: 'NT1',
        popular: true,
        logoFileName: 'nt1.png',
        liveUrl: 'https://www.tf1.fr/tfx/direct'),
    ChannelConfig(
        id: 'LaChaineParlementaire.fr',
        name: 'LCP',
        popular: true,
        logoFileName: 'LaChaineParlementaire.png',
        liveUrl: 'https://lcp.fr/direct-lcp-5434'),
    ChannelConfig(
        id: 'France4.fr',
        name: 'France 4',
        popular: true,
        logoFileName: 'france4.png',
        liveUrl: 'https://www.france.tv/france-4/direct/'),
    ChannelConfig(
        id: 'BFMTV.fr',
        name: 'BFMTV',
        popular: true,
        logoFileName: 'BFMTV.png',
        liveUrl: 'https://www.bfmtv.com/live/'),
    ChannelConfig(
        id: 'CNews.fr',
        name: 'CNews',
        popular: true,
        logoFileName: 'CNews.png',
        liveUrl: 'https://www.cnews.fr/direct'),
    ChannelConfig(
        id: 'CStar.fr',
        name: 'Cstar',
        popular: true,
        logoFileName: 'CStar.png',
        liveUrl: 'https://www.6play.fr/cstar/direct'),
    ChannelConfig(
        id: 'Gulli.fr',
        name: 'Gulli',
        popular: true,
        logoFileName: 'Gulli.png',
        liveUrl: 'https://www.gulli.fr/direct'),
    ChannelConfig(
        id: 'NRJ12.fr',
        name: 'NRJ 12',
        popular: true,
        logoFileName: 'NRJ12.png',
        liveUrl: 'https://www.nrj-play.fr/nrj12/direct'),
    ChannelConfig(
        id: 'T18.fr',
        name: 'T18',
        popular: true,
        logoFileName: 'T18.png',
        liveUrl: 'https://t18.fr/'),
    ChannelConfig(
        id: 'NOVO19.fr',
        name: 'NOVO19',
        popular: true,
        logoFileName: 'NOVO19.png',
        liveUrl: 'https://www.6play.fr/novo19/direct'),
    ChannelConfig(
        id: 'TF1SeriesFilms.fr',
        name: 'TF1 Series Films',
        popular: true,
        logoFileName: 'TF1SeriesFilms.png',
        liveUrl: 'https://www.tf1.fr/tf1/direct'),
    ChannelConfig(
        id: 'LEquipe21.fr',
        name: 'L\'Equipe 21',
        popular: true,
        logoFileName: 'LEquipe21.png',
        liveUrl: 'https://www.lequipe.fr/Directs'),
    ChannelConfig(
        id: '6ter.fr',
        name: '6ter',
        popular: true,
        logoFileName: '6ter.png',
        liveUrl: 'https://www.6play.fr/6ter/direct'),
    ChannelConfig(
        id: 'Numero23.fr',
        name: 'RMC Story',
        popular: true,
        logoFileName: 'RMCStory.png',
        liveUrl: 'https://rmcstory.bfmtv.com/live/'),
    ChannelConfig(
        id: 'RMCDecouverte.fr',
        name: 'RMC Decouverte',
        popular: true,
        logoFileName: 'RMCDecouverte.png',
        liveUrl: 'https://rmcdecouverte.bfmtv.com/live/'),
    ChannelConfig(
        id: 'Cherie25.fr',
        name: 'Cherie 25',
        popular: true,
        logoFileName: 'Cherie25.png',
        liveUrl: 'https://www.nrj-play.fr/cherie25/direct'),
    ChannelConfig(
        id: 'LCI.fr',
        name: 'LCI',
        popular: true,
        logoFileName: 'LCI.png',
        liveUrl: 'https://www.lci.fr/direct'),
    ChannelConfig(
        id: 'FranceInfo.fr',
        name: 'France Info',
        popular: true,
        logoFileName: 'FranceInfo.png',
        liveUrl: 'https://www.francetvinfo.fr/replay-radio/franceinfo/'),
    ChannelConfig(
        id: 'ParisPremiere.fr',
        name: 'Paris Premiere',
        popular: true,
        logoFileName: 'ParisPremiere.png',
        liveUrl: 'https://www.mycanal.fr/direct/paris-premiere'),
    ChannelConfig(
        id: 'CanalPlusSport.fr',
        name: 'Canal + sport',
        popular: true,
        logoFileName: 'CanalPlusSport.png',
        liveUrl: 'https://www.canalplus.com/live'),
    ChannelConfig(
        id: 'CanalPlusCinema.fr',
        name: 'Canal + cinema',
        popular: true,
        logoFileName: 'CanalPlusCinema.png',
        liveUrl: 'https://www.canalplus.com/live'),
    ChannelConfig(
        id: 'PlanetePlus.fr',
        name: 'Planete Plus',
        popular: true,
        logoFileName: 'PlanetePlus.png',
        liveUrl: 'https://www.mycanal.fr/direct/planete-plus'),
  ];

  // Liste des IDs pour le backend
  static List<String> get channelIds =>
      allChannels.map((channel) => channel.id).toList();

  // Liste des noms pour le frontend
  static List<String> get channelNames =>
      allChannels.map((channel) => channel.name).toList();

  // Map pour les logos
  static Map<String, String> get channelLogos {
    return {
      for (var channel in allChannels)
        channel.id: '${AppConfig.assetsBaseUrl}/${channel.logoFileName}'
    };
  }

  // Map pour les noms par ID
  static Map<String, String> get channelNamesById {
    return {for (var channel in allChannels) channel.id: channel.name};
  }

  // Obtenir un canal par son ID
  static ChannelConfig? getById(String id) {
    try {
      return allChannels.firstWhere((channel) => channel.id == id);
    } catch (e) {
      return null;
    }
  }

  static ChannelConfig? getByName(String name) {
    try {
      return allChannels.firstWhere((channel) => channel.name == name);
    } catch (e) {
      return null;
    }
  }
}
