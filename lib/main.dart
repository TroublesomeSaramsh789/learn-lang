import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static const _selectedLanguageKey = 'selected_language_v1';

  LanguageData? _selectedLanguage;
  bool _isRestoringSelection = true;

  @override
  void initState() {
    super.initState();
    _restoreSelection();
  }

  Future<void> _restoreSelection() async {
    try {
      final selectedId = await _preferences.getString(_selectedLanguageKey);
      if (selectedId != null) {
        _selectedLanguage = await _repository.loadLanguage(selectedId);
      }
    } catch (_) {
      _selectedLanguage = null;
    }
    if (!mounted) return;
    setState(() => _isRestoringSelection = false);
  }

  @override
  void dispose() {
    _speech.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF3C5BDE);
    return MaterialApp(
      title: 'Lang Learn',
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
      home: _isRestoringSelection
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _selectedLanguage == null
              ? _languagePicker()
              : LanguageScreen(
                  language: _selectedLanguage!,
                  speech: _speech,
                  onChangeLanguage: _openLanguagePicker,
                ),
    );
  }

  Widget _languagePicker({bool showBackButton = false}) => HomeScreen(
        repository: _repository,
        onOpenLanguage: _selectLanguage,
        showBackButton: showBackButton,
      );

  Future<void> _openLanguagePicker(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _languagePicker(showBackButton: true),
      ),
    );
  }

  Future<void> _selectLanguage(
    BuildContext context,
    LanguageSummary summary,
  ) async {
    try {
      final language = await _repository.loadLanguage(summary.id);
      if (!context.mounted) return;
      final isChangingLanguage = _selectedLanguage != null;
      try {
        await _preferences.setString(_selectedLanguageKey, summary.id);
      } catch (_) {
        // Keep the language usable for this session if storage is unavailable.
      }
      if (!mounted) return;
      setState(() => _selectedLanguage = language);
      if (!context.mounted) return;
      final navigator = Navigator.of(context);
      final languageRoute = MaterialPageRoute<void>(
        builder: (_) => LanguageScreen(
          language: language,
          speech: _speech,
          onChangeLanguage: _openLanguagePicker,
        ),
      );
      if (isChangingLanguage) {
        await navigator.pushAndRemoveUntil<void>(
          languageRoute,
          (_) => false,
        );
      } else {
        await navigator.pushReplacement<void, void>(languageRoute);
      }
    } on FormatException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }
}
