import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SelfCareStorage {
  static const String _itemsKey = 'ruangrasa_selfcare_items_v1';
  static const String _checkedKey = 'ruangrasa_selfcare_checked_v1';

  static const List<String> defaultItems = [
    'Minum air putih yang cukup',
    'Jauhkan layar HP/laptop 10 menit',
    'Tarik napas dalam & lepaskan bahu',
    'Dengarkan musik favorit penenang pikiran',
  ];

  static String todayKey([DateTime? date]) {
    final d = date ?? DateTime.now();
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  Future<List<String>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_itemsKey);

    if (raw == null || raw.isEmpty) {
      final initial = List<String>.from(defaultItems);
      await saveItems(initial);
      return initial;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final cleaned = decoded
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();
      if (cleaned.isEmpty) {
        final initial = List<String>.from(defaultItems);
        await saveItems(initial);
        return initial;
      }
      return cleaned;
    } catch (_) {
      return List<String>.from(defaultItems);
    }
  }

  Future<void> saveItems(List<String> items) async {
    final prefs = await SharedPreferences.getInstance();
    final cleaned = items
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
    await prefs.setString(_itemsKey, jsonEncode(cleaned));
  }

  /// Mengembalikan daftar item yang dicentang khusus pada tanggal `yyyy-MM-dd`.
  /// Jika tanggal tersimpan bukan hari ini, otomatis di-reset ke kosong untuk hari baru.
  Future<Set<String>> loadCheckedForToday() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_checkedKey);
    final currentKey = todayKey();

    if (raw == null || raw.isEmpty) {
      return <String>{};
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final savedDate = decoded['date']?.toString() ?? '';
      if (savedDate != currentKey) {
        await saveCheckedForToday(<String>{});
        return <String>{};
      }

      final list = (decoded['checked'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toSet();
      return list;
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> saveCheckedForToday(Set<String> checkedItems) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'date': todayKey(),
      'checked': checkedItems.toList(),
    };
    await prefs.setString(_checkedKey, jsonEncode(payload));
  }
}