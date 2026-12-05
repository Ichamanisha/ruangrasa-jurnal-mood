import 'dart:ui';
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
      title: 'RuangRasa',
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
    final now = DateTime.now();
    final prefilled = initialDate != null
        ? MoodEntry(
            id: '',
            date: DateTime(
              initialDate.year,
              initialDate.month,
              initialDate.day,
              now.hour,
              now.minute,
              now.second,
            ),
            mood: 'Senang',
            note: '',
          )
        : null;

    final result = await Navigator.push<MoodEntry>(
      context,
      MaterialPageRoute(
        builder: (_) => JournalFormScreen(
          existingEntries: _entries,
          initialEntry: prefilled,
        ),
      ),
    );

    if (result != null) {
      await _storage.saveEntries([..._entries, result]);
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

  Widget _buildGlassAddButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openCreateForm(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.sagePrimary.withValues(alpha: 0.72),
                    const Color(0xFF42A883).withValues(alpha: 0.62),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.72),
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.sagePrimary.withValues(alpha: 0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'Tambah Mood',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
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
      extendBody: true,
      floatingActionButton: _currentIndex == 0 ? _buildGlassAddButton() : null,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFEAF7F0),
              Color(0xFFF7F9F6),
              Color(0xFFF1ECFC),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : pages[_currentIndex],
        ),
      ),
      bottomNavigationBar: GlassSurface(
        padding: EdgeInsets.zero,
        borderRadius: 0,
        tintColor: Colors.white.withValues(alpha: 0.84),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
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
      ),
    );
  }
}