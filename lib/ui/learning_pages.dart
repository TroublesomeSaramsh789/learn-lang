import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/language_data.dart';
import '../services/speech_service.dart';
import 'language_content.dart';
import 'ui_components.dart';

typedef SpeechAction = Future<void> Function(String text);
typedef LearningContentBuilder = Widget Function(
  BuildContext context,
  SpeechAction onSpeak,
);

class LearningPageFrame extends StatefulWidget {
  const LearningPageFrame({
    required this.title,
    required this.language,
    required this.speech,
    required this.contentBuilder,
    super.key,
  });

  final String title;
  final LanguageData language;
  final SpeechService speech;
  final LearningContentBuilder contentBuilder;

  @override
  State<LearningPageFrame> createState() => _LearningPageFrameState();
}

class _LearningPageFrameState extends State<LearningPageFrame> {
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                )),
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
                        ? 'This device could not play audio. The ${widget.language.name} text and pronunciation hints '
                            'sound hints are still available.'
                        : _hasVoice == false
                            ? 'No ${widget.language.name} voice was found. Read the text and pronunciation hints.'
                            : 'On iPhone, sound can be muted by silent mode.',
                  ),
                ),
              Expanded(child: widget.contentBuilder(context, _speak)),
            ],
          ),
        ),
      ),
    );
  }
}

class WordTopicsContent extends StatelessWidget {
  const WordTopicsContent({
    required this.categories,
    required this.language,
    required this.speech,
    super.key,
  });

  final List<WordCategory> categories;
  final LanguageData language;
  final SpeechService speech;

  @override
  Widget build(BuildContext context) {
    final wordCount =
        categories.fold(0, (total, category) => total + category.words.length);
    final itemLabel = language.id == 'ielts' ? 'study items' : 'words';
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
      children: [
        Text('$wordCount $itemLabel in ${categories.length} topics',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
        const SizedBox(height: 16),
        for (final category in categories)
          NavigationListCard(
            title: category.title,
            subtitle: language.id == 'ielts'
                ? 'Study vocabulary, grammar, and examples'
                : 'Browse useful words with examples',
            detail: '${category.words.length} $itemLabel',
            icon: Icons.bookmark_outline_rounded,
            onTap: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => LearningPageFrame(
                    title: category.title,
                    language: language,
                    speech: speech,
                    contentBuilder: (_, onSpeak) => WordCategoryContent(
                      category: category,
                      onSpeak: onSpeak,
                      isIelts: language.id == 'ielts',
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class PhraseSituationsContent extends StatelessWidget {
  const PhraseSituationsContent({
    required this.phrases,
    required this.language,
    required this.speech,
    super.key,
  });

  final List<PhraseEntry> phrases;
  final LanguageData language;
  final SpeechService speech;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<PhraseEntry>>{};
    for (final phrase in phrases) {
      groups.putIfAbsent(phrase.situation, () => []).add(phrase);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
      children: [
        Text('${phrases.length} phrases in ${groups.length} situations',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
        const SizedBox(height: 16),
        for (final group in groups.entries)
          NavigationListCard(
            title: group.key,
            subtitle: 'Useful lines, translations, and context',
            detail: '${group.value.length} phrases',
            icon: Icons.chat_outlined,
            onTap: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => LearningPageFrame(
                    title: group.key,
                    language: language,
                    speech: speech,
                    contentBuilder: (_, onSpeak) => PhraseListContent(
                      situation: group.key,
                      phrases: group.value,
                      onSpeak: onSpeak,
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
