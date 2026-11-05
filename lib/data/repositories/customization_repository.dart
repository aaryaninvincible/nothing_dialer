import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customization_model.dart';

class CustomizationRepository {
  static const String _keySettings = 'nothing_dialer_customization_v1';

  Future<CustomizationModel> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keySettings);
    if (jsonStr != null) {
      try {
        final map = jsonDecode(jsonStr) as Map<String, dynamic>;
        return CustomizationModel.fromMap(map);
      } catch (_) {}
    }
    return const CustomizationModel();
  }

  Future<void> saveSettings(CustomizationModel model) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(model.toMap());
    await prefs.setString(_keySettings, jsonStr);
  }

  Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySettings);
  }
}
