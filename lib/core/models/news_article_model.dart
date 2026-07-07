class NewsArticle {
  final String title;
  final String description;
  final String url;
  final String? imageUrl;
  final String? sourceName;
  final DateTime? publishedAt;

  const NewsArticle({
    required this.title,
    this.description = '',
    this.url = '',
    this.imageUrl,
    this.sourceName,
    this.publishedAt,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      url: json['url'] as String? ?? '',
      imageUrl: json['urlToImage'] as String?,
      sourceName: (json['source'] as Map<String, dynamic>?)?
          ['name'] as String?,
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'] as String)
          : null,
    );
  }
}
