import 'package:cloud_firestore/cloud_firestore.dart';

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
  final Timestamp lastUpdate;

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
    required this.lastUpdate,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    List<String> safeStringList(dynamic list) =>
        list is List ? list.whereType<String>().toList() : [];

    return PortfolioItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled',
      description: json['description'] as String? ?? '',
      longDescription: json['longDescription'] as String?,
      technologies: safeStringList(json['technologies']),
      repoUrl: json['repoUrl'] as String?,
      liveUrl: json['liveUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
      featured: json['featured'] as bool? ?? false,
      lastUpdate: json['lastUpdate'] as Timestamp? ?? Timestamp.now(),
    );
  }
}
