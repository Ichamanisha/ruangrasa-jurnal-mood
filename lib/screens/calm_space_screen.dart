import 'dart:async';
import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../services/self_care_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/ruang_rasa_header.dart';

class CalmSpaceScreen extends StatefulWidget {
  final List<MoodEntry> entries;
  final Future<void> Function(List<MoodEntry> restoredEntries) onRestoreEntries;

  const CalmSpaceScreen({
    super.key,
    required this.entries,
    required this.onRestoreEntries,
  });

  @override
  State<CalmSpaceScreen> createState() => _CalmSpaceScreenState();
}

class _CalmSpaceScreenState extends State<CalmSpaceScreen>
    with WidgetsBindingObserver {
  final SelfCareStorage _selfCareStorage = SelfCareStorage();

  Timer? _timer;
  bool _isRunning = false;
  int _phaseIndex = 0; // 0: Tarik (4s), 1: Tahan (7s), 2: Hembuskan (8s)
  int _secondsLeft = 4;

  static const _phases = [
    ('Tarik Napas', 4, AppTheme.sagePrimary),
    ('Tahan Napas', 7, AppTheme.skyAccent),
    ('Hembuskan Perlahan', 8, AppTheme.lavenderAccent),
  ];

  List<String> _selfCareItems = List<String>.from(SelfCareStorage.defaultItems);
  Set<String> _checkedToday = <String>{};
  bool _isLoadingSelfCare = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSelfCareState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshDailyChecksIfNeeded();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadSelfCareState() async {
    final items = await _selfCareStorage.loadItems();
    final checked = await _selfCareStorage.loadCheckedForToday();
    if (!mounted) return;
    setState(() {
      _selfCareItems = items;
      _checkedToday = checked.where((item) => items.contains(item)).toSet();
      _isLoadingSelfCare = false;
    });
  }

  Future<void> _refreshDailyChecksIfNeeded() async {
    final checked = await _selfCareStorage.loadCheckedForToday();
    if (!mounted) return;
    setState(() {
      _checkedToday =
          checked.where((item) => _selfCareItems.contains(item)).toSet();
    });
  }

  Future<void> _toggleCheck(String item, bool isChecked) async {
    final nextChecked = Set<String>.from(_checkedToday);
    if (isChecked) {
      nextChecked.add(item);
    } else {
      nextChecked.remove(item);
    }
    setState(() => _checkedToday = nextChecked);
    await _selfCareStorage.saveCheckedForToday(nextChecked);
  }

  Future<void> _addSelfCareItem() async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Item Self-Care'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Contoh: Jalan santai 10 menit / Seduh teh hangat...',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (val) => Navigator.pop(ctx, val.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (title == null || title.isEmpty) return;

    final updated = <String>{..._selfCareItems, title}.toList();
    await _selfCareStorage.saveItems(updated);
    if (!mounted) return;
    setState(() => _selfCareItems = updated);
  }

  Future<void> _editSelfCareItem(String oldTitle) async {
    final controller = TextEditingController(text: oldTitle);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Item Self-Care'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onSubmitted: (val) => Navigator.pop(ctx, val.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (newTitle == null || newTitle.isEmpty || newTitle == oldTitle) return;

    final wasChecked = _checkedToday.contains(oldTitle);
    final updatedItems = _selfCareItems
        .map((item) => item == oldTitle ? newTitle : item)
        .toSet()
        .toList();

    final updatedChecked = Set<String>.from(_checkedToday)..remove(oldTitle);
    if (wasChecked) {
      updatedChecked.add(newTitle);
    }

    await _selfCareStorage.saveItems(updatedItems);
    await _selfCareStorage.saveCheckedForToday(updatedChecked);
    if (!mounted) return;
    setState(() {
      _selfCareItems = updatedItems;
      _checkedToday = updatedChecked;
    });
  }

  Future<void> _deleteSelfCareItem(String item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Item Self-Care?'),
        content: Text('Hapus "$item" dari daftar self-care harian?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC85A53),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final updatedItems = _selfCareItems.where((e) => e != item).toList();
    final updatedChecked = Set<String>.from(_checkedToday)..remove(item);

    await _selfCareStorage.saveItems(updatedItems);
    await _selfCareStorage.saveCheckedForToday(updatedChecked);
    if (!mounted) return;
    setState(() {
      _selfCareItems = updatedItems;
      _checkedToday = updatedChecked;
    });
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

  void _toggleBreathing() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() {
      _isRunning = true;
      _phaseIndex = 0;
      _secondsLeft = _phases[0].$2;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
        } else {
          _phaseIndex = (_phaseIndex + 1) % _phases.length;
          _secondsLeft = _phases[_phaseIndex].$2;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final phase = _phases[_phaseIndex];
    final streak = _calculateStreak(widget.entries);
    final hasToday = _hasTodayEntry(widget.entries);
    final circleScale = !_isRunning
        ? 0.85
        : (_phaseIndex == 0
            ? 1.08
            : (_phaseIndex == 1 ? 1.08 : 0.82));

    final completedCount =
        _selfCareItems.where((item) => _checkedToday.contains(item)).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 148),
      children: [
        RuangRasaHeader(
          title: 'Ruang Tenang',
          subtitle: 'Jeda sejenak, atur napas, dan rawat diri',
          streakDays: streak,
          hasTodayEntry: hasToday,
        ),
        const SizedBox(height: 14),
        GlassSurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'Pernapasan Tenang (4 - 7 - 8)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 18),
              AnimatedScale(
                scale: circleScale,
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeInOut,
                child: Container(
                  width: 148,
                  height: 148,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: phase.$3.withValues(alpha: 0.16),
                    border: Border.all(color: phase.$3, width: 3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$_secondsLeft dtk',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: phase.$3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isRunning ? phase.$1 : 'Siap Mulai',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: phase.$3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _toggleBreathing,
                icon: Icon(
                  _isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(_isRunning ? 'Hentikan Sesi' : 'Mulai Napas Tenang'),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Self-Care Checklist',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tercapai hari ini: $completedCount/${_selfCareItems.length} · Otomatis tersimpan per hari',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Tambah item self-care',
                    onPressed: _addSelfCareItem,
                    icon: const Icon(Icons.add_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_isLoadingSelfCare)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_selfCareItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'Belum ada item self-care. Tekan + untuk menambah.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ),
                )
              else
                ..._selfCareItems.map((item) {
                  final checked = _checkedToday.contains(item);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: checked,
                            activeColor: AppTheme.sagePrimary,
                            title: Text(
                              item,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: checked
                                    ? AppTheme.inkSecondary
                                    : AppTheme.inkPrimary,
                                decoration: checked
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            onChanged: (val) =>
                                _toggleCheck(item, val ?? false),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Ubah item',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _editSelfCareItem(item),
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus item',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _deleteSelfCareItem(item),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: Color(0xFFC85A53),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}