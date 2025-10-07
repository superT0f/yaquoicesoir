import 'dart:convert';

import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../models/programme.dart';

class ApiService {
  Future<List<Programme>> getProgrammes(DateTime date) async {
    try {
      final String formattedDate = 
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/programmes.php?date=$formattedDate'),
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'YaQuoiCeSoir/1.0',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> programmesJson = data['programmes'] ?? [];
        
        return programmesJson.map((json) => Programme.fromJson(json)).toList();
      } else {
        throw Exception('Erreur HTTP ${response.statusCode}: ${response.body}');
      }
    } on http.ClientException catch (e) {
      throw Exception('Erreur de connexion: $e');
    } on FormatException catch (e) {
      throw Exception('Erreur de format des données: $e');
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }
}