import 'package:flutter/material.dart';
import 'package:metro/pages/discover.dart';
import 'package:metro/theme/app_colors.dart';

class StationData {
  static const List<String> stations = [
    'El Harrach Centre',
    'El Harrach Gare',
    'Bachdjerah',
    'Bachdjerah Tennis',
    'Hai El Badr',
    'Mer et Soleil',
    'Amirouche',
    'Les Fusillés',
    'Jardin d’Essai',
    'Hamma',
    'Aïssat Idir',
    'Premier Mai',
    'Khelifa Boukhalfa',
    'Tafoura Grande Poste',
    'Ali Boumendjel',
    'Place des Martyrs',
    'Aïn Naadja',
    'Gué de Constantine',
    'Station des Ateliers',
  ];
  static const List<Station> stations_info = <Station>[
    Station('pdm', 'Place des Martyrs',
        'Historic central square in Algiers, commemorating Algerian independence martyrs.',
        'Grande Poste, National Museum, Kasbah entrance',
        0.06, 0.53,'Place des Martyrs metro'),
    Station('ab', 'Ali Boumendjel',
        'Named after the Algerian lawyer and nationalist hero.',
        'Business district, government buildings',
        0.22, 0.51,'Ali Boumendjel metro'),
    Station('tgp', 'Tafourah – Grande Poste',
        'Major postal and administrative hub in central Algiers.',
        'Central Post Office, shopping areas, cafes',
        0.30, 0.51,''),
    Station('kb', 'Khelifa Boukhalfa',
        'Named after an Algerian independence fighter.',
        'Residential area, local markets',
        0.37, 0.51,'Khelifa Boukhalfa'),
    Station('1er', '1er Mai',
        'Celebrates International Workers\' Day and labor movements.',
        'Port area, industrial heritage sites',
        0.44, 0.51,'1er Mai metro'),
    Station('aid', 'Aïssat Idir',
        'Named after the famous Kabyle singer and cultural icon.',
        'Cultural centers, music venues',
        0.50, 0.51,''),
    Station('ham', 'Hamma',
        'Located in the Hamma district, known for its gardens.',
        'Botanical Garden, El Hamma Zoo, parks',
        0.56, 0.51,'Hamma metro'),
    Station('jde', "Jardin d'Essai",
        'Adjacent to the famous Botanical Garden of Algiers.',
        'Botanical Garden, research facilities, nature walks',
        0.62, 0.51,"Jardin d'Essai"),
    Station('lfu', 'Les Fusillés',
        'Memorial to those executed during the independence struggle.',
        'Memorial sites, historical monuments',
        0.67, 0.51,'Les Fusillés metro'),
    Station('cam', 'Cité Amirouche',
        'Named after Colonel Amirouche, an independence war hero.',
        'Residential complex, community centers',
        0.72, 0.51,'Cité Amirouche metro'),
    Station('mes', 'Mer et Soleil',
        'Meaning "Sea and Sun" - coastal area station.',
        'Beach access, seaside restaurants, marina',
        0.76, 0.51,'Mer et Soleil metro'),
    Station('heb', 'Hai El Badr',
        'Junction station connecting to eastern and southern branches.',
        'Transport hub, shopping center',
        0.80, 0.51,'Hai El Badr metro'),
    Station('ehc', 'El Harrach Centre',
        'Central station of El Harrach municipality.',
        'Municipal buildings, commercial center',
        0.94, 0.33,'El Harrach Centre metro'),
    Station('ehg', 'El Harrach Gare',
        'Railway interchange station connecting to national rail network.',
        'Railway station, transport connections',
        0.90, 0.39,'El Harrach Gare metro'),
    Station('bjd', 'Bachdjerah',
        'Industrial and residential district station.',
        'Local markets, residential areas',
        0.86, 0.39,'Bachdjerah metro'),
    Station('bjt', 'Bachdjerah Tennis',
        'Sports facility area with tennis courts.',
        'Tennis club, sports facilities, recreation',
        0.82, 0.39,'Bachdjerah Tennis metro'),
    Station('and', 'Aïn Naâdja',
        'Eastern terminus station in growing suburban area.',
        'University campus, new developments',
        0.86, 0.70,'Aïn Naâdja metro'),
    Station('gdc', 'Gué de Constantine',
        'Named after the historic Constantine crossing.',
        'Historical sites, river crossing',
        0.83, 0.63,'Gué de Constantine metro'),
    Station('sda', 'Station des Ateliers',
        'Near the metro maintenance workshops and depot.',
        'Metro depot, industrial area',
        0.80, 0.58,'Station des Ateliers metro'),
  ];

  /// Your original grouped seed data (unchanged)
  static const Map<List<String>, List<Map<String, dynamic>>> _seedByGroup = {
    [
      'Place des Martyrs',
      'Mer et Soleil',
      'Amirouche',
      'Les Fusillés',
      'Jardin d’Essai',
      'Hamma',
      'Aïssat Idir',
      'Premier Mai',
      'Khelifa Boukhalfa',
      'Tafoura Grande Poste',
      'Ali Boumendjel',

    ]: [
      {'line': 'EL Harrach', 'time': '2 min', 'color': Colors.red},
      {'line': 'Place des Martyrs', 'time': '8 min', 'color': Colors.green},
    ],
    [
      'El Harrach Centre',
      'El Harrach Gare',
      'Bachdjerah',
      'Bachdjerah Tennis',
      'Hai El Badr A',
    ]: [
      {'line': 'Blue Line', 'time': '3 min', 'color': AppColors.primary},
      {'line': 'Gold Line', 'time': '7 min', 'color': Colors.amber},
    ],
  };


  static final Map<String, List<Map<String, dynamic>>> stationArrivals = _expandSeed();

  static Map<String, List<Map<String, dynamic>>> _expandSeed() {
    final result = <String, List<Map<String, dynamic>>>{};
    _seedByGroup.forEach((group, arrivals) {
      for (final station in group) {

        result[station] = arrivals.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    });
    return result;
  }
}
