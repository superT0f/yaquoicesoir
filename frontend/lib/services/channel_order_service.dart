import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ChannelOrderService {
  static const String _channelOrderKey = 'channel_order';

  /// Save the custom channel order
  Future<void> saveChannelOrder(List<String> channelNames) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(channelNames);
      await prefs.setString(_channelOrderKey, jsonString);
    } catch (e) {
      print('Error saving channel order: $e');
    }
  }

  /// Load the saved channel order
  /// Returns null if no saved order exists
  Future<List<String>?> loadChannelOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_channelOrderKey);
      
      if (jsonString == null) {
        return null;
      }
      
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.cast<String>();
    } catch (e) {
      print('Error loading channel order: $e');
      return null;
    }
  }

  /// Clear the saved channel order (reset to default)
  Future<void> clearChannelOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_channelOrderKey);
    } catch (e) {
      print('Error clearing channel order: $e');
    }
  }
}
