import 'package:flutter/material.dart';

class MoodVisual {
  final String label;
  final String emoji;
  final Color accentColor;
  final Color softBgColor;

  const MoodVisual({
    required this.label,
    required this.emoji,
    required this.accentColor,
    required this.softBgColor,
  });
}

class AppTheme {
  static const List<String> moods = ['Senang', 'Biasa', 'Sedih', 'Marah'];

  static const Map<String, MoodVisual> moodMap = {
    'Senang': MoodVisual(
      label: 'Senang',
      emoji: '😄',
      accentColor: Color(0xFF16A34A),
      softBgColor: Color(0xFFDCFCE7),
    ),
    'Biasa': MoodVisual(
      label: 'Biasa',
      emoji: '🙂',
      accentColor: Color(0xFF2563EB),
      softBgColor: Color(0xFFDBEAFE),
    ),
    'Sedih': MoodVisual(
      label: 'Sedih',
      emoji: '😔',
      accentColor: Color(0xFF7C3AED),
      softBgColor: Color(0xFFEDE9FE),
    ),
    'Marah': MoodVisual(
      label: 'Marah',
      emoji: '😠',
      accentColor: Color(0xFFDC2626),
      softBgColor: Color(0xFFFEE2E2),
    ),
  };

  static MoodVisual visualFor(String mood) {
    return moodMap[mood] ?? moodMap['Biasa']!;
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF8F9FC),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF4F46E5),
        surface: const Color(0xFFF8F9FC),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF8F9FC),
        foregroundColor: Color(0xFF111827),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
    );
  }

  static String formatIndonesianDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    const days = [
      'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
    ];
    final dayName = days[date.weekday - 1];
    final monthName = months[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }
}