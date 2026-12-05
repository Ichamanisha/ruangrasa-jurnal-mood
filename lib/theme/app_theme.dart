import 'dart:ui';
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
  static const Color sagePrimary = Color(0xFF5FA88E);
  static const Color mintSoft = Color(0xFFDDF3E8);
  static const Color creamBase = Color(0xFFF6FAF7);
  static const Color honeyAccent = Color(0xFFF4C46B);
  static const Color lavenderAccent = Color(0xFFB9A8E8);
  static const Color skyAccent = Color(0xFF8EC5E8);
  static const Color inkPrimary = Color(0xFF1A2622);
  static const Color inkSecondary = Color(0xFF5C6D66);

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
      accentColor: Color(0xFF2E8B67),
      softBgColor: Color(0xFFDDF5E9),
    ),
    'Biasa': MoodVisual(
      label: 'Biasa',
      emoji: '🙂',
      accentColor: Color(0xFF3B7EA1),
      softBgColor: Color(0xFFE2F1F8),
    ),
    'Sedih': MoodVisual(
      label: 'Sedih',
      emoji: '😔',
      accentColor: Color(0xFF6D59B5),
      softBgColor: Color(0xFFECE7FA),
    ),
    'Marah': MoodVisual(
      label: 'Marah',
      emoji: '😠',
      accentColor: Color(0xFFC85A53),
      softBgColor: Color(0xFFFBE5E3),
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

  /// Label intensitas deskriptif yang lebih jelas dibanding angka 1..5
  static String intensityLabel(int value, {String? mood}) {
    final clamped = value.clamp(1, 5);
    switch (mood) {
      case 'Senang':
        const labels = {
          1: 'Sedikit Senang',
          2: 'Lumayan Senang',
          3: 'Cukup Senang',
          4: 'Senang Banget',
          5: 'Sangat Senang',
        };
        return labels[clamped]!;
      case 'Sedih':
        const labels = {
          1: 'Sedikit Sedih',
          2: 'Agak Sedih',
          3: 'Cukup Sedih',
          4: 'Sedih Banget',
          5: 'Sangat Sedih',
        };
        return labels[clamped]!;
      case 'Marah':
        const labels = {
          1: 'Sedikit Kesal',
          2: 'Agak Kesal',
          3: 'Cukup Kesal',
          4: 'Sangat Kesal',
          5: 'Sangat Marah',
        };
        return labels[clamped]!;
      case 'Biasa':
      default:
        const labels = {
          1: 'Sangat Tenang',
          2: 'Santai',
          3: 'Cukup Biasa',
          4: 'Lumayan Padat',
          5: 'Penuh Kesan',
        };
        return labels[clamped]!;
    }
  }

  static String formatMoodIntensity(String mood, int intensity) {
    final visual = visualFor(mood);
    return '${visual.label} · ${intensityLabel(intensity, mood: mood)}';
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: creamBase,
      colorScheme: ColorScheme.fromSeed(
        seedColor: sagePrimary,
        primary: sagePrimary,
        secondary: lavenderAccent,
        surface: creamBase,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: inkPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.78),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.9)),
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

/// Komponen kartu glassmorphism ringan & modern selaras logo RuangRasa
class GlassSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? tintColor;
  final Color? borderColor;
  final double blurSigma;

  const GlassSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.tintColor,
    this.borderColor,
    this.blurSigma = 18,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTint =
        tintColor ?? Colors.white.withValues(alpha: 0.44);
    final effectiveBorder =
        borderColor ?? Colors.white.withValues(alpha: 0.65);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: effectiveTint,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: effectiveBorder, width: 1.25),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1F3A32).withValues(alpha: 0.045),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}