import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final VoidCallback? onJumpToCalmSpace;

  const JournalDetailScreen({
    super.key,
    required this.entry,
    required this.existingEntries,
    this.onJumpToCalmSpace,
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

  Future<void> _copySummary(BuildContext context) async {
    final visual = AppTheme.visualFor(entry.mood);
    final buffer = StringBuffer()
      ..writeln(
        '${visual.emoji} ${visual.label} (${entry.intensity}/5) — ${AppTheme.formatIndonesianDate(entry.normalizedDate)}',
      )
      ..writeln(entry.note);
    if (entry.gratitude.isNotEmpty) {
      buffer.writeln('Syukur: ${entry.gratitude}');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ringkasan jurnal disalin ke clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visual = AppTheme.visualFor(entry.mood);
    final needsComfort = entry.mood == 'Sedih' || entry.mood == 'Marah';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Jurnal',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Salin Ringkasan',
            icon: const Icon(Icons.copy_rounded),
            onPressed: () => _copySummary(context),
          ),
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
                      Row(
                        children: [
                          Text(
                            visual.label,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: visual.accentColor,
                            ),
                          ),
                          if (entry.isFavorite) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFF59E0B),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${AppTheme.formatIndonesianDate(entry.normalizedDate)} · Intensitas ${entry.intensity}/5 (${AppTheme.intensityLabel(entry.intensity)})',
                        style: const TextStyle(
                          color: Color(0xFF374151),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: entry.tags
                  .map(
                    (t) => Chip(
                      label: Text('#$t'),
                      backgroundColor: Colors.white,
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 14),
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
          if (entry.gratitude.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hal yang Disyukuri',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF047857),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    entry.gratitude,
                    style: const TextStyle(height: 1.5, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
          if (needsComfort && onJumpToCalmSpace != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Butuh Jeda Tenang?',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Coba latihan pernapasan 4-7-8 atau afirmasi singkat di Ruang Tenang.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF374151)),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.tonal(
                    onPressed: () {
                      Navigator.pop(context);
                      onJumpToCalmSpace!();
                    },
                    child: const Text('Buka Ruang Tenang'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}