import 'package:flutter/material.dart';
import 'screens/journal_list_screen.dart';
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
      title: 'Jurnal Mood Harian',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const JournalListScreen(),
    );
  }
}