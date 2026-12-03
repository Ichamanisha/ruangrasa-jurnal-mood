import 'package:flutter/material.dart';
import 'models/mood_entry.dart';
import 'screens/calm_space_screen.dart';
import 'screens/journal_detail_screen.dart';
import 'screens/journal_form_screen.dart';
import 'screens/journal_list_screen.dart';
import 'screens/mood_calendar_screen.dart';
import 'screens/mood_stats_screen.dart';
import 'services/mood_storage.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RuangRasaApp());
}

class RuangRasaApp extends StatelessWidget {
  const RuangRasaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jurnal Mood Harian',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RuangRasaHomeShell(),
    );
  }
}

class RuangRasaHomeShell extends StatefulWidget {
  const RuangRasaHomeShell({super.key});

  @override
  State<RuangRasaHomeShell> createState() => _RuangRasaHomeShellState();
}

class _RuangRasaHomeShellState extends State<RuangRasaHomeShell> {
  final MoodStorage _storage = MoodStorage();
  List<MoodEntry> _entries = [];
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    final loaded = await _storage.loadEntries();
    if (!mounted) return;
    setState(() {
      _entries = loaded;
      _isLoading = false;
    });
  }

  Future<void> _openCreateForm({DateTime? initialDate}) async {
    final draft = initialDate != null
        ? MoodEntry(
            id: '',
            date: initialDate,
            mood: 'Senang',
            note: '',
          )
        : null;

    final result = await Navigator.push<MoodEntry>(
      context,
      MaterialPageRoute(
        builder: (_) => JournalFormScreen(
          existingEntries: _entries,
          initialEntry: draft == null ? null : null,
        ),
      ),
    );

    if (result != null) {
      final finalEntry = initialDate != null
          ? result.copyWith(date: initialDate)
          : result;
      await _storage.saveEntries([..._entries, finalEntry]);
      await _loadEntries();
    }
  }

  Future<void> _openDetail(MoodEntry entry) async {
    final action = await Navigator.push<DetailResult>(
      context,
      MaterialPageRoute(
        builder: (_) => JournalDetailScreen(
          entry: entry,
          existingEntries: _entries,
          onJumpToCalmSpace: () => setState(() => _currentIndex = 3),
        ),
      ),
    );

    if (action == null) return;

    if (action.deleted) {
      final updated = _entries.where((e) => e.id != entry.id).toList();
      await _storage.saveEntries(updated);
      await _loadEntries();
    } else if (action.updatedEntry != null) {
      final updated = _entries
          .map((e) => e.id == entry.id ? action.updatedEntry! : e)
          .toList();
      await _storage.saveEntries(updated);
      await _loadEntries();
    }
  }

  Future<void> _handleRestore(List<MoodEntry> restored) async {
    await _storage.saveEntries(restored);
    await _loadEntries();
    if (mounted) setState(() => _currentIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      JournalListScreen(
        entries: _entries,
        onCreatePressed: () => _openCreateForm(),
        onOpenDetail: _openDetail,
      ),
      MoodCalendarScreen(
        entries: _entries,
        onOpenDetail: _openDetail,
        onCreateForDate: (date) => _openCreateForm(initialDate: date),
      ),
      MoodStatsScreen(entries: _entries),
      CalmSpaceScreen(
        entries: _entries,
        onRestoreEntries: _handleRestore,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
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
      ),
      floatingActionButton: _currentIndex < 2
          ? FloatingActionButton.extended(
              onPressed: () => _openCreateForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tulis Jurnal'),
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book_rounded),
            label: 'Jurnal',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Kalender',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Statistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa_rounded),
            label: 'Ruang Tenang',
          ),
        ],
      ),
    );
  }
}