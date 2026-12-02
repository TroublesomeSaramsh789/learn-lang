import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/language_data.dart';

class LanguageRepository {
  Future<List<LanguageSummary>> loadLanguages() async {
    try {
      final raw = await rootBundle.loadString('assets/languages/index.json');
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('The language index must be a list.');
      }
      return decoded.map(LanguageSummary.fromJson).toList(growable: false);
    } on FormatException {
      rethrow;
    } on FlutterError catch (error) {
      throw FormatException('Could not load the language index: ${error.message}');
    }
  }

  Future<LanguageData> loadLanguage(String id) async {
    if (!RegExp(r'^[a-z]{2,5}$').hasMatch(id)) {
      throw const FormatException('The language identifier is invalid.');
    }
    try {
      final raw = await rootBundle.loadString('assets/languages/$id.json');
      final language = LanguageData.fromJson(jsonDecode(raw));
      if (language.id != id) {
        throw FormatException('Language file "$id.json" contains id "${language.id}".');
      }
      return language;
    } on FormatException {
      rethrow;
    } on FlutterError catch (error) {
      throw FormatException('Could not load ${id.toUpperCase()} content: ${error.message}');
    }
  }
}
