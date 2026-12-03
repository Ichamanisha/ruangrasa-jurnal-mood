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

  static const List<String> availableTags = [
    'Kuliah',
    'Organisasi',
    'Proyek',
    'Latihan',
    'Me Time',
    'Keluarga',
    'Pasangan',
    'Istirahat',
  ];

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

  static const Map<String, List<String>> moodPrompts = {
    'Senang': [
      'Momen kecil apa hari ini yang bikin senyummu nggak berhenti?',
      'Siapa yang membuat harimu terasa lebih cerah hari ini?',
      'Pencapaian atau progres apa yang paling ingin kamu rayakan malam ini?',
    ],
    'Biasa': [
      'Hal rutin apa yang berjalan lancar dan tenang hari ini?',
      'Kalau hari ini adalah sebuah cuaca, seperti apa suasananya?',
      'Ada hal sederhana yang ingin kamu syukuri meski hari terasa datar?',
    ],
    'Sedih': [
      'Bagian mana dari hari ini yang terasa paling berat buatmu?',
      'Apa satu hal lembut yang bisa kamu lakukan untuk dirimu sendiri sekarang?',
      'Kalau sahabatmu merasakan hal yang sama, kalimat apa yang ingin kamu bilang?',
    ],
    'Marah': [
      'Apa pemicu utama yang bikin emosimu naik hari ini?',
      'Batasan (boundary) apa yang merasa terlewati hari ini?',
      'Setelah tarik napas dalam beberapa kali, apa yang sebenarnya paling kamu butuhkan?',
    ],
  };

  static MoodVisual visualFor(String mood) {
    return moodMap[mood] ?? moodMap['Biasa']!;
  }

  static String intensityLabel(int value) {
    switch (value) {
      case 1:
        return 'Sangat Ringan';
      case 2:
        return 'Ringan';
      case 3:
        return 'Sedang';
      case 4:
        return 'Kuat';
      case 5:
        return 'Sangat Kuat';
      default:
        return 'Sedang';
    }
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