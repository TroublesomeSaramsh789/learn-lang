import 'package:flutter/material.dart';

import '../models/language_data.dart';
import '../services/speech_service.dart';
import 'language_content.dart';
import 'flashcards_screen.dart';
import 'learning_pages.dart';
import 'ui_components.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen(
      {required this.language,
      required this.speech,
      required this.onChangeLanguage,
      super.key});

  final LanguageData language;
  final SpeechService speech;
  final Future<void> Function(BuildContext) onChangeLanguage;

  int get _wordCount => language.categories
      .fold(0, (total, category) => total + category.words.length);

  int get _situationCount =>
      language.phrases.map((phrase) => phrase.situation).toSet().length;

  void _openFlashcards(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FlashcardsScreen(language: language, speech: speech),
      ),
    );
  }

  void _openAlphabet(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => LearningPageFrame(
          title: 'Writing system & sounds',
          language: language,
          speech: speech,
          contentBuilder: (_, onSpeak) =>
              AlphabetContent(language: language, onSpeak: onSpeak),
        ),
      ),
    );
  }

  void _openWords(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => LearningPageFrame(
          title: 'Word topics',
          language: language,
          speech: speech,
          contentBuilder: (_, __) => WordTopicsContent(
            categories: language.categories,
            language: language,
            speech: speech,
          ),
        ),
      ),
    );
  }

  void _openPhrases(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => LearningPageFrame(
          title: 'Phrase situations',
          language: language,
          speech: speech,
          contentBuilder: (_, __) => PhraseSituationsContent(
            phrases: language.phrases,
            language: language,
            speech: speech,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        actions: [
          IconButton(
            tooltip: 'Change language',
            onPressed: () => onChangeLanguage(context),
            icon: const Icon(Icons.language_rounded),
          ),
          const SizedBox(width: 8),
        ],
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(language.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    )),
            Text(language.nativeName,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
            children: [
              Text(
                'Where do you want to start?',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pick a list to explore. Each topic opens on its own page so you can focus.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 22),
              _ContentSummary(
                words: _wordCount,
                itemLabel: language.id == 'ielts' ? 'study items' : 'words',
                topics: language.categories.length,
                phrases: language.phrases.length,
                situations: _situationCount,
              ),
              const SizedBox(height: 28),
              const SectionLabel('Choose a list'),
              NavigationListCard(
                title: 'Flashcards',
                subtitle:
                    'Recall words, flip for the answer, and schedule reviews',
                detail: 'Spaced repetition · $_wordCount cards',
                icon: Icons.style_rounded,
                onTap: () => _openFlashcards(context),
              ),
              NavigationListCard(
                title: language.id == 'ko'
                    ? 'Hangul & pronunciation'
                    : language.id == 'ja'
                        ? 'Japanese writing & pronunciation'
                        : 'Writing system & sounds',
                subtitle:
                    'Explore letters, characters, pronunciation, and sound patterns',
                detail: '${language.alphabet.length} entries',
                icon: Icons.abc_rounded,
                onTap: () => _openAlphabet(context),
              ),
              NavigationListCard(
                title: language.id == 'ielts'
                    ? 'Study by topic'
                    : 'Words by topic',
                subtitle: language.id == 'ielts'
                    ? 'Vocabulary, grammar, data language, and examples'
                    : 'Everyday words with examples and register notes',
                detail:
                    '${language.categories.length} topics · $_wordCount ${language.id == 'ielts' ? 'study items' : 'words'}',
                icon: Icons.menu_book_rounded,
                onTap: () => _openWords(context),
              ),
              NavigationListCard(
                title: 'Useful phrases',
                subtitle: 'Short things to say in real situations',
                detail:
                    '$_situationCount situations · ${language.phrases.length} phrases',
                icon: Icons.chat_bubble_outline_rounded,
                onTap: () => _openPhrases(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContentSummary extends StatelessWidget {
  const _ContentSummary({
    required this.words,
    required this.itemLabel,
    required this.topics,
    required this.phrases,
    required this.situations,
  });

  final int words;
  final String itemLabel;
  final int topics;
  final int phrases;
  final int situations;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: const Color(0xFF3C4EB1),
          fontWeight: FontWeight.w800,
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFE9ECFF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          Text('$words $itemLabel · $topics topics', style: style),
          Text('$phrases phrases · $situations situations', style: style),
        ],
      ),
    );
  }
}
