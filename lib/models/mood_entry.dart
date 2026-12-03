class MoodEntry {
  final String id;
  final DateTime date;
  final String mood; // 'Senang', 'Biasa', 'Sedih', 'Marah'
  final String note;

  MoodEntry({
    required this.id,
    required this.date,
    required this.mood,
    required this.note,
  });

  DateTime get normalizedDate => DateTime(date.year, date.month, date.day);

  String get dateKey {
    final d = normalizedDate;
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  MoodEntry copyWith({
    String? id,
    DateTime? date,
    String? mood,
    String? note,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': normalizedDate.toIso8601String(),
      'mood': mood,
      'note': note,
    };
  }

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      mood: json['mood'] as String,
      note: json['note'] as String,
    );
  }
}