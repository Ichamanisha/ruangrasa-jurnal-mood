import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class ActivityStorage {
  static const String _storageKey = 'ruangrasa_activities_v1';

  Future<List<String>> loadActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw == null || raw.isEmpty) {
      final defaults = List<String>.from(AppTheme.availableTags);
      await saveActivities(defaults);
      return defaults;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final cleaned = decoded
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toSet()
          .toList();
      if (cleaned.isEmpty) {
        final defaults = List<String>.from(AppTheme.availableTags);
        await saveActivities(defaults);
        return defaults;
      }
      return cleaned;
    } catch (_) {
      return List<String>.from(AppTheme.availableTags);
    }
  }

  Future<void> saveActivities(List<String> activities) async {
    final prefs = await SharedPreferences.getInstance();
    final cleaned = activities
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();
    await prefs.setString(_storageKey, jsonEncode(cleaned));
  }
}