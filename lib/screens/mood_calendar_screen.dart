import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../theme/app_theme.dart';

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

  MoodEntry? _entryForDate(DateTime d) {
    final key = _keyFor(d);
    for (final item in widget.entries) {
      if (item.dateKey == key) return item;
    }
    return null;
  }

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + offset, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final year = _focusedMonth.year;
    final month = _focusedMonth.month;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekdayOffset = DateTime(year, month, 1).weekday - 1; // Mon=0
    final totalCells = firstWeekdayOffset + daysInMonth;

    final selectedEntry = _entryForDate(_selectedDate);
    final selectedVisual =
        selectedEntry != null ? AppTheme.visualFor(selectedEntry.mood) : null;

    const monthNames = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    const dayHeaders = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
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
                      fontWeight: FontWeight.w700,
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
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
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
                  childAspectRatio: 0.9,
                ),
                itemCount: totalCells,
                itemBuilder: (context, index) {
                  if (index < firstWeekdayOffset) {
                    return const SizedBox.shrink();
                  }
                  final dayNum = index - firstWeekdayOffset + 1;
                  final cellDate = DateTime(year, month, dayNum);
                  final entry = _entryForDate(cellDate);
                  final visual =
                      entry != null ? AppTheme.visualFor(entry.mood) : null;
                  final isSelected = _keyFor(cellDate) == _keyFor(_selectedDate);

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _selectedDate = cellDate),
                    child: Container(
                      decoration: BoxDecoration(
                        color: visual != null
                            ? visual.softBgColor
                            : const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF111827)
                              : (visual != null
                                  ? visual.accentColor.withValues(alpha: 0.35)
                                  : const Color(0xFFE5E7EB)),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: visual?.accentColor ??
                                  const Color(0xFF1F2937),
                            ),
                          ),
                          if (visual != null)
                            Text(
                              visual.emoji,
                              style: const TextStyle(fontSize: 14),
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
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selectedVisual?.softBgColor.withValues(alpha: 0.6) ??
                Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selectedVisual?.accentColor.withValues(alpha: 0.3) ??
                  const Color(0xFFE5E7EB),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppTheme.formatIndonesianDate(_selectedDate),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (selectedEntry != null && selectedVisual != null) ...[
                Row(
                  children: [
                    Text(
                      selectedVisual.emoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${selectedVisual.label} · Intensitas ${selectedEntry.intensity}/5',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selectedVisual.accentColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  selectedEntry.note,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, height: 1.45),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: () => widget.onOpenDetail(selectedEntry),
                  child: const Text('Buka Detail Jurnal'),
                ),
              ] else ...[
                const Text(
                  'Belum ada jurnal pada tanggal ini.',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 13.5),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => widget.onCreateForDate(_selectedDate),
                  icon: const Icon(Icons.edit_calendar_rounded, size: 18),
                  label: const Text('Isi Jurnal Tanggal Ini'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}