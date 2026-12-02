import 'package:flutter/foundation.dart';

import 'language_data.dart';

@immutable
class Flashcard {
  const Flashcard({
    required this.id,
    required this.category,
    required this.word,
  });

  final String id;
  final String category;
  final WordEntry word;

  static List<Flashcard> fromLanguage(LanguageData language) => [
        for (final category in language.categories)
          for (final word in category.words)
            Flashcard(
              id: '${language.id}/${category.id}/${word.german}',
              category: category.title,
              word: word,
            ),
      ];
}

enum ReviewRating { again, hard, good, easy }

@immutable
class FlashcardProgress {
  const FlashcardProgress({
    required this.dueAt,
    required this.intervalMinutes,
    required this.repetitions,
    required this.lapses,
    required this.easeFactor,
    required this.lastReviewedAt,
  });

  factory FlashcardProgress.newCard() => const FlashcardProgress(
        dueAt: null,
        intervalMinutes: 0,
        repetitions: 0,
        lapses: 0,
        easeFactor: 2.5,
        lastReviewedAt: null,
      );

  final DateTime? dueAt;
  final int intervalMinutes;
  final int repetitions;
  final int lapses;
  final double easeFactor;
  final DateTime? lastReviewedAt;

  factory FlashcardProgress.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Flashcard progress must be an object.');
    }
    final dueValue = value['dueAt'];
    final reviewedValue = value['lastReviewedAt'];
    final easeValue = value['easeFactor'];
    return FlashcardProgress(
      dueAt: dueValue is String ? DateTime.tryParse(dueValue) : null,
      intervalMinutes: _readInt(value['intervalMinutes'], fallback: 0),
      repetitions: _readInt(value['repetitions'], fallback: 0),
      lapses: _readInt(value['lapses'], fallback: 0),
      easeFactor: easeValue is num ? easeValue.toDouble() : 2.5,
      lastReviewedAt:
          reviewedValue is String ? DateTime.tryParse(reviewedValue) : null,
    );
  }

  static int _readInt(Object? value, {required int fallback}) =>
      value is int ? value : fallback;

  bool get isNew => lastReviewedAt == null;

  bool get isLearning => repetitions == 0;

  bool isDueAt(DateTime now) => dueAt == null || !dueAt!.isAfter(now);

  Duration intervalFor(ReviewRating rating) {
    switch (rating) {
      case ReviewRating.again:
        return const Duration(minutes: 1);
      case ReviewRating.hard:
        if (isLearning) return const Duration(minutes: 10);
        return Duration(
          minutes: _boundedInterval(intervalMinutes * 1.2, minimum: 10),
        );
      case ReviewRating.good:
        if (isLearning) return const Duration(days: 1);
        return Duration(
          minutes: _boundedInterval(intervalMinutes * easeFactor, minimum: 1),
        );
      case ReviewRating.easy:
        if (isLearning) return const Duration(days: 4);
        return Duration(
          minutes: _boundedInterval(intervalMinutes * (easeFactor + 0.3),
              minimum: 1),
        );
    }
  }

  FlashcardProgress schedule(ReviewRating rating, DateTime now) {
    final nextInterval = intervalFor(rating).inMinutes;
    final nextEase = switch (rating) {
      ReviewRating.again => (easeFactor - 0.2).clamp(1.3, 3.0).toDouble(),
      ReviewRating.hard => (easeFactor - 0.15).clamp(1.3, 3.0).toDouble(),
      ReviewRating.good => easeFactor,
      ReviewRating.easy => (easeFactor + 0.15).clamp(1.3, 3.0).toDouble(),
    };
    final failedRecall = rating == ReviewRating.again;
    final completesLearningStep = rating == ReviewRating.good ||
        rating == ReviewRating.easy ||
        (rating == ReviewRating.hard && !isLearning);
    return FlashcardProgress(
      dueAt: now.add(Duration(minutes: nextInterval)),
      intervalMinutes: nextInterval,
      repetitions: failedRecall
          ? 0
          : completesLearningStep
              ? repetitions + 1
              : repetitions,
      lapses: lapses + (failedRecall ? 1 : 0),
      easeFactor: nextEase,
      lastReviewedAt: now,
    );
  }

  Map<String, Object?> toJson() => {
        'dueAt': dueAt?.toUtc().toIso8601String(),
        'intervalMinutes': intervalMinutes,
        'repetitions': repetitions,
        'lapses': lapses,
        'easeFactor': easeFactor,
        'lastReviewedAt': lastReviewedAt?.toUtc().toIso8601String(),
      };

  static int _boundedInterval(double minutes, {required int minimum}) =>
      minutes.round().clamp(minimum, 365 * 24 * 60).toInt();
}

extension ReviewRatingLabel on ReviewRating {
  String get label => switch (this) {
        ReviewRating.again => 'Again',
        ReviewRating.hard => 'Hard',
        ReviewRating.good => 'Good',
        ReviewRating.easy => 'Easy',
      };
}
