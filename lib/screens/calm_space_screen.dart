import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/mood_entry.dart';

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

class _CalmSpaceScreenState extends State<CalmSpaceScreen> {
  Timer? _timer;
  bool _isRunning = false;
  int _phaseIndex = 0; // 0: Tarik (4s), 1: Tahan (7s), 2: Hembuskan (8s)
  int _secondsLeft = 4;

  static const _phases = [
    ('Tarik Napas', 4, Color(0xFF4F46E5)),
    ('Tahan Napas', 7, Color(0xFF0D9488)),
    ('Hembuskan Perlahan', 8, Color(0xFF7C3AED)),
  ];

  static const _affirmations = [
    'Perasaanmu valid. Kamu nggak harus menyelesaikan semuanya dalam satu hari.',
    'Satu langkah kecil yang tenang jauh lebih berharga daripada memaksakan diri sampai tumbang.',
    'Hari yang berat tidak menghapus semua progres yang sudah kamu bangun.',
  ];

  int _affirmationIndex = 0;
  final Map<String, bool> _selfCareChecks = {
    'Minum air putih yang cukup': false,
    'Jauhkan layar HP/laptop 10 menit': false,
    'Tarik napas dalam & lepaskan bahu': false,
    'Dengarkan musik favorit penenang pikiran': false,
  };

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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

  Future<void> _copyJsonBackup() async {
    final jsonText = jsonEncode(widget.entries.map((e) => e.toJson()).toList());
    await Clipboard.setData(ClipboardData(text: jsonText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup JSON disalin ke clipboard.')),
    );
  }

  Future<void> _showRestoreDialog() async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Data JSON'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Tempelkan data JSON hasil backup di sini...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final decoded = jsonDecode(controller.text.trim()) as List<dynamic>;
      final parsed = decoded
          .map((e) => MoodEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      await widget.onRestoreEntries(parsed);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil me-restore ${parsed.length} jurnal.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format JSON tidak valid.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final phase = _phases[_phaseIndex];
    final circleScale = !_isRunning
        ? 0.85
        : (_phaseIndex == 0
            ? 1.08
            : (_phaseIndex == 1 ? 1.08 : 0.82));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              const Text(
                'Pernapasan Tenang (4 - 7 - 8)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
                    color: phase.$3.withValues(alpha: 0.14),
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
                          fontWeight: FontWeight.w600,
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
                icon: Icon(_isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded),
                label: Text(_isRunning ? 'Hentikan Sesi' : 'Mulai Napas Tenang'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Afirmasi Hari Ini',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  IconButton(
                    tooltip: 'Ganti afirmasi',
                    onPressed: () => setState(() {
                      _affirmationIndex =
                          (_affirmationIndex + 1) % _affirmations.length;
                    }),
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                  ),
                ],
              ),
              Text(
                '"${_affirmations[_affirmationIndex]}"',
                style: const TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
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
                'Self-Care Checklist',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              ..._selfCareChecks.entries.map(
                (entry) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: entry.value,
                  title: Text(
                    entry.key,
                    style: const TextStyle(fontSize: 13.5),
                  ),
                  onChanged: (val) => setState(() {
                    _selfCareChecks[entry.key] = val ?? false;
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _copyJsonBackup,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Backup JSON'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _showRestoreDialog,
                icon: const Icon(Icons.restore_rounded, size: 18),
                label: const Text('Restore JSON'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}