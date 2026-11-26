import 'package:flutter/material.dart';

import 'data/language_repository.dart';
import 'models/language_data.dart';
import 'services/speech_service.dart';
import 'ui/home_screen.dart';
import 'ui/language_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LanguageBasicsApp());
}

class LanguageBasicsApp extends StatefulWidget {
  const LanguageBasicsApp({super.key});

  @override
  State<LanguageBasicsApp> createState() => _LanguageBasicsAppState();
}

class _LanguageBasicsAppState extends State<LanguageBasicsApp> {
  final LanguageRepository _repository = LanguageRepository();
  final SpeechService _speech = SpeechService();

  @override
  void dispose() {
    _speech.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF3C5BDE);
    return MaterialApp(
      title: 'Language Basics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F7FB),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE8E9F0)),
          ),
        ),
      ),
      home: HomeScreen(
        repository: _repository,
        onOpenLanguage: (summary) => _openLanguage(context, summary),
      ),
    );
  }

  Future<void> _openLanguage(
    BuildContext context,
    LanguageSummary summary,
  ) async {
    try {
      final language = await _repository.loadLanguage(summary.id);
      if (!context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LanguageScreen(language: language, speech: _speech),
        ),
      );
    } on FormatException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }
}
