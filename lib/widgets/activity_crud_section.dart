import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ActivityCrudSection extends StatelessWidget {
  final List<String> activities;
  final List<String> selectedActivities;
  final Color accentColor;
  final Color softBgColor;
  final ValueChanged<String> onToggleSelect;
  final Future<void> Function(String newName) onCreate;
  final Future<void> Function(String oldName, String newName) onUpdate;
  final Future<void> Function(String targetName) onDelete;

  const ActivityCrudSection({
    super.key,
    required this.activities,
    required this.selectedActivities,
    required this.accentColor,
    required this.softBgColor,
    required this.onToggleSelect,
    required this.onCreate,
    required this.onUpdate,
    required this.onDelete,
  });

  Future<void> _openCreateDialog(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Aktivitas & Konteks'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Contoh: Sanggar, Ngopi, Lembur, Hujan...',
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
            child: const Text('Tambah'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      await onCreate(result);
    }
  }

  Future<void> _openManageSheet(BuildContext context, String item) async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kelola "$item"',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Ubah Nama Aktivitas'),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  final controller = TextEditingController(text: item);
                  final updated = await showDialog<String>(
                    context: context,
                    builder: (dlgCtx) => AlertDialog(
                      title: const Text('Ubah Aktivitas'),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dlgCtx),
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.pop(dlgCtx, controller.text.trim()),
                          child: const Text('Simpan'),
                        ),
                      ],
                    ),
                  );
                  if (updated != null &&
                      updated.isNotEmpty &&
                      updated != item) {
                    await onUpdate(item, updated);
                  }
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFC85A53),
                ),
                title: const Text(
                  'Hapus Aktivitas',
                  style: TextStyle(color: Color(0xFFC85A53)),
                ),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (dlgCtx) => AlertDialog(
                      title: const Text('Hapus Aktivitas?'),
                      content: Text(
                        'Aktivitas "$item" akan dihapus dari daftar pilihan.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dlgCtx, false),
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFC85A53),
                          ),
                          onPressed: () => Navigator.pop(dlgCtx, true),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await onDelete(item);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Aktivitas & Konteks Hari Ini',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            TextButton.icon(
              onPressed: () => _openCreateDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah'),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const Text(
          'Ketuk untuk memilih, tekan lama untuk edit atau hapus.',
          style: TextStyle(fontSize: 11.5, color: AppTheme.inkSecondary),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...activities.map((tag) {
              final selected = selectedActivities.contains(tag);
              return GestureDetector(
                onLongPress: () => _openManageSheet(context, tag),
                child: FilterChip(
                  label: Text(tag),
                  selected: selected,
                  selectedColor: softBgColor,
                  checkmarkColor: accentColor,
                  labelStyle: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? accentColor : AppTheme.inkPrimary,
                  ),
                  onSelected: (_) => onToggleSelect(tag),
                ),
              );
            }),
            ActionChip(
              avatar: const Icon(Icons.tune_rounded, size: 16),
              label: const Text('Kelola'),
              onPressed: () => _openCreateDialog(context),
            ),
          ],
        ),
      ],
    );
  }
}