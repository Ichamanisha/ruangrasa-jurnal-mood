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

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> saveEntries(List<MoodEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = [...entries]..sort((a, b) => b.date.compareTo(a.date));
    final encoded = jsonEncode(sorted.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  List<MoodEntry> entriesForDate(List<MoodEntry> entries, DateTime date) {
    final targetKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return entries.where((e) => e.dateKey == targetKey).toList();
  }
}