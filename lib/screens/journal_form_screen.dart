import 'dart:math';
import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../services/activity_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/activity_crud_section.dart';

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
  final ActivityStorage _activityStorage = ActivityStorage();
  final Random _random = Random();

  late DateTime _selectedDate;
  late String _selectedMood;
  late int _intensity;
  late List<String> _selectedTags;
  late bool _isFavorite;
  late final TextEditingController _intensityController;
  late final TextEditingController _noteController;
  late final TextEditingController _gratitudeController;
  List<String> _activities = List<String>.from(AppTheme.availableTags);
  String? _activePrompt;

  bool get isEditing =>
      widget.initialEntry != null && widget.initialEntry!.id.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final baseDate = widget.initialEntry?.date ?? DateTime.now();
    _selectedDate = baseDate;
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
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    final loaded = await _activityStorage.loadActivities();
    if (!mounted) return;
    setState(() {
      final merged = <String>{...loaded, ..._selectedTags}.toList();
      _activities = merged;
    });
  }

  Future<void> _handleCreateActivity(String newName) async {
    final updated = <String>{..._activities, newName}.toList();
    await _activityStorage.saveActivities(updated);
    if (!mounted) return;
    setState(() {
      _activities = updated;
      if (!_selectedTags.contains(newName)) {
        _selectedTags.add(newName);
      }
    });
  }

  Future<void> _handleUpdateActivity(String oldName, String newName) async {
    final updated = _activities
        .map((item) => item == oldName ? newName : item)
        .toSet()
        .toList();
    await _activityStorage.saveActivities(updated);
    if (!mounted) return;
    setState(() {
      _activities = updated;
      _selectedTags = _selectedTags
          .map((tag) => tag == oldName ? newName : tag)
          .toSet()
          .toList();
    });
  }

  Future<void> _handleDeleteActivity(String targetName) async {
    final updated = _activities.where((item) => item != targetName).toList();
    await _activityStorage.saveActivities(updated);
    if (!mounted) return;
    setState(() {
      _activities = updated;
      _selectedTags.remove(targetName);
    });
  }

  @override
  void dispose() {
    _intensityController.dispose();
    _noteController.dispose();
    _gratitudeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final now = DateTime.now();
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          now.hour,
          now.minute,
          now.second,
        );
      });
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
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final parsedIntensity =
        int.tryParse(_intensityController.text.trim()) ?? _intensity;

    final now = DateTime.now();
    final entryDate = isEditing
        ? widget.initialEntry!.date
        : DateTime(
            _selectedDate.year,
            _selectedDate.month,
            _selectedDate.day,
            now.hour,
            now.minute,
            now.second,
          );

    final entry = MoodEntry(
      id: isEditing
          ? widget.initialEntry!.id
          : DateTime.now().microsecondsSinceEpoch.toString(),
      date: entryDate,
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
    final intensityText = AppTheme.intensityLabel(
      _intensity,
      mood: _selectedMood,
    );
    final sameDayCount = widget.existingEntries
        .where(
          (e) =>
              e.dateKey ==
              '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
        )
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Ubah Jurnal' : 'Tambah Mood',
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
                  : AppTheme.inkSecondary,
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
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.sagePrimary.withValues(alpha: 0.28),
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
            if (!isEditing && sameDayCount > 0) ...[
              const SizedBox(height: 6),
              Text(
                'Sudah ada $sameDayCount catatan mood di tanggal ini—kamu tetap bisa menambah mood lain.',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.inkSecondary,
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
                      color: selected
                          ? visual.softBgColor
                          : Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? visual.accentColor
                            : AppTheme.sagePrimary.withValues(alpha: 0.2),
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
                                : AppTheme.inkPrimary,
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
                  'Tingkat Rasa Mood',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                Text(
                  intensityText,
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
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.sagePrimary.withValues(alpha: 0.22),
                ),
              ),
              child: Column(
                children: [
                  Slider(
                    value: _intensity.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: activeVisual.accentColor,
                    label: intensityText,
                    onChanged: (val) => _updateIntensity(val.round()),
                  ),
                  TextFormField(
                    controller: _intensityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Tingkat (1 - 5 · $intensityText)',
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
                        return 'Tingkat rasa wajib diisi (1 - 5).';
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
            ActivityCrudSection(
              activities: _activities,
              selectedActivities: _selectedTags,
              accentColor: activeVisual.accentColor,
              softBgColor: activeVisual.softBgColor,
              onToggleSelect: (tag) {
                setState(() {
                  if (_selectedTags.contains(tag)) {
                    _selectedTags.remove(tag);
                  } else {
                    _selectedTags.add(tag);
                  }
                });
              },
              onCreate: _handleCreateActivity,
              onUpdate: _handleUpdateActivity,
              onDelete: _handleDeleteActivity,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Curhatan / Cerita Singkat',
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
                hintText: 'Tulis curhatan spesifik untuk mood ini...',
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.85),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Curhatan tidak boleh kosong.';
                }
                if (value.trim().length < 3) {
                  return 'Curhatan minimal 3 karakter.';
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
                fillColor: Colors.white.withValues(alpha: 0.85),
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
              child: Text(isEditing ? 'Simpan Perubahan' : 'Simpan Mood'),
            ),
          ],
        ),
      ),
    );
  }
}