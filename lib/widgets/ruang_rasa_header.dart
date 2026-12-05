import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RuangRasaHeader extends StatefulWidget {
  final String title;
  final String subtitle;
  final String userName;
  final int streakDays;
  final bool hasTodayEntry;

  const RuangRasaHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.userName = 'Manisha',
    this.streakDays = 0,
    this.hasTodayEntry = false,
  });

  @override
  State<RuangRasaHeader> createState() => _RuangRasaHeaderState();
}

class _RuangRasaHeaderState extends State<RuangRasaHeader> {
  static const List<String> _dailyQuotes = [
    'Pelan-pelan saja, setiap perasaan yang kamu akui adalah langkah merawat diri.',
    'Hari yang berat tetap layak dicatat—bukan untuk disesali, tapi untuk dipahami.',
    'Satu momen kecil yang baik hari ini sudah cukup untuk diapresiasi.',
    'Kamu tidak harus selalu ceria; jujur pada rasa sendiri sudah sangat berani.',
    'Tarik napas sebentar, beri ruang bagi pikiranmu untuk beristirahat.',
  ];

  late int _quoteIndex;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _quoteIndex = (now.day + now.month) % _dailyQuotes.length;
  }

  String _greetingByHour() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  void _nextQuote() {
    setState(() {
      if (_dailyQuotes.length <= 1) return;
      final next = (_quoteIndex + 1 + Random().nextInt(_dailyQuotes.length - 1)) %
          _dailyQuotes.length;
      _quoteIndex = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      padding: const EdgeInsets.all(16),
      borderRadius: 24,
      tintColor: Colors.white.withValues(alpha: 0.78),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_greetingByHour()}, ${widget.userName}',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        height: 1.2,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: widget.streakDays > 0
                      ? const Color(0xFFFFF4E5)
                      : AppTheme.mintSoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: widget.streakDays > 0
                        ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
                        : AppTheme.sagePrimary.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.streakDays > 0 ? '🔥' : '🌱',
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.streakDays} hr',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: widget.streakDays > 0
                            ? const Color(0xFFB45309)
                            : AppTheme.sagePrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.inkSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: widget.hasTodayEntry
                      ? AppTheme.mintSoft
                      : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  widget.hasTodayEntry ? 'Tercatat hari ini' : 'Belum isi hari ini',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: widget.hasTodayEntry
                        ? AppTheme.sagePrimary
                        : AppTheme.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _nextQuote,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.mintSoft.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.sagePrimary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Text('✨', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '"${_dailyQuotes[_quoteIndex]}"',
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        height: 1.35,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 15,
                    color: AppTheme.sagePrimary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}