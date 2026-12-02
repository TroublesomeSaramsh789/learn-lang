typedef JsonMap = Map<String, dynamic>;

JsonMap _asMap(Object? value, String label) {
  if (value is Map<String, dynamic>) return value;
  throw FormatException('$label must be an object.');
}

String _requiredString(JsonMap json, String key, String label) {
  final value = json[key];
  if (value is String && value.trim().isNotEmpty) return value;
  throw FormatException('$label is missing a valid "$key" value.');
}

String _requiredText(JsonMap json, String label) {
  final value = json['text'] ?? json['de'];
  if (value is String && value.trim().isNotEmpty) return value;
  throw FormatException('$label is missing a valid "text" value.');
}

List<T> _requiredList<T>(
    JsonMap json, String key, String label, T Function(Object?) parse) {
  final value = json[key];
  if (value is! List) {
    throw FormatException('$label must contain a "$key" list.');
  }
  return value.map(parse).toList(growable: false);
}

class LanguageSummary {
  const LanguageSummary({
    required this.id,
    required this.name,
    required this.nativeName,
    required this.base,
    required this.ttsLocale,
  });

  final String id;
  final String name;
  final String nativeName;
  final String base;
  final String ttsLocale;

  factory LanguageSummary.fromJson(Object? value) {
    final json = _asMap(value, 'Language index entry');
    return LanguageSummary(
      id: _requiredString(json, 'id', 'Language index entry'),
      name: _requiredString(json, 'name', 'Language index entry'),
      nativeName: _requiredString(json, 'nativeName', 'Language index entry'),
      base: _requiredString(json, 'base', 'Language index entry'),
      ttsLocale: _requiredString(json, 'ttsLocale', 'Language index entry'),
    );
  }
}

class AlphabetEntry {
  const AlphabetEntry({
    required this.character,
    required this.name,
    required this.hint,
    required this.example,
  });

  final String character;
  final String name;
  final String hint;
  final String example;

  factory AlphabetEntry.fromJson(Object? value) {
    final json = _asMap(value, 'Alphabet entry');
    return AlphabetEntry(
      character: _requiredString(json, 'char', 'Alphabet entry'),
      name: _requiredString(json, 'name', 'Alphabet entry'),
      hint: _requiredString(json, 'hint', 'Alphabet entry'),
      example: _requiredString(json, 'example', 'Alphabet entry'),
    );
  }
}

class PronunciationTip {
  const PronunciationTip(
      {required this.text, required this.english, required this.example});

  final String text;
  final String english;
  final String example;

  factory PronunciationTip.fromJson(Object? value) {
    final json = _asMap(value, 'Pronunciation tip');
    return PronunciationTip(
      text: _requiredText(json, 'Pronunciation tip'),
      english: _requiredString(json, 'en', 'Pronunciation tip'),
      example: _requiredString(json, 'example', 'Pronunciation tip'),
    );
  }
}

class WordEntry {
  const WordEntry({
    required this.text,
    required this.english,
    this.pronunciation = '',
    required this.example,
    required this.register,
  });

  final String text;
  final String english;
  final String pronunciation;
  final String example;
  final String register;

  factory WordEntry.fromJson(Object? value) {
    final json = _asMap(value, 'Word entry');
    return WordEntry(
      text: _requiredText(json, 'Word entry'),
      english: _requiredString(json, 'en', 'Word entry'),
      pronunciation: json['pronunciation'] is String
          ? json['pronunciation'] as String
          : '',
      example: _requiredString(json, 'example', 'Word entry'),
      register: _requiredString(json, 'register', 'Word entry'),
    );
  }
}

class WordCategory {
  const WordCategory(
      {required this.id, required this.title, required this.words});

  final String id;
  final String title;
  final List<WordEntry> words;

  factory WordCategory.fromJson(Object? value) {
    final json = _asMap(value, 'Word category');
    return WordCategory(
      id: _requiredString(json, 'id', 'Word category'),
      title: _requiredString(json, 'title', 'Word category'),
      words: _requiredList(json, 'words', 'Word category', WordEntry.fromJson),
    );
  }
}

class PhraseEntry {
  const PhraseEntry({
    required this.situation,
    required this.text,
    required this.english,
    this.pronunciation = '',
    required this.note,
    required this.register,
  });

  final String situation;
  final String text;
  final String english;
  final String pronunciation;
  final String note;
  final String register;

  factory PhraseEntry.fromJson(Object? value) {
    final json = _asMap(value, 'Phrase entry');
    return PhraseEntry(
      situation: _requiredString(json, 'situation', 'Phrase entry'),
      text: _requiredText(json, 'Phrase entry'),
      english: _requiredString(json, 'en', 'Phrase entry'),
      pronunciation: json['pronunciation'] is String
          ? json['pronunciation'] as String
          : '',
      note: _requiredString(json, 'note', 'Phrase entry'),
      register: _requiredString(json, 'register', 'Phrase entry'),
    );
  }
}

class LanguageData {
  const LanguageData({
    required this.id,
    required this.name,
    required this.nativeName,
    required this.base,
    required this.ttsLocale,
    required this.alphabet,
    required this.pronunciationTips,
    required this.categories,
    required this.phrases,
  });

  final String id;
  final String name;
  final String nativeName;
  final String base;
  final String ttsLocale;
  final List<AlphabetEntry> alphabet;
  final List<PronunciationTip> pronunciationTips;
  final List<WordCategory> categories;
  final List<PhraseEntry> phrases;

  factory LanguageData.fromJson(Object? value) {
    final json = _asMap(value, 'Language data');
    return LanguageData(
      id: _requiredString(json, 'id', 'Language data'),
      name: _requiredString(json, 'name', 'Language data'),
      nativeName: _requiredString(json, 'nativeName', 'Language data'),
      base: _requiredString(json, 'base', 'Language data'),
      ttsLocale: _requiredString(json, 'ttsLocale', 'Language data'),
      alphabet: _requiredList(
          json, 'alphabet', 'Language data', AlphabetEntry.fromJson),
      pronunciationTips: _requiredList(
        json,
        'pronunciationTips',
        'Language data',
        PronunciationTip.fromJson,
      ),
      categories: _requiredList(
          json, 'categories', 'Language data', WordCategory.fromJson),
      phrases:
          _requiredList(json, 'phrases', 'Language data', PhraseEntry.fromJson),
    );
  }
}
