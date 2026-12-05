import '../theme/app_theme.dart';

class MoodEntry {
  final String id;
  final DateTime date;
  final String mood; // 'Senang', 'Biasa', 'Sedih', 'Marah'
  final String note;
  final int intensity; // 1..5
  final List<String> tags;
  final String gratitude;
  final bool isFavorite;

  MoodEntry({
    required this.id,
    required this.date,
    required this.mood,
    required this.note,
    this.intensity = 3,
    this.tags = const [],
    this.gratitude = '',
    this.isFavorite = false,
  });

  DateTime get normalizedDate => DateTime(date.year, date.month, date.day);

  String get dateKey {
    final d = normalizedDate;
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  String get intensityDescription =>
      AppTheme.intensityLabel(intensity, mood: mood);

  String get moodSummaryLabel =>
      AppTheme.formatMoodIntensity(mood, intensity);

  MoodEntry copyWith({
    String? id,
    DateTime? date,
    String? mood,
    String? note,
    int? intensity,
    List<String>? tags,
    String? gratitude,
    bool? isFavorite,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      intensity: intensity ?? this.intensity,
      tags: tags ?? this.tags,
      gratitude: gratitude ?? this.gratitude,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'mood': mood,
      'note': note,
      'intensity': intensity,
      'tags': tags,
      'gratitude': gratitude,
      'isFavorite': isFavorite,
    };
  }

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    final rawIntensity = json['intensity'];
    final parsedIntensity = rawIntensity is int
        ? rawIntensity.clamp(1, 5)
        : int.tryParse(rawIntensity?.toString() ?? '')?.clamp(1, 5) ?? 3;

    final rawTags = json['tags'];
    final parsedTags = rawTags is List
        ? rawTags.map((e) => e.toString()).toList()
        : <String>[];

    return MoodEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      mood: json['mood'] as String,
      note: json['note'] as String,
      intensity: parsedIntensity,
      tags: parsedTags,
      gratitude: (json['gratitude'] as String?) ?? '',
      isFavorite: (json['isFavorite'] as bool?) ?? false,
    );
  }
}