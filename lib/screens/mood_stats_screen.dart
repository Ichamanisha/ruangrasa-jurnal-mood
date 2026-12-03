import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../theme/app_theme.dart';

class MoodStatsScreen extends StatelessWidget {
  final List<MoodEntry> entries;

  const MoodStatsScreen({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Belum ada data untuk dianalisis. Yuk tulis jurnal pertamamu dulu!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
        ),
      );
    }

    final total = entries.length;
    final avgIntensity = entries.fold<int>(0, (sum, e) => sum + e.intensity) / total;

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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryMetricCard(
                label: 'Total Jurnal',
                value: '$total Hari',
                accent: const Color(0xFF4F46E5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryMetricCard(
                label: 'Rata-rata Intensitas',
                value: '${avgIntensity.toStringAsFixed(1)} / 5',
                accent: const Color(0xFF0D9488),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Distribusi Mood',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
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
                            ),
                          ),
                          Text(
                            '$count hari ($pct%)',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF6B7280),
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
                          backgroundColor: visual.softBgColor.withValues(alpha: 0.45),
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
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tren Intensitas (7 Catatan Terbaru)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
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
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Insight Aktivitas Dominan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              if (sortedTags.isEmpty)
                const Text(
                  'Belum ada tag aktivitas yang dipilih di jurnal.',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: sortedTags
                      .map(
                        (t) => Chip(
                          label: Text('${t.key} (${t.value}x)'),
                          backgroundColor: const Color(0xFFEEF2FF),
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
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
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 1;

    for (int level = 1; level <= 5; level++) {
      final y = size.height - ((level - 1) / 4) * (size.height - 24) - 12;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF4F46E5)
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