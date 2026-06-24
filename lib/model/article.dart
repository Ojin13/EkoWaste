class Article {
  final String title;
  final String content;
  final String? imageUrl;
  final String? subtitle;

  Article({
    required this.title,
    required this.content,
    this.imageUrl,
    this.subtitle,
  });
}
