import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/language_data.dart';
import '../services/speech_service.dart';
import 'language_tabs.dart';
import 'ui_components.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({required this.language, required this.speech, super.key});

  final LanguageData language;
  final SpeechService speech;

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  bool? _hasVoice;
  bool _speechFailed = false;

  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    _checkVoice();
  }

  Future<void> _checkVoice() async {
    final available = await widget.speech.initialize(widget.language.ttsLocale);
    if (mounted) setState(() => _hasVoice = available);
  }

  Future<void> _speak(String text) async {
    final worked = await widget.speech.speak(text, widget.language.ttsLocale);
    if (!mounted || worked || _speechFailed) return;
    setState(() => _speechFailed = true);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 20,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.language.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      )),
              Text(widget.language.nativeName,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      )),
            ],
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Alphabet'),
              Tab(text: 'Words'),
              Tab(text: 'Phrases'),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              children: [
                if (_hasVoice == false || _speechFailed || _isIOS)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: InlineNotice(
                      icon: Icons.record_voice_over_outlined,
                      message: _speechFailed
                          ? 'This device could not play audio. The German text and alphabet '
                              'sound hints are still available.'
                          : _hasVoice == false
                              ? 'No German voice was found. Read the German text and check the '
                                  'alphabet sound hints.'
                              : 'On iPhone, sound can be muted by silent mode.',
                    ),
                  ),
                Expanded(
                  child: TabBarView(
                    children: [
                      AlphabetTab(language: widget.language, onSpeak: _speak),
                      WordsTab(language: widget.language, onSpeak: _speak),
                      PhrasesTab(language: widget.language, onSpeak: _speak),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
