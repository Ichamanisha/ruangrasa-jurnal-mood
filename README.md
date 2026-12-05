# RuangRasa — Aplikasi Jurnal Mood Harian

**RuangRasa** adalah aplikasi *mood-journaling* berbasis **Flutter** yang dirancang untuk membantu mencatat perasaan harian, mengelola aktivitas atau konteks cerita, memantau tren emosi lewat kalender dan statistik, serta menyediakan ruang tenang untuk menenangkan pikiran.

## Fitur Utama

* **Jurnal Mood Harian & Multi-Mood:** Tambah, edit, dan hapus catatan mood harian—termasuk pencatatan tanggal yang dipilih dengan akurat, beberapa mood dalam satu hari, serta filter cepat seperti **7 Hari Terakhir**, kategori mood, favorit, aktivitas/tag, dan pencarian teks.
* **Kalender Mood:** Lihat riwayat emosi bulanan dalam tampilan grid kalender, lengkap dengan indikator jumlah catatan (`2x`, dst.) serta detail catatan saat memilih tanggal tertentu.
* **Statistik & Insight Emosi:** Pantau distribusi mood, tren tingkat rasa terbaru, dan aktivitas dominan yang paling sering muncul.
* **Ruang Tenang:** Latihan pernapasan terpandu (*4-7-8*) dan *self-care checklist* harian dengan penyimpanan lokal.
* **Antarmuka Glassmorphism & Sapaan Dinamis:** Tampilan *glassmorphism* lembut dengan *header* sapaan dinamis sesuai waktu perangkat.

## Struktur Direktori Utama

```text
lib/
├── main.dart
├── models/
│   └── mood_entry.dart
├── screens/
│   ├── calm_space_screen.dart
│   ├── journal_detail_screen.dart
│   ├── journal_form_screen.dart
│   ├── journal_list_screen.dart
│   ├── mood_calendar_screen.dart
│   └── mood_stats_screen.dart
├── services/
│   ├── activity_storage.dart
│   ├── mood_storage.dart
│   └── self_care_storage.dart
├── theme/
│   └── app_theme.dart
└── widgets/
    └── ruang_rasa_header.dart
