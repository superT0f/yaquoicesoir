import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:yaquoicesoir/config/config.dart';
import 'package:yaquoicesoir/models/programme.dart';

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
}
