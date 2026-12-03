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
  late DateTime _selectedDate;
  late String _selectedMood;
  late final TextEditingController _noteController;
  String? _dateErrorText;

  bool get isEditing => widget.initialEntry != null;

  @override
  void initState() {
    super.initState();
    final baseDate = widget.initialEntry?.normalizedDate ?? DateTime.now();
    _selectedDate = DateTime(baseDate.year, baseDate.month, baseDate.day);
    _selectedMood = widget.initialEntry?.mood ?? 'Senang';
    _noteController = TextEditingController(
      text: widget.initialEntry?.note ?? '',
    );
    _validateDateDuplicate();
  }

  @override
  void dispose() {
    _noteController.dispose();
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

  void _saveForm() {
    _validateDateDuplicate();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _dateErrorText != null) return;

    final entry = MoodEntry(
      id: widget.initialEntry?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      date: _selectedDate,
      mood: _selectedMood,
      note: _noteController.text.trim(),
    );

    Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Ubah Jurnal' : 'Tambah Jurnal',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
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
            const Text(
              'Cerita Singkat / Catatan',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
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