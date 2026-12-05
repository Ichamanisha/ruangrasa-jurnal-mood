import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/ruang_rasa_header.dart';

class MoodStatsScreen extends StatelessWidget {
  final List<MoodEntry> entries;

  const MoodStatsScreen({super.key, required this.entries});

  int _calculateStreak(List<MoodEntry> source) {
    if (source.isEmpty) return 0;
    final dates = source.map((e) => e.normalizedDate).toSet();
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);

    if (!dates.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!dates.contains(cursor)) return 0;
    }

    var streak = 0;
    while (dates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  bool _hasTodayEntry(List<MoodEntry> source) {
    final now = DateTime.now();
    final todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return source.any((e) => e.dateKey == todayKey);
  }

  _WeeklyInsight _buildWeeklyInsight(List<MoodEntry> allEntries) {
    final now = DateTime.now();
    final startWindow = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 6));

    final weeklyEntries = allEntries
        .where((e) => !e.normalizedDate.isBefore(startWindow))
        .toList();

    if (weeklyEntries.isEmpty) {
      return const _WeeklyInsight(
        headline: 'Belum Ada Catatan 7 Hari Terakhir',
        summary:
            'Kamu belum mencatat mood dalam sepekan terakhir. Satu catatan singkat hari ini sudah cukup untuk mulai membaca polamu.',
        advice:
            'Coba luangkan 1–2 menit sebelum tidur untuk menuliskan suasana hati dan satu hal kecil yang kamu jalani.',
        motivation:
            'Tidak perlu menunggu hari yang sempurna untuk mulai merawat diri dan mencatat rasa.',
        badgeColor: AppTheme.skyAccent,
        topActivities: [],
      );
    }

    final Map<String, int> counts = {
      for (final m in AppTheme.moods)
        m: weeklyEntries.where((e) => e.mood == m).length,
    };

    final Map<String, int> weeklyTags = {};
    for (final e in weeklyEntries) {
      for (final t in e.tags) {
        weeklyTags[t] = (weeklyTags[t] ?? 0) + 1;
      }
    }
    final sortedWeeklyTags = weeklyTags.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topTags = sortedWeeklyTags.take(3).map((e) => e.key).toList();
    final topTagText = topTags.isEmpty ? null : topTags.join(', ');

    final sortedMoods = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topMood = sortedMoods.first;
    final secondMood = sortedMoods.length > 1 ? sortedMoods[1] : null;
    final isBalanced = secondMood != null && topMood.value == secondMood.value;

    if (isBalanced) {
      return _WeeklyInsight(
        headline: 'Minggu Ini Penuh Warna & Dinamis',
        summary:
            'Dalam 7 hari terakhir (${weeklyEntries.length} catatan), mood ${topMood.key} dan ${secondMood.key} muncul seimbang.${topTagText != null ? ' Aktivitas yang paling sering muncul: $topTagText.' : ''}',
        advice:
            'Perhatikan momen kapan mood-mu berubah agar kamu tahu hal apa yang memberi energi dan hal apa yang menguras tenaga.',
        motivation:
            'Wajar banget kalau satu minggu isinya campur aduk—kamu tetap melangkah dengan cukup baik.',
        badgeColor: AppTheme.lavenderAccent,
        topActivities: topTags,
      );
    }

    switch (topMood.key) {
      case 'Sedih':
        return _WeeklyInsight(
          headline: 'Minggu Ini Cenderung Lebih Banyak Sedih',
          summary:
              'Dari ${weeklyEntries.length} catatan dalam 7 hari terakhir, rasa Sedih paling sering muncul (${topMood.value}x).${topTagText != null ? ' Sering berkaitan dengan: $topTagText.' : ''}',
          advice:
              'Kurangi ekspektasi yang terlalu berat dulu, beri ruang istirahat yang cukup, dan coba cerita ke orang yang bikin kamu merasa aman.',
          motivation:
              'Sedih bukan tanda kamu lemah—itu tanda hatimu sedang butuh perhatian dan kelembutan ekstra. Hari berat ini akan berlalu pelan-pelan.',
          badgeColor: const Color(0xFF6D59B5),
          topActivities: topTags,
        );
      case 'Marah':
        return _WeeklyInsight(
          headline: 'Minggu Ini Emosi Cenderung Lebih Tegang / Marah',
          summary:
              'Dalam 7 hari terakhir (${weeklyEntries.length} catatan), rasa Marah/kesal paling dominan (${topMood.value}x).${topTagText != null ? ' Paling sering muncul saat: $topTagText.' : ''}',
          advice:
              'Sebelum membalas atau mengambil keputusan saat emosi memuncak, coba jeda sejenak, tarik napas dalam, dan tetapkan batas waktu istirahat yang jelas.',
          motivation:
              'Rasa kesalmu sering kali menjadi sinyal bahwa batasmu sedang lelah atau terlewati. Menenangkan diri sejenak adalah bentuk sayang ke diri sendiri.',
          badgeColor: const Color(0xFFC85A53),
          topActivities: topTags,
        );
      case 'Senang':
        return _WeeklyInsight(
          headline: 'Minggu Ini Cenderung Cerah & Penuh Senang',
          summary:
              'Dalam 7 hari terakhir (${weeklyEntries.length} catatan), mood Senang paling banyak terasa (${topMood.value}x).${topTagText != null ? ' Sering hadir di sekitar aktivitas: $topTagText.' : ''}',
          advice:
              'Catat hal-hal kecil yang bikin hari-harimu terasa ringan minggu ini supaya bisa jadi "amunisi" saat hari sibuk atau kurang bersahabat datang.',
          motivation:
              'Keren banget—nikmati rasa syukur dan energi positif ini tanpa perlu merasa bersalah saat senang.',
          badgeColor: const Color(0xFF2E8B67),
          topActivities: topTags,
        );
      case 'Biasa':
      default:
        return _WeeklyInsight(
          headline: 'Minggu Ini Relatif Tenang & Stabil',
          summary:
              'Dalam 7 hari terakhir (${weeklyEntries.length} catatan), mood Biasa/tenang paling mendominasi (${topMood.value}x).${topTagText != null ? ' Aktivitas dominan: $topTagText.' : ''}',
          advice:
              'Hari-hari yang datar juga penting untuk menjaga ritme. Pertahankan rutinitas kecil yang bikin kepalamu tetap lega.',
          motivation:
              'Nggak semua hari harus luar biasa heboh—hari yang tenang pun punya nilai tersendiri buat memulihkan tenaga.',
          badgeColor: const Color(0xFF3B7EA1),
          topActivities: topTags,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final streak = _calculateStreak(entries);
    final hasToday = _hasTodayEntry(entries);

    if (entries.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 148),
        children: [
          RuangRasaHeader(
            title: 'Statistik & Analisis Mood',
            subtitle: 'Baca pola rasa mingguan dan insight dirimu',
            streakDays: streak,
            hasTodayEntry: hasToday,
          ),
          const SizedBox(height: 20),
          const GlassSurface(
            padding: EdgeInsets.all(24),
            child: Text(
              'Belum ada data untuk dianalisis. Yuk tulis jurnal pertamamu dulu!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.inkSecondary),
            ),
          ),
        ],
      );
    }

    final total = entries.length;
    final avgIntensity =
        entries.fold<int>(0, (sum, e) => sum + e.intensity) / total;
    final weeklyInsight = _buildWeeklyInsight(entries);

    final Map<String, int> moodCounts = {
      for (final m in AppTheme.moods)
        m: entries.where((e) => e.mood == m).length,
    };

    final Map<String, int> tagCounts = {};
    for (final e in entries) {
      for (final t in e.tags) {
        tagCounts[t] = (tagCounts[t] ?? 0) + 1;
      }
    }
    final sortedTags = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final recentTrend = entries.take(7).toList().reversed.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 148),
      children: [
        RuangRasaHeader(
          title: 'Statistik & Analisis Mood',
          subtitle: 'Ringkasan 7 hari terakhir, pola, dan motivasi',
          streakDays: streak,
          hasTodayEntry: hasToday,
        ),
        const SizedBox(height: 14),
        GlassSurface(
          padding: const EdgeInsets.all(16),
          tintColor: weeklyInsight.badgeColor.withValues(alpha: 0.14),
          borderColor: weeklyInsight.badgeColor.withValues(alpha: 0.35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: weeklyInsight.badgeColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Analisis 1 Minggu',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: weeklyInsight.badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                weeklyInsight.headline,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                weeklyInsight.summary,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '💡 Saran untuk Kamu',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weeklyInsight.advice,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      '🌱 Kata Penyemangat',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '"${weeklyInsight.motivation}"',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontStyle: FontStyle.italic,
                        height: 1.45,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _SummaryMetricCard(
                label: 'Total Catatan',
                value: '$total Entri',
                accent: AppTheme.sagePrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryMetricCard(
                label: 'Rata-rata Tingkat',
                value: '${avgIntensity.toStringAsFixed(1)} / 5',
                accent: const Color(0xFF3B7EA1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GlassSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Distribusi Mood',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 14),
              ...AppTheme.moods.map((mood) {
                final visual = AppTheme.visualFor(mood);
                final count = moodCounts[mood] ?? 0;
                final ratio = total == 0 ? 0.0 : count / total;
                final pct = (ratio * 100).toStringAsFixed(0);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${visual.emoji}  ${visual.label}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                              color: AppTheme.inkPrimary,
                            ),
                          ),
                          Text(
                            '$count catatan ($pct%)',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 10,
                          backgroundColor:
                              visual.softBgColor.withValues(alpha: 0.55),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            visual.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tren Tingkat Rasa (7 Catatan Terbaru)',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 150,
                width: double.infinity,
                child: CustomPaint(
                  painter: _IntensityChartPainter(entries: recentTrend),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Insight Aktivitas Dominan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 10),
              if (sortedTags.isEmpty)
                const Text(
                  'Belum ada aktivitas & konteks yang dipilih di jurnal.',
                  style: TextStyle(color: AppTheme.inkSecondary, fontSize: 13),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: sortedTags
                      .map(
                        (t) => Chip(
                          label: Text('${t.key} (${t.value}x)'),
                          backgroundColor: AppTheme.mintSoft,
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyInsight {
  final String headline;
  final String summary;
  final String advice;
  final String motivation;
  final Color badgeColor;
  final List<String> topActivities;

  const _WeeklyInsight({
    required this.headline,
    required this.summary,
    required this.advice,
    required this.motivation,
    required this.badgeColor,
    required this.topActivities,
  });
}

class _SummaryMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _SummaryMetricCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppTheme.inkSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _IntensityChartPainter extends CustomPainter {
  final List<MoodEntry> entries;

  _IntensityChartPainter({required this.entries});

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.isEmpty) return;

    final gridPaint = Paint()
      ..color = AppTheme.sagePrimary.withValues(alpha: 0.16)
      ..strokeWidth = 1;

    for (int level = 1; level <= 5; level++) {
      final y = size.height - ((level - 1) / 4) * (size.height - 24) - 12;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final linePaint = Paint()
      ..color = AppTheme.sagePrimary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();
    final points = <Offset>[];
    final stepX = entries.length == 1
        ? size.width / 2
        : (size.width - 32) / (entries.length - 1);

    for (int i = 0; i < entries.length; i++) {
      final x = entries.length == 1 ? size.width / 2 : 16 + i * stepX;
      final normalized = (entries[i].intensity.clamp(1, 5) - 1) / 4;
      final y = size.height - normalized * (size.height - 24) - 12;
      final pt = Offset(x, y);
      points.add(pt);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }

    canvas.drawPath(path, linePaint);

    for (int i = 0; i < points.length; i++) {
      final visual = AppTheme.visualFor(entries[i].mood);
      canvas.drawCircle(
        points[i],
        6,
        Paint()..color = visual.accentColor,
      );
      canvas.drawCircle(
        points[i],
        3,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _IntensityChartPainter oldDelegate) {
    return oldDelegate.entries != entries;
  }
}