import 'dart:convert';
import 'package:http/http.dart' as http;

class GeoLocation {
  final String country;
  final String countryCode;
  final String city;
  final String timezone;

  const GeoLocation({
    required this.country,
    required this.countryCode,
    this.city = '',
    this.timezone = '',
  });
}

class GeolocationService {
  static const _url = 'http://ip-api.com/json/';
  static const _timeout = Duration(seconds: 8);

  Future<GeoLocation?> fetchLocation() async {
    try {
      final response = await http.get(Uri.parse(_url)).timeout(_timeout);
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] == 'fail') return null;
      return GeoLocation(
        country: data['country'] as String? ?? '',
        countryCode: (data['countryCode'] as String? ?? '').toLowerCase(),
        city: data['city'] as String? ?? '',
        timezone: data['timezone'] as String? ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}
