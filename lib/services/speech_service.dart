import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _hasGermanVoice = false;
  bool _disposed = false;

  bool get hasGermanVoice => _hasGermanVoice;

  Future<bool> initialize(String locale) async {
    if (_initialized) return _hasGermanVoice;
    _initialized = true;
    try {
      final voices = await _tts.getVoices;
      if (voices is List) {
        _hasGermanVoice = voices.any((voice) {
          if (voice is! Map) return false;
          final voiceLocale = voice['locale']?.toString().toLowerCase() ?? '';
          return voiceLocale == locale.toLowerCase() || voiceLocale.startsWith('de-');
        });
      }
    } catch (_) {
      // Some platform TTS engines cannot enumerate voices; speaking below is
      // still attempted and the screen retains its pronunciation hints.
      _hasGermanVoice = false;
    }
    return _hasGermanVoice;
  }

  Future<bool> speak(String text, String locale) async {
    if (_disposed) return false;
    try {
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
