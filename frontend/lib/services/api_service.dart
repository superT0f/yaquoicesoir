import 'dart:convert';
import 'dart:io';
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
        throw Exception('HTTP Error ${response.statusCode}: ${response.body}');
      }
    } on SocketException catch (e) {
      throw Exception(
          'Network error: Cannot resolve host. Please check your internet connection : $e');
    } on HttpException catch (e) {
      throw Exception('HTTP error: $e');
    } on FormatException catch (e) {
      throw Exception('Data format error: $e');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}
