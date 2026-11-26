import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  final FlutterTts _tts = FlutterTts();
  bool _hasGermanVoice = false;
  bool _disposed = false;
  Future<bool>? _initialization;

  bool get hasGermanVoice => _hasGermanVoice;

  Future<bool> initialize(String locale) =>
      _initialization ??= _detectGermanVoice(locale);

  Future<bool> _detectGermanVoice(String locale) async {
    final normalizedLocale = locale.toLowerCase().replaceAll('_', '-');
    try {
      final voices = await _tts.getVoices;
      if (voices is List) {
        _hasGermanVoice = voices.any((voice) {
          if (voice is! Map) return false;
          final voiceLocale = voice['locale']
                  ?.toString()
                  .toLowerCase()
                  .replaceAll('_', '-') ??
              '';
          return _isGermanLocale(voiceLocale, normalizedLocale);
        });
      }
    } catch (_) {
      // Voice enumeration is unavailable on some platform implementations.
    }
    if (!_hasGermanVoice) {
      try {
        final languages = await _tts.getLanguages;
        if (languages is List) {
          _hasGermanVoice = languages.any((language) {
            final languageCode =
                language.toString().toLowerCase().replaceAll('_', '-');
            return _isGermanLocale(languageCode, normalizedLocale);
          });
        }
      } catch (_) {
        // Speech is still attempted on tap, and the screen keeps text visible.
      }
    }
    return _hasGermanVoice;
  }

  bool _isGermanLocale(String candidate, String requestedLocale) =>
      candidate == requestedLocale || candidate == 'de' || candidate.startsWith('de-');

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
