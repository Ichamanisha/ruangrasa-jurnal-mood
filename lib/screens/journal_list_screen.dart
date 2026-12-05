import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../services/activity_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/ruang_rasa_header.dart';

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
  final ActivityStorage _activityStorage = ActivityStorage();
  String _selectedMoodFilter = 'Semua';
  String? _selectedTagFilter;
  bool _onlyFavorites = false;
  bool _onlyLast7Days = true;
  String _query = '';
  int _memorySeed = 0;
  List<String> _activities = List<String>.from(AppTheme.availableTags);

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  @override
  void didUpdateWidget(covariant JournalListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entries != widget.entries) {
      _loadActivities();
    }
  }

  Future<void> _loadActivities() async {
    final loaded = await _activityStorage.loadActivities();
    if (!mounted) return;
    setState(() {
      _activities = loaded;
      if (_selectedTagFilter != null &&
          !_activities.contains(_selectedTagFilter)) {
        _selectedTagFilter = null;
      }
    });
  }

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
    final now = DateTime.now();
    final start7Days =
        DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));

    return source.where((entry) {
      if (_onlyLast7Days && entry.normalizedDate.isBefore(start7Days)) {
        return false;
      }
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

  Widget _buildPinnedFilterPanel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.56),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.78),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1F3A32).withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 42,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari cerita, rasa syukur, atau tag...',
                      hintStyle: const TextStyle(fontSize: 12.5),
                      prefixIcon: const Icon(Icons.search_rounded, size: 19),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.62),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: AppTheme.sagePrimary.withValues(alpha: 0.2),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: AppTheme.sagePrimary.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                    onChanged: (val) => setState(() => _query = val.trim()),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      FilterChip(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        label: const Text(
                          '🗓️ 7 Hari Terakhir',
                          style: TextStyle(fontSize: 11.5),
                        ),
                        selected: _onlyLast7Days,
                        selectedColor: AppTheme.mintSoft,
                        checkmarkColor: AppTheme.sagePrimary,
                        onSelected: (v) => setState(() => _onlyLast7Days = v),
                      ),
                      const SizedBox(width: 6),
                      FilterChip(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        label:
                            const Text('Semua', style: TextStyle(fontSize: 11.5)),
                        selected: _selectedMoodFilter == 'Semua',
                        onSelected: (_) =>
                            setState(() => _selectedMoodFilter = 'Semua'),
                      ),
                      const SizedBox(width: 6),
                      ...AppTheme.moods.map((m) {
                        final visual = AppTheme.visualFor(m);
                        final selected = _selectedMoodFilter == m;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              '${visual.emoji} ${visual.label}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            selected: selected,
                            selectedColor: visual.softBgColor,
                            onSelected: (_) => setState(() {
                              _selectedMoodFilter = selected ? 'Semua' : m;
                            }),
                          ),
                        );
                      }),
                      FilterChip(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        label: const Text(
                          '⭐ Favorit',
                          style: TextStyle(fontSize: 11.5),
                        ),
                        selected: _onlyFavorites,
                        onSelected: (v) => setState(() => _onlyFavorites = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _activities.map((tag) {
                      final selected = _selectedTagFilter == tag;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          label: Text(tag, style: const TextStyle(fontSize: 11.5)),
                          selected: selected,
                          selectedColor: AppTheme.mintSoft,
                          onSelected: (_) => setState(() {
                            _selectedTagFilter = selected ? null : tag;
                          }),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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

    if (allEntries.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 148),
          children: [
            RuangRasaHeader(
              title: 'Jurnal Mood Harian RuangRasa',
              subtitle: 'Catat setiap rasa & cerita kecilmu hari ini',
              streakDays: streak,
              hasTodayEntry: hasToday,
            ),
            const SizedBox(height: 24),
            GlassSurface(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.mintSoft.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('🌤️', style: TextStyle(fontSize: 34)),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Belum ada catatan mood',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Mulai tulis mood pertamamu hari ini—bisa tambah beberapa mood sesuai perubahan harimu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.inkSecondary,
                    ),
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
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  RuangRasaHeader(
                    title: 'Jurnal Mood Harian RuangRasa',
                    subtitle: 'Menampilkan catatan 7 hari terakhir',
                    streakDays: streak,
                    hasTodayEntry: hasToday,
                  ),
                  if (memoryEntry != null) ...[
                    const SizedBox(height: 12),
                    GlassSurface(
                      padding: const EdgeInsets.all(14),
                      tintColor: AppTheme.lavenderAccent.withValues(alpha: 0.16),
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
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF5A4896),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${AppTheme.formatIndonesianDate(memoryEntry.normalizedDate)} · ${memoryEntry.note}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppTheme.inkPrimary,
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
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyFilterHeaderDelegate(
              minHeight: 162,
              maxHeight: 162,
              child: _buildPinnedFilterPanel(),
            ),
          ),
          if (filtered.isEmpty)
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 28, 16, 148),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: Text(
                    'Tidak ada jurnal yang cocok dengan filter.',
                    style: TextStyle(color: AppTheme.inkSecondary),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 148),
              sliver: SliverList.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final visual = AppTheme.visualFor(item.mood);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: widget.onOpenDetail == null
                          ? null
                          : () => widget.onOpenDetail!(item),
                      child: GlassSurface(
                        padding: const EdgeInsets.all(15),
                        borderRadius: 20,
                        tintColor: visual.softBgColor.withValues(alpha: 0.44),
                        borderColor: visual.accentColor.withValues(alpha: 0.25),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                visual.emoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: visual.accentColor
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(999),
                                                ),
                                                child: Text(
                                                  item.moodSummaryLabel,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: visual.accentColor,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 11.5,
                                                  ),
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
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        AppTheme.formatIndonesianDate(
                                          item.normalizedDate,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.inkSecondary,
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
                                      color: AppTheme.inkPrimary,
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
                                                    .withValues(alpha: 0.62),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                '#$t',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: AppTheme.inkPrimary,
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
            ),
        ],
      ),
    );
  }
}

class _StickyFilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _StickyFilterHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(covariant _StickyFilterHeaderDelegate oldDelegate) {
    return oldDelegate.minHeight != minHeight ||
        oldDelegate.maxHeight != maxHeight ||
        oldDelegate.child != child;
  }
}