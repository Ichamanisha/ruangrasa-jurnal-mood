import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mood_entry.dart';

class MoodStorage {
  static const String _storageKey = 'jurnal_mood_harian_entries_v1';

  Future<List<MoodEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    final items = decoded
        .map((item) => MoodEntry.fromJson(item as Map<String, dynamic>))
        .toList();

    items.sort((a, b) => b.normalizedDate.compareTo(a.normalizedDate));
    return items;
  }

  Future<void> saveEntries(List<MoodEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  bool isDuplicateDate(
    List<MoodEntry> entries,
    DateTime targetDate, {
    String? ignoreId,
  }) {
    final targetKey =
        '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}';
    return entries.any((e) => e.dateKey == targetKey && e.id != ignoreId);
  }
}