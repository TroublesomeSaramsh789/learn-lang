import 'package:flutter/material.dart';

import '../data/language_repository.dart';
import '../models/language_data.dart';

typedef OpenLanguageCallback = Future<void> Function(
  BuildContext context,
  LanguageSummary language,
);

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.repository,
    required this.onOpenLanguage,
    this.showBackButton = false,
    super.key,
  });

  final LanguageRepository repository;
  final OpenLanguageCallback onOpenLanguage;
  final bool showBackButton;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<List<LanguageSummary>> _languages =
      widget.repository.loadLanguages();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showBackButton
          ? AppBar(title: const Text('Change language'))
          : null,
      body: SafeArea(
        child: FutureBuilder<List<LanguageSummary>>(
          future: _languages,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const _LoadMessage(
                title: 'Could not load languages',
                message: 'Check that the bundled language files are included.',
                icon: Icons.cloud_off_rounded,
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final languages = snapshot.data!;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 36),
                  children: [
                    const _BrandMark(),
                    const SizedBox(height: 38),
                    Text(
                      'A little language\ngoes a long way.',
                      style:
                          Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.05,
                                letterSpacing: -1.4,
                              ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Quick words, useful phrases, and how to say them.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 34),
                    Text('PICK A LANGUAGE',
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                )),
                    const SizedBox(height: 12),
                    for (final language in languages)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _LanguageCard(
                          language: language,
                          onTap: () => widget.onOpenLanguage(context, language),
                        ),
                      ),
                    if (languages.isEmpty)
                      const _LoadMessage(
                        title: 'No languages yet',
                        message:
                            'Add a language to assets/languages/index.json.',
                        icon: Icons.menu_book_rounded,
                      ),
                    const SizedBox(height: 16),
                    Text(
                      'Works offline · Audio uses your device’s voice',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(15),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset('assets/icon/app-icon.png', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 12),
        Text('LANG LEARN',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                )),
      ],
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.language, required this.onTap});

  final LanguageSummary language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE9A8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(language.id.toUpperCase(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF654D00),
                        )),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(language.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            )),
                    Text(language.nativeName,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            )),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded,
                  color: Theme.of(context).colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadMessage extends StatelessWidget {
  const _LoadMessage(
      {required this.title, required this.message, required this.icon});

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
