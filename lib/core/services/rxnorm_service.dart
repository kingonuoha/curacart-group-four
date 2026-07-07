import 'dart:convert';

import 'package:http/http.dart' as http;

class RxNormDrug {
  final String rxcui;
  final String name;
  final String synonym;
  final String tty;

  const RxNormDrug({
    required this.rxcui,
    required this.name,
    this.synonym = '',
    this.tty = '',
  });
}

class RxNormResult {
  final List<RxNormDrug> drugs;

  const RxNormResult({required this.drugs});

  bool get isEmpty => drugs.isEmpty;
}

class RxNormService {
  static const _baseUrl = 'https://rxnav.nlm.nih.gov/REST';
  static const _timeout = Duration(seconds: 10);

  Future<RxNormResult?> fetchDrug(String name) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/drugs?name=${Uri.encodeComponent(name)}&format=json',
      );
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      const group = 'drugGroup';
      if (!data.containsKey(group)) return null;

      final drugGroup = data[group] as Map<String, dynamic>;
      final concepts = drugGroup['conceptGroup'] as List<dynamic>?;

      if (concepts == null || concepts.isEmpty) {
        return const RxNormResult(drugs: []);
      }

      final drugs = <RxNormDrug>[];

      for (final group in concepts) {
        final g = group as Map<String, dynamic>;
        final props = g['conceptProperties'] as List<dynamic>?;
        if (props == null) continue;

        for (final prop in props) {
          final p = prop as Map<String, dynamic>;
          drugs.add(RxNormDrug(
            rxcui: p['rxcui'] as String? ?? '',
            name: p['name'] as String? ?? '',
            synonym: p['synonym'] as String? ?? '',
            tty: p['tty'] as String? ?? '',
          ));
        }
      }

      return RxNormResult(drugs: drugs);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchDrugDetails(String rxcui) async {
    try {
      final uri = Uri.parse('$_baseUrl/rxcui/$rxcui/property?format=json');
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) return null;

      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
