import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/news_article_model.dart';

class NewsService {
  static const _baseUrl = 'https://newsapi.org/v2';
  static const _apiKey = 'c243561404294423acef08e7673bf531';
  static const _timeout = Duration(seconds: 10);

  Future<List<NewsArticle>> fetchHealthNews({int pageSize = 5}) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/everything?q=health+nigeria&language=en&sortBy=publishedAt&pageSize=$pageSize&apiKey=$_apiKey',
      );
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final articles = data['articles'] as List<dynamic>?;

      if (articles == null || articles.isEmpty) return [];

      return articles
          .map((a) => NewsArticle.fromJson(a as Map<String, dynamic>))
          .where((a) => a.title.isNotEmpty)
          .take(pageSize)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
