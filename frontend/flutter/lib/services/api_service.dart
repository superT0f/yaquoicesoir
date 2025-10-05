import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:yaquoicesoir/models/programme.dart';

class ApiService {
  static const String baseUrl = 'https://yaquoicesoir.prigent.site/api';

  Future<List<Programme>> getProgrammes(DateTime date) async {
    try {
      final String formattedDate = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final response = await http.get(
        Uri.parse('$baseUrl/programmes.php?date=$formattedDate'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> programmesJson = data['programmes'] ?? [];
        
        return programmesJson.map((json) => Programme.fromJson(json)).toList();
      } else {
        throw Exception('Erreur HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
}