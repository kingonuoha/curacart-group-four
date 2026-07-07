import 'dart:convert';

import 'package:http/http.dart' as http;

class PexelsPhoto {
  final int id;
  final String src;
  final String photographer;
  final String alt;

  const PexelsPhoto({
    required this.id,
    required this.src,
    this.photographer = '',
    this.alt = '',
  });
}

class PexelsService {
  static const _baseUrl = 'https://api.pexels.com/v1';
  static const _apiKey =
      'Tc3xgLhiV5r76l8wXcxHrhUvWQ2xF8Gnkk5F3NsanWYLDviG2c6WvdDd';

  static const _timeout = Duration(seconds: 10);

  final Map<String, String> _headers = {
    'Authorization': _apiKey,
  };

  Future<String?> searchImage(String query, {String? size}) async {
    try {
      var uri = '$_baseUrl/search?query=${Uri.encodeComponent(query)}&per_page=1';
      if (size != null) uri += '&size=$size';
      final response =
          await http.get(Uri.parse(uri), headers: _headers).timeout(_timeout);

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final photos = data['photos'] as List<dynamic>?;

      if (photos == null || photos.isEmpty) return null;

      final photo = photos[0] as Map<String, dynamic>;
      final src = photo['src'] as Map<String, dynamic>;

      return src['medium'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<List<PexelsPhoto>> searchImages(String query,
      {int perPage = 5}) async {
    try {
      final uri =
          '$_baseUrl/search?query=${Uri.encodeComponent(query)}&per_page=$perPage';
      final response =
          await http.get(Uri.parse(uri), headers: _headers).timeout(_timeout);

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final photos = data['photos'] as List<dynamic>?;

      if (photos == null || photos.isEmpty) return [];

      return photos.map((p) {
        final photo = p as Map<String, dynamic>;
        final src = photo['src'] as Map<String, dynamic>;
        return PexelsPhoto(
          id: photo['id'] as int,
          src: src['medium'] as String? ?? '',
          photographer: photo['photographer'] as String? ?? '',
          alt: photo['alt'] as String? ?? '',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
