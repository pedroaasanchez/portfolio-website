class PortfolioItem {
  final String id;
  final String title;
  final String description;
  final String? longDescription;
  final List<String> technologies;
  final String? repoUrl;
  final String? liveUrl;
  final String? imageUrl;
  final bool featured;

  PortfolioItem({
    required this.id,
    required this.title,
    required this.description,
    this.longDescription,
    required this.technologies,
    this.repoUrl,
    this.liveUrl,
    this.imageUrl,
    required this.featured,
  });

  /// From one entry of `projects:` in content.yaml.
  factory PortfolioItem.fromJson(Map json) {
    String? opt(String key) {
      final v = (json[key] ?? '').toString().trim();
      return v.isEmpty ? null : v;
    }

    return PortfolioItem(
      id: opt('id') ?? '',
      title: opt('title') ?? 'Untitled',
      description: opt('description') ?? '',
      longDescription: opt('summary'),
      technologies: json['technologies'] is List
          ? [for (final t in json['technologies']) '$t']
          : [],
      repoUrl: opt('repoUrl'),
      liveUrl: opt('liveUrl'),
      imageUrl: opt('imageUrl'),
      featured: json['featured'] == true,
    );
  }
}
