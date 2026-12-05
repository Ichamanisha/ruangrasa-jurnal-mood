import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/ruang_rasa_header.dart';

class MoodCalendarScreen extends StatefulWidget {
  final List<MoodEntry> entries;
  final Future<void> Function(MoodEntry entry) onOpenDetail;
  final Future<void> Function(DateTime preselectedDate) onCreateForDate;

  const MoodCalendarScreen({
    super.key,
    required this.entries,
    required this.onOpenDetail,
    required this.onCreateForDate,
  });

  @override
  State<MoodCalendarScreen> createState() => _MoodCalendarScreenState();
}

class _MoodCalendarScreenState extends State<MoodCalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  String _keyFor(DateTime d) {
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  List<MoodEntry> _entriesForDate(DateTime d) {
    final key = _keyFor(d);
    final matches = widget.entries.where((item) => item.dateKey == key).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return matches;
  }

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
    final todayKey = _keyFor(now);
    return source.any((e) => e.dateKey == todayKey);
  }

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth =
          DateTime(_focusedMonth.year, _focusedMonth.month + offset, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final year = _focusedMonth.year;
    final month = _focusedMonth.month;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekdayOffset = DateTime(year, month, 1).weekday - 1; // Mon=0
    final totalCells = firstWeekdayOffset + daysInMonth;

    final selectedEntries = _entriesForDate(_selectedDate);
    final latestSelected =
        selectedEntries.isNotEmpty ? selectedEntries.last : null;
    final selectedVisual =
        latestSelected != null ? AppTheme.visualFor(latestSelected.mood) : null;

    final streak = _calculateStreak(widget.entries);
    final hasToday = _hasTodayEntry(widget.entries);

    const monthNames = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    const dayHeaders = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 148),
      children: [
        RuangRasaHeader(
          title: 'Kalender Mood',
          subtitle: 'Lihat riwayat & multi-mood per tanggal',
          streakDays: streak,
          hasTodayEntry: hasToday,
        ),
        const SizedBox(height: 14),
        GlassSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text(
                    '${monthNames[month - 1]} $year',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: dayHeaders
                    .map(
                      (d) => Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.inkSecondary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 0.72,
                ),
                itemCount: totalCells,
                itemBuilder: (context, index) {
                  if (index < firstWeekdayOffset) {
                    return const SizedBox.shrink();
                  }
                  final dayNum = index - firstWeekdayOffset + 1;
                  final cellDate = DateTime(year, month, dayNum);
                  final dayEntries = _entriesForDate(cellDate);
                  final primaryEntry =
                      dayEntries.isNotEmpty ? dayEntries.last : null;
                  final visual = primaryEntry != null
                      ? AppTheme.visualFor(primaryEntry.mood)
                      : null;
                  final isSelected =
                      _keyFor(cellDate) == _keyFor(_selectedDate);

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _selectedDate = cellDate),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: visual != null
                            ? visual.softBgColor
                            : Colors.white.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.inkPrimary
                              : (visual != null
                                  ? visual.accentColor.withValues(alpha: 0.35)
                                  : AppTheme.sagePrimary
                                      .withValues(alpha: 0.16)),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: visual?.accentColor ?? AppTheme.inkPrimary,
                            ),
                          ),
                          if (visual != null)
                            Text(
                              visual.emoji,
                              style: const TextStyle(fontSize: 12, height: 1.1),
                            ),
                          if (dayEntries.length > 1)
                            Container(
                              margin: const EdgeInsets.only(top: 1),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: visual!.accentColor,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${dayEntries.length}x',
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.0,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassSurface(
          padding: const EdgeInsets.all(16),
          tintColor: selectedVisual?.softBgColor.withValues(alpha: 0.55) ??
              Colors.white.withValues(alpha: 0.78),
          borderColor: selectedVisual?.accentColor.withValues(alpha: 0.3) ??
              Colors.white.withValues(alpha: 0.9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      AppTheme.formatIndonesianDate(_selectedDate),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  ),
                  if (selectedEntries.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${selectedEntries.length} catatan mood',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (selectedEntries.isEmpty) ...[
                const Text(
                  'Belum ada jurnal pada tanggal ini.',
                  style: TextStyle(color: AppTheme.inkSecondary, fontSize: 13.5),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => widget.onCreateForDate(_selectedDate),
                  icon: const Icon(Icons.edit_calendar_rounded, size: 18),
                  label: const Text('Isi Jurnal Tanggal Ini'),
                ),
              ] else ...[
                ...selectedEntries.map((entry) {
                  final visual = AppTheme.visualFor(entry.mood);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: visual.accentColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              visual.emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.moodSummaryLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: visual.accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.note,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.tonal(
                            onPressed: () => widget.onOpenDetail(entry),
                            child: const Text('Buka Detail'),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: () => widget.onCreateForDate(_selectedDate),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Tambah Mood Lain di Tanggal Ini'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}