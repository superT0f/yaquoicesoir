import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:yaquoicesoir/config/config.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:yaquoicesoir/models/podcast.dart';

class ApiService {
  Future<List<Programme>> getProgrammes(DateTime date) async {
    try {
      final String formattedDate =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

      // Use the new Laravel API endpoint
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/programmes?date=$formattedDate'),
        headers: {
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> programmesJson = data['programmes'] ?? [];

        return programmesJson.map((json) => Programme.fromJson(json)).toList();
      } else {
        throw Exception('Erreur HTTP ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Le serveur ne répond pas (Timeout)');
      }
      throw Exception('Erreur de connexion : $e');
    }
  }

  Future<Map<String, dynamic>> getStatus() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/status'),
        headers: {
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Erreur HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération du statut : $e');
    }
    }
  }

  Future<List<Podcast>> getPodcasts() async {
    try {
      // Trigger a fetch on the backend to refresh podcasts, ignore errors
      try {
        await http.post(Uri.parse('${AppConfig.apiBaseUrl}/podcasts/fetch'), headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 10));
      } catch (_) {}

      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/podcasts'),
        headers: {
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Podcast.fromJson(json)).toList();
      } else {
        throw Exception('Erreur HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de chargement des podcasts : $e');
    }
  }
}
