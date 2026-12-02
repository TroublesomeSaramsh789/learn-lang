import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../models/language_data.dart';
import '../services/flashcard_progress_repository.dart';
import '../services/speech_service.dart';
import 'ui_components.dart';

const _newCardsPerSession = 20;

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({
    required this.language,
    required this.speech,
    super.key,
  });

  final LanguageData language;
  final SpeechService speech;

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  final FlashcardProgressRepository _repository = FlashcardProgressRepository();
  late final List<Flashcard> _cards = Flashcard.fromLanguage(widget.language);

  Map<String, FlashcardProgress> _progress = {};
  List<Flashcard> _session = [];
  int _cardIndex = 0;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isAnswerVisible = false;
  bool _sessionActive = false;
  bool _sessionComplete = false;
  String? _errorMessage;
  String? _saveErrorMessage;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final progress = await _repository.load(widget.language.id);
      if (!mounted) return;
      setState(() {
        _progress = progress;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Could not load your review progress. Try reopening this page.';
        _isLoading = false;
      });
    }
  }

  int get _newCount =>
      _cards.where((card) => !_progress.containsKey(card.id)).length;

  int get _dueCount {
    final now = DateTime.now();
    return _cards.where((card) {
      final progress = _progress[card.id];
      return progress != null && !progress.isNew && progress.isDueAt(now);
    }).length;
  }

  int get _learnedCount => _cards.length - _newCount;

  DateTime? get _nextReviewAt {
    final upcoming = _cards
        .map((card) => _progress[card.id]?.dueAt)
        .whereType<DateTime>()
        .where((date) => date.isAfter(DateTime.now()))
        .toList()
      ..sort();
    return upcoming.isEmpty ? null : upcoming.first;
  }

  void _startSession() {
    final now = DateTime.now();
    final dueCards = _cards.where((card) {
      final progress = _progress[card.id];
      return progress != null && !progress.isNew && progress.isDueAt(now);
    }).toList()
      ..sort((a, b) => (_progress[a.id]!.dueAt ?? DateTime(1970))
          .compareTo(_progress[b.id]!.dueAt ?? DateTime(1970)));

    final newCards = _cards
        .where((card) => !_progress.containsKey(card.id))
        .take(_newCardsPerSession);

    setState(() {
      _session = [...dueCards, ...newCards];
      _cardIndex = 0;
      _isAnswerVisible = false;
      _sessionActive = _session.isNotEmpty;
      _sessionComplete = false;
    });
  }

  Future<void> _rateCard(ReviewRating rating) async {
    if (_isSaving || !_sessionActive || _cardIndex >= _session.length) return;

    final card = _session[_cardIndex];
    final now = DateTime.now();
    final existing = _progress[card.id] ?? FlashcardProgress.newCard();
    final next = existing.schedule(rating, now);
    final updated = {..._progress, card.id: next};

    setState(() {
      _isSaving = true;
      _saveErrorMessage = null;
    });
    try {
      await _repository.save(widget.language.id, updated);
      if (!mounted) return;
      final nextIndex = _cardIndex + 1;
      setState(() {
        _progress = updated;
        _cardIndex = nextIndex;
        _isAnswerVisible = false;
        _isSaving = false;
        if (nextIndex >= _session.length) {
          _sessionActive = false;
          _sessionComplete = true;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _saveErrorMessage = 'Could not save this rating. Please tap it again.';
      });
    }
  }

  Future<void> _speak(String text) async {
    await widget.speech.speak(text, widget.language.ttsLocale);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Flashcards',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _MessageState(
                  icon: Icons.sync_problem_rounded,
                  title: 'Progress unavailable',
                  message: _errorMessage!,
                )
              : _cards.isEmpty
                  ? const _MessageState(
                      icon: Icons.style_outlined,
                      title: 'No cards yet',
                      message:
                          'Add vocabulary words to this language to build your deck.',
                    )
                  : _sessionActive
                      ? _buildReviewSession(context)
                      : _sessionComplete
                          ? _buildCompletion(context)
                          : _buildDeck(context),
    );
  }

  Widget _buildDeck(BuildContext context) {
    final theme = Theme.of(context);
    final nextReview = _nextReviewAt;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
          children: [
            Text(
              '${widget.language.name} deck',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Recall the ${widget.language.name} word, reveal the answer, then choose how well you knew it. Your ratings schedule the next review.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            _DeckStats(
              due: _dueCount,
              fresh: _newCount,
              learned: _learnedCount,
              total: _cards.length,
            ),
            const SizedBox(height: 20),
            if (_newCount > 0)
              Text(
                'New cards are introduced in batches of $_newCardsPerSession.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else if (_dueCount == 0 && nextReview != null)
              Text(
                'Next review ${_relativeTime(nextReview.difference(DateTime.now()))}.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _dueCount > 0 || _newCount > 0 ? _startSession : null,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                _dueCount > 0 || _newCount > 0
                    ? 'Start study session'
                    : 'All caught up',
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                textStyle: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewSession(BuildContext context) {
    final card = _session[_cardIndex];
    final theme = Theme.of(context);
    final cardProgress = _progress[card.id];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (_cardIndex + 1) / _session.length,
                        minHeight: 8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_cardIndex + 1} / ${_session.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: 560, maxHeight: 520),
                    child: SizedBox.expand(
                      child: _FlashcardFace(
                        card: card,
                        isAnswerVisible: _isAnswerVisible,
                        onFlip: () => setState(
                          () => _isAnswerVisible = !_isAnswerVisible,
                        ),
                        onSpeak: () => _speak(card.word.text),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_isAnswerVisible) ...[
                if (_saveErrorMessage != null) ...[
                  InlineNotice(
                    icon: Icons.cloud_off_outlined,
                    message: _saveErrorMessage!,
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  'How well did you remember it?',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final rating in ReviewRating.values)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _RatingButton(
                            rating: rating,
                            interval:
                                (cardProgress ?? FlashcardProgress.newCard())
                                    .intervalFor(rating),
                            isSaving: _isSaving,
                            onPressed: () => _rateCard(rating),
                          ),
                        ),
                      ),
                  ],
                ),
              ] else
                FilledButton.icon(
                  onPressed: () => setState(() => _isAnswerVisible = true),
                  icon: const Icon(Icons.visibility_rounded),
                  label: const Text('Show answer'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompletion(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F6EE),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 42,
                  color: Color(0xFF237A4B),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Session complete',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You reviewed ${_session.length} ${_session.length == 1 ? 'card' : 'cards'}. Your next intervals are saved on this device.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed:
                    _dueCount > 0 || _newCount > 0 ? _startSession : null,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Start another session'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() => _sessionComplete = false),
                child: const Text('Back to deck'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeckStats extends StatelessWidget {
  const _DeckStats({
    required this.due,
    required this.fresh,
    required this.learned,
    required this.total,
  });

  final int due;
  final int fresh;
  final int learned;
  final int total;

  @override
  Widget build(BuildContext context) {
    final stats = [
      _StatValue(label: 'Due now', value: due, color: const Color(0xFFB34236)),
      _StatValue(label: 'New', value: fresh, color: const Color(0xFF3C4EB1)),
      _StatValue(
          label: 'Learned', value: learned, color: const Color(0xFF237A4B)),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        child: Column(
          children: [
            Row(
              children: [
                for (var index = 0; index < stats.length; index++) ...[
                  Expanded(child: stats[index]),
                  if (index < stats.length - 1)
                    Container(
                      width: 1,
                      height: 48,
                      color: const Color(0xFFE8E9F0),
                    ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : learned / total,
                minHeight: 7,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$learned of $total cards introduced',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatValue extends StatelessWidget {
  const _StatValue(
      {required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _FlashcardFace extends StatelessWidget {
  const _FlashcardFace({
    required this.card,
    required this.isAnswerVisible,
    required this.onFlip,
    required this.onSpeak,
  });

  final Flashcard card;
  final bool isAnswerVisible;
  final VoidCallback onFlip;
  final Future<void> Function() onSpeak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onFlip,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: SingleChildScrollView(
            key: ValueKey(isAnswerVisible),
            padding: const EdgeInsets.all(26),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 300),
              child: isAnswerVisible
                  ? _buildAnswer(context, theme)
                  : _buildPrompt(context, theme),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrompt(BuildContext context, ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          card.category.toUpperCase(),
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          card.word.text,
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        SpeakButton(onPressed: onSpeak, label: 'Hear ${card.word.text}'),
        const SizedBox(height: 18),
        Text(
          'Try to recall the meaning, then tap to reveal.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildAnswer(BuildContext context, ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ANSWER',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          card.word.english,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        if (card.word.pronunciation.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            card.word.pronunciation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 24),
        const SectionLabel('Example'),
        Text(
          card.word.example,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
        ),
        const SizedBox(height: 18),
        RegisterBadge(label: card.word.register),
      ],
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.rating,
    required this.interval,
    required this.isSaving,
    required this.onPressed,
  });

  final ReviewRating rating;
  final Duration interval;
  final bool isSaving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = switch (rating) {
      ReviewRating.again => const Color(0xFFB34236),
      ReviewRating.hard => const Color(0xFFB96B16),
      ReviewRating.good => const Color(0xFF3C4EB1),
      ReviewRating.easy => const Color(0xFF237A4B),
    };
    return OutlinedButton(
      onPressed: isSaving ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.4)),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(rating.label,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(_formatDuration(interval),
              style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

String _formatDuration(Duration duration) {
  if (duration.inDays >= 365) return '${(duration.inDays / 365).round()}y';
  if (duration.inDays >= 1) return '${duration.inDays}d';
  if (duration.inHours >= 1) return '${duration.inHours}h';
  return '${duration.inMinutes.clamp(1, 59)}m';
}

String _relativeTime(Duration duration) {
  final amount = _formatDuration(duration);
  return 'in $amount';
}
