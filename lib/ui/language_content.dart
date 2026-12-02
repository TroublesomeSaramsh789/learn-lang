import 'package:flutter/material.dart';

import '../models/language_data.dart';
import 'ui_components.dart';

class AlphabetContent extends StatelessWidget {
  const AlphabetContent(
      {required this.language, required this.onSpeak, super.key});

  final LanguageData language;
  final Future<void> Function(String) onSpeak;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
      children: [
        Text(
            language.id == 'ko'
                ? 'Hangul & pronunciation'
                : language.id == 'ja'
                    ? 'Japanese writing & pronunciation'
                    : 'Writing system & sounds',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                )),
        const SizedBox(height: 6),
        Text(
            'Explore the writing system and tap an entry to hear it. Each card includes a pronunciation clue.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
        const SizedBox(height: 20),
        GridView.builder(
          itemCount: language.alphabet.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 250,
            mainAxisExtent: 174,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final entry = language.alphabet[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(entry.character,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w900,
                                  )),
                        ),
                        SpeakButton(
                          label: 'Hear ${entry.character}',
                          onPressed: () => onSpeak(entry.character),
                        ),
                      ],
                    ),
                    Text(entry.name,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            )),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(entry.hint,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(height: 1.3)),
                    ),
                    Text('e.g. ${entry.example}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            )),
                  ],
                ),
              ),
            );
          },
        ),
        if (language.pronunciationTips.isNotEmpty) ...[
          const SizedBox(height: 28),
          SectionLabel(language.id == 'ielts'
              ? 'Exam skills & language guidance'
              : 'Pronunciation shortcuts'),
          for (final tip in language.pronunciationTips)
            Card(
              margin: const EdgeInsets.only(bottom: 9),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9ECFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(tip.text,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: const Color(0xFF3C4EB1),
                                    fontWeight: FontWeight.w800,
                                  )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tip.english,
                              style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 3),
                          Text('Example: ${tip.example}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class WordCategoryContent extends StatelessWidget {
  const WordCategoryContent(
      {required this.category,
      required this.onSpeak,
      required this.isIelts,
      super.key});

  final WordCategory category;
  final Future<void> Function(String) onSpeak;
  final bool isIelts;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
      children: [
        Text(category.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                )),
        const SizedBox(height: 6),
        Text(
            '${category.words.length} ${isIelts ? 'study items' : 'words'} with examples and context.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
        const SizedBox(height: 22),
        for (final word in category.words)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 13, 8, 13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 9,
                          runSpacing: 5,
                          children: [
                            Text(word.text,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    )),
                            RegisterBadge(label: word.register),
                          ],
                        ),
                        if (word.pronunciation.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(word.pronunciation,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  )),
                        ],
                        const SizedBox(height: 2),
                        Text(word.english,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                )),
                        const SizedBox(height: 6),
                        Text(word.example,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
                                    )),
                      ],
                    ),
                  ),
                  SpeakButton(
                    label: 'Hear ${word.text}',
                    onPressed: () => onSpeak(word.text),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class PhraseListContent extends StatelessWidget {
  const PhraseListContent({
    required this.situation,
    required this.phrases,
    required this.onSpeak,
    super.key,
  });

  final String situation;
  final List<PhraseEntry> phrases;
  final Future<void> Function(String) onSpeak;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
      children: [
        Text(situation,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                )),
        const SizedBox(height: 6),
        Text('${phrases.length} phrases. Tap the speaker to practise.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
        const SizedBox(height: 22),
        for (final phrase in phrases)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(17, 15, 8, 15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(phrase.text,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                )),
                        if (phrase.pronunciation.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(phrase.pronunciation,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  )),
                        ],
                        const SizedBox(height: 4),
                        Text(phrase.english,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                )),
                        const SizedBox(height: 10),
                        Text(phrase.note,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      height: 1.4,
                                    )),
                        const SizedBox(height: 9),
                        RegisterBadge(label: phrase.register),
                      ],
                    ),
                  ),
                  SpeakButton(
                    label: 'Hear phrase: ${phrase.text}',
                    onPressed: () => onSpeak(phrase.text),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
