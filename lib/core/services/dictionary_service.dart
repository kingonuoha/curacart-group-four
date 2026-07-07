import 'dart:convert';

import 'package:http/http.dart' as http;

class DictionaryResult {
  final String word;
  final String phonetic;
  final List<String> definitions;
  final String partOfSpeech;

  const DictionaryResult({
    required this.word,
    this.phonetic = '',
    required this.definitions,
    this.partOfSpeech = '',
  });
}

class DictionaryService {
  static const _baseUrl = 'https://api.dictionaryapi.dev/api/v2/entries/en';

  static const _timeout = Duration(seconds: 8);

  Future<DictionaryResult?> fetchDefinition(String word) async {
    try {
      final uri = Uri.parse('$_baseUrl/${Uri.encodeComponent(word)}');
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as List<dynamic>;
      if (data.isEmpty) return null;

      final entry = data[0] as Map<String, dynamic>;
      final meanings = entry['meanings'] as List<dynamic>? ?? [];
      final definitions = <String>[];
      String partOfSpeech = '';

      for (final meaning in meanings) {
        final m = meaning as Map<String, dynamic>;
        if (partOfSpeech.isEmpty) {
          partOfSpeech = m['partOfSpeech'] as String? ?? '';
        }
        final defs = m['definitions'] as List<dynamic>? ?? [];
        for (final def in defs) {
          final d = def as Map<String, dynamic>;
          final definition = d['definition'] as String?;
          if (definition != null) {
            definitions.add(definition);
            if (definitions.length >= 3) break;
          }
        }
        if (definitions.length >= 3) break;
      }

      if (definitions.isEmpty) return null;

      return DictionaryResult(
        word: entry['word'] as String? ?? word,
        phonetic: entry['phonetic'] as String? ?? '',
        definitions: definitions,
        partOfSpeech: partOfSpeech,
      );
    } catch (_) {
      return null;
    }
  }
}
