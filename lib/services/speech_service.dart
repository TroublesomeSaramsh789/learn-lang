import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  final FlutterTts _tts = FlutterTts();
  bool _hasRequestedVoice = false;
  bool _disposed = false;
  String? _initializedLocale;
  Future<bool>? _initialization;

  bool get hasRequestedVoice => _hasRequestedVoice;

  Future<bool> initialize(String locale) {
    final normalizedLocale = locale.toLowerCase().replaceAll('_', '-');
    if (_initializedLocale != normalizedLocale) {
      _initializedLocale = normalizedLocale;
      _hasRequestedVoice = false;
      _initialization = _detectVoice(normalizedLocale);
    }
    return _initialization!;
  }

  Future<bool> _detectVoice(String locale) async {
    final normalizedLocale = locale.toLowerCase().replaceAll('_', '-');
    try {
      final voices = await _tts.getVoices;
      if (voices is List) {
        _hasRequestedVoice = voices.any((voice) {
          if (voice is! Map) return false;
          final voiceLocale = voice['locale']
                  ?.toString()
                  .toLowerCase()
                  .replaceAll('_', '-') ??
              '';
          return _matchesLocale(voiceLocale, normalizedLocale);
        });
      }
    } catch (_) {
      // Voice enumeration is unavailable on some platform implementations.
    }
    if (!_hasRequestedVoice) {
      try {
        final languages = await _tts.getLanguages;
        if (languages is List) {
          _hasRequestedVoice = languages.any((language) {
            final languageCode =
                language.toString().toLowerCase().replaceAll('_', '-');
            return _matchesLocale(languageCode, normalizedLocale);
          });
        }
      } catch (_) {
        // Speech is still attempted on tap, and the screen keeps text visible.
      }
    }
    return _hasRequestedVoice;
  }

  bool _matchesLocale(String candidate, String requestedLocale) =>
      candidate == requestedLocale.split('-').first ||
      candidate.startsWith('${requestedLocale.split('-').first}-');

  Future<bool> speak(String text, String locale) async {
    if (_disposed) return false;
    try {
      await _tts.stop();
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage(locale);
      await _tts.setSpeechRate(0.46);
      final result = await _tts.speak(text);
      return result == 1;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore platform stop errors; the UI can still use its text fallback.
    }
  }

  void dispose() {
    _disposed = true;
    stop();
  }
}
