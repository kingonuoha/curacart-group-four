import 'dart:convert';

import 'package:http/http.dart' as http;

class CountryInfo {
  final String code;
  final String name;
  final String flagUrl;

  const CountryInfo({
    required this.code,
    required this.name,
    required this.flagUrl,
  });
}

class CountryService {
  static const _namesUrl = 'http://country.io/names.json';
  static const _flagBase = 'https://flagsapi.com';

  static const _timeout = Duration(seconds: 8);

  Future<Map<String, String>> fetchCountryNames() async {
    try {
      final response = await http.get(Uri.parse(_namesUrl)).timeout(_timeout);
      if (response.statusCode != 200) return {};
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data.map((k, v) => MapEntry(k, v as String));
    } catch (_) {
      return {};
    }
  }

  static String flagUrlFor(String countryCode, {int size = 64}) {
    return '$_flagBase/$countryCode/flat/$size.png';
  }

  Future<List<CountryInfo>> fetchAllCountries() async {
    final names = await fetchCountryNames();
    return names.entries.map((e) {
      return CountryInfo(
        code: e.key,
        name: e.value,
        flagUrl: flagUrlFor(e.key),
      );
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }
}
