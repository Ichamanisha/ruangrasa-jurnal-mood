import 'dart:math';
import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../theme/app_theme.dart';

class JournalListScreen extends StatefulWidget {
  final List<MoodEntry>? entries;
  final bool showAppBar;
  final VoidCallback? onCreatePressed;
  final Future<void> Function(MoodEntry entry)? onOpenDetail;

  const JournalListScreen({
    super.key,
    this.entries,
    this.showAppBar = false,
    this.onCreatePressed,
    this.onOpenDetail,
  });

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedMoodFilter = 'Semua';
  String? _selectedTagFilter;
  bool _onlyFavorites = false;
  String _query = '';
  int _memorySeed = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _calculateStreak(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;
    final dates = entries.map((e) => e.normalizedDate).toSet();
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

  bool _hasTodayEntry(List<MoodEntry> entries) {
    final now = DateTime.now();
    final todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return entries.any((e) => e.dateKey == todayKey);
  }

  List<MoodEntry> _filteredEntries(List<MoodEntry> source) {
    return source.where((entry) {
      if (_selectedMoodFilter != 'Semua' && entry.mood != _selectedMoodFilter) {
        return false;
      }
      if (_selectedTagFilter != null &&
          !entry.tags.contains(_selectedTagFilter)) {
        return false;
      }
      if (_onlyFavorites && !entry.isFavorite) {
        return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final matchNote = entry.note.toLowerCase().contains(q);
        final matchMood = entry.mood.toLowerCase().contains(q);
        final matchGratitude = entry.gratitude.toLowerCase().contains(q);
        final matchTags = entry.tags.any((t) => t.toLowerCase().contains(q));
        if (!matchNote && !matchMood && !matchGratitude && !matchTags) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final allEntries = widget.entries ?? const <MoodEntry>[];
    final filtered = _filteredEntries(allEntries);
    final streak = _calculateStreak(allEntries);
    final hasToday = _hasTodayEntry(allEntries);

    MoodEntry? memoryEntry;
    if (allEntries.length >= 2) {
      final idx = Random(_memorySeed).nextInt(allEntries.length);
      memoryEntry = allEntries[idx];
    }

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Jurnal Mood Harian',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19),
                  ),
                  Text(
                    'RuangRasa',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : null,
      body: allEntries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Text('🌤️', style: TextStyle(fontSize: 36)),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Belum ada data',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Mulai catat suasana hati dan cerita singkatmu di RuangRasa.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF6B7280)),
                    ),
                    if (widget.onCreatePressed != null) ...[
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: widget.onCreatePressed,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Tulis Jurnal Pertama'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            const Text('🔥', style: TextStyle(fontSize: 22)),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$streak Hari Beruntun',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  hasToday
                                      ? 'Hari ini sudah tercatat'
                                      : 'Belum isi jurnal hari ini',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: hasToday
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (memoryEntry != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppTheme.visualFor(memoryEntry.mood).emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: widget.onOpenDetail == null
                                ? null
                                : () => widget.onOpenDetail!(memoryEntry!),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kilas Balik Kenangan',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF4338CA),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${AppTheme.formatIndonesianDate(memoryEntry.normalizedDate)} · ${memoryEntry.note}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Acak kenangan lain',
                          icon: const Icon(Icons.shuffle_rounded, size: 18),
                          onPressed: () => setState(() => _memorySeed++),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari cerita, rasa syukur, atau tag...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                  ),
                  onChanged: (val) => setState(() => _query = val.trim()),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Semua'),
                        selected: _selectedMoodFilter == 'Semua',
                        onSelected: (_) =>
                            setState(() => _selectedMoodFilter = 'Semua'),
                      ),
                      const SizedBox(width: 8),
                      ...AppTheme.moods.map((m) {
                        final visual = AppTheme.visualFor(m);
                        final selected = _selectedMoodFilter == m;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text('${visual.emoji} ${visual.label}'),
                            selected: selected,
                            selectedColor: visual.softBgColor,
                            onSelected: (_) => setState(() {
                              _selectedMoodFilter = selected ? 'Semua' : m;
                            }),
                          ),
                        );
                      }),
                      FilterChip(
                        label: const Text('⭐ Favorit'),
                        selected: _onlyFavorites,
                        onSelected: (v) => setState(() => _onlyFavorites = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: AppTheme.availableTags.map((tag) {
                      final selected = _selectedTagFilter == tag;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(tag, style: const TextStyle(fontSize: 12)),
                          selected: selected,
                          onSelected: (_) => setState(() {
                            _selectedTagFilter = selected ? null : tag;
                          }),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'Tidak ada jurnal yang cocok dengan filter.',
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final visual = AppTheme.visualFor(item.mood);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: widget.onOpenDetail == null
                              ? null
                              : () => widget.onOpenDetail!(item),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: visual.softBgColor.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: visual.accentColor
                                    .withValues(alpha: 0.28),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: visual.softBgColor,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    visual.emoji,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: visual.accentColor
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                ),
                                                child: Text(
                                                  '${visual.label} · ${item.intensity}/5',
                                                  style: TextStyle(
                                                    color: visual.accentColor,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 11.5,
                                                  ),
                                                ),
                                              ),
                                              if (item.isFavorite) ...[
                                                const SizedBox(width: 6),
                                                const Icon(
                                                  Icons.star_rounded,
                                                  size: 16,
                                                  color: Color(0xFFF59E0B),
                                                ),
                                              ],
                                            ],
                                          ),
                                          Text(
                                            AppTheme.formatIndonesianDate(
                                              item.normalizedDate,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: Color(0xFF4B5563),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.note,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.45,
                                          color: Color(0xFF1F2937),
                                        ),
                                      ),
                                      if (item.tags.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: item.tags
                                              .map(
                                                (t) => Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withValues(alpha: 0.75),
                                                    borderRadius:
                                                        BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    '#$t',
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Color(0xFF374151),
                                                    ),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
    );
  }
}