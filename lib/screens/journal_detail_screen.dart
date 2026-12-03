import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../theme/app_theme.dart';
import 'journal_form_screen.dart';

class DetailResult {
  final MoodEntry? updatedEntry;
  final bool deleted;

  const DetailResult({this.updatedEntry, this.deleted = false});
}

class JournalDetailScreen extends StatelessWidget {
  final MoodEntry entry;
  final List<MoodEntry> existingEntries;

  const JournalDetailScreen({
    super.key,
    required this.entry,
    required this.existingEntries,
  });

  Future<void> _handleEdit(BuildContext context) async {
    final edited = await Navigator.push<MoodEntry>(
      context,
      MaterialPageRoute(
        builder: (_) => JournalFormScreen(
          existingEntries: existingEntries,
          initialEntry: entry,
        ),
      ),
    );
    if (edited != null && context.mounted) {
      Navigator.pop(context, DetailResult(updatedEntry: edited));
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Jurnal?'),
        content: const Text(
          'Jurnal pada tanggal ini akan dihapus permanen. Yakin ingin melanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      Navigator.pop(context, const DetailResult(deleted: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final visual = AppTheme.visualFor(entry.mood);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Jurnal',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Ubah',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _handleEdit(context),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: visual.softBgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text(visual.emoji, style: const TextStyle(fontSize: 40)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visual.label,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: visual.accentColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppTheme.formatIndonesianDate(entry.normalizedDate),
                        style: const TextStyle(color: Color(0xFF374151)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Text(
              entry.note,
              style: const TextStyle(
                fontSize: 15.5,
                height: 1.65,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
        ],
      ),
    );
  }
}