import 'dart:math';
import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../services/mood_storage.dart';
import '../theme/app_theme.dart';

class JournalFormScreen extends StatefulWidget {
  final List<MoodEntry> existingEntries;
  final MoodEntry? initialEntry;

  const JournalFormScreen({
    super.key,
    required this.existingEntries,
    this.initialEntry,
  });

  @override
  State<JournalFormScreen> createState() => _JournalFormScreenState();
}

class _JournalFormScreenState extends State<JournalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final MoodStorage _storage = MoodStorage();
  final Random _random = Random();

  late DateTime _selectedDate;
  late String _selectedMood;
  late int _intensity;
  late List<String> _selectedTags;
  late bool _isFavorite;
  late final TextEditingController _intensityController;
  late final TextEditingController _noteController;
  late final TextEditingController _gratitudeController;
  String? _dateErrorText;
  String? _activePrompt;

  bool get isEditing => widget.initialEntry != null;

  @override
  void initState() {
    super.initState();
    final baseDate = widget.initialEntry?.normalizedDate ?? DateTime.now();
    _selectedDate = DateTime(baseDate.year, baseDate.month, baseDate.day);
    _selectedMood = widget.initialEntry?.mood ?? 'Senang';
    _intensity = widget.initialEntry?.intensity ?? 3;
    _selectedTags = List<String>.from(widget.initialEntry?.tags ?? []);
    _isFavorite = widget.initialEntry?.isFavorite ?? false;

    _intensityController = TextEditingController(text: _intensity.toString());
    _noteController = TextEditingController(
      text: widget.initialEntry?.note ?? '',
    );
    _gratitudeController = TextEditingController(
      text: widget.initialEntry?.gratitude ?? '',
    );
    _validateDateDuplicate();
  }

  @override
  void dispose() {
    _intensityController.dispose();
    _noteController.dispose();
    _gratitudeController.dispose();
    super.dispose();
  }

  void _validateDateDuplicate() {
    final duplicate = _storage.isDuplicateDate(
      widget.existingEntries,
      _selectedDate,
      ignoreId: widget.initialEntry?.id,
    );
    setState(() {
      _dateErrorText = duplicate
          ? 'Tanggal ini sudah punya jurnal. Satu tanggal hanya boleh punya satu jurnal.'
          : null;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
      _validateDateDuplicate();
    }
  }

  void _updateIntensity(int value) {
    final clamped = value.clamp(1, 5);
    setState(() {
      _intensity = clamped;
      _intensityController.text = clamped.toString();
    });
  }

  void _generatePrompt() {
    final prompts = AppTheme.moodPrompts[_selectedMood] ??
        AppTheme.moodPrompts['Biasa']!;
    setState(() {
      _activePrompt = prompts[_random.nextInt(prompts.length)];
    });
  }

  void _saveForm() {
    _validateDateDuplicate();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _dateErrorText != null) return;

    final parsedIntensity =
        int.tryParse(_intensityController.text.trim()) ?? _intensity;

    final entry = MoodEntry(
      id: widget.initialEntry?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      date: _selectedDate,
      mood: _selectedMood,
      note: _noteController.text.trim(),
      intensity: parsedIntensity.clamp(1, 5),
      tags: List<String>.from(_selectedTags),
      gratitude: _gratitudeController.text.trim(),
      isFavorite: _isFavorite,
    );

    Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    final activeVisual = AppTheme.visualFor(_selectedMood);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Ubah Jurnal' : 'Tambah Jurnal',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Tandai Favorit',
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
            icon: Icon(
              _isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
              color: _isFavorite
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Tanggal Jurnal',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _dateErrorText != null
                        ? const Color(0xFFDC2626)
                        : const Color(0xFFD1D5DB),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppTheme.formatIndonesianDate(_selectedDate)),
                    const Icon(Icons.calendar_today_rounded, size: 18),
                  ],
                ),
              ),
            ),
            if (_dateErrorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _dateErrorText!,
                style: const TextStyle(
                  color: Color(0xFFDC2626),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 20),
            const Text(
              'Pilih Mood',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.7,
              children: AppTheme.moods.map((mood) {
                final visual = AppTheme.visualFor(mood);
                final selected = _selectedMood == mood;
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selectedMood = mood),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: selected ? visual.softBgColor : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? visual.accentColor
                            : const Color(0xFFE5E7EB),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          visual.emoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          visual.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? visual.accentColor
                                : const Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Intensitas Mood (1 - 5)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                Text(
                  AppTheme.intensityLabel(_intensity),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: activeVisual.accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  Slider(
                    value: _intensity.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: activeVisual.accentColor,
                    label: '$_intensity',
                    onChanged: (val) => _updateIntensity(val.round()),
                  ),
                  TextFormField(
                    controller: _intensityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Skor Angka (1 sampai 5)',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (val) {
                      final n = int.tryParse(val.trim());
                      if (n != null && n >= 1 && n <= 5) {
                        setState(() => _intensity = n);
                      }
                    },
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Skor intensitas wajib diisi (1 - 5).';
                      }
                      final num = int.tryParse(trimmed);
                      if (num == null || num < 1 || num > 5) {
                        return 'Masukkan angka valid antara 1 sampai 5.';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Aktivitas & Konteks Hari Ini',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppTheme.availableTags.map((tag) {
                final selected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: selected,
                  selectedColor: activeVisual.softBgColor,
                  checkmarkColor: activeVisual.accentColor,
                  labelStyle: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? activeVisual.accentColor
                        : const Color(0xFF374151),
                  ),
                  onSelected: (checked) {
                    setState(() {
                      if (checked) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Cerita Singkat / Catatan',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                TextButton.icon(
                  onPressed: _generatePrompt,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                  label: const Text('Ide Prompt'),
                ),
              ],
            ),
            if (_activePrompt != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: activeVisual.softBgColor.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: activeVisual.accentColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        _activePrompt!,
                        style: TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: activeVisual.accentColor,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Pakai prompt ini',
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      onPressed: () {
                        final current = _noteController.text.trim();
                        final next = current.isEmpty
                            ? '$_activePrompt\n'
                            : '$current\n$_activePrompt\n';
                        _noteController.text = next;
                        _noteController.selection = TextSelection.fromPosition(
                          TextPosition(offset: _noteController.text.length),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
            TextFormField(
              controller: _noteController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Tulis ceritamu hari ini...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Catatan tidak boleh kosong.';
                }
                if (value.trim().length < 3) {
                  return 'Catatan minimal 3 karakter.';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'Hal Kecil yang Disyukuri (Opsional)',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _gratitudeController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Contoh: masih sempat istirahat dan ngobrol santai...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saveForm,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(isEditing ? 'Simpan Perubahan' : 'Simpan Jurnal'),
            ),
          ],
        ),
      ),
    );
  }
}