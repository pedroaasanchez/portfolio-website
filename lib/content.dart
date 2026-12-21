import 'package:flutter/services.dart' show rootBundle;
import 'package:yaml/yaml.dart';

import 'models/portfolio_item.dart';
import 'models/timeline_event.dart';

/// Everything about the site's owner, read once at startup from
/// content/content.yaml (gitignored; see content.example.yaml).
class SiteContent {
  static late Map _data;

  static Future<void> loadAsset() async =>
      load(await rootBundle.loadString('content/content.yaml'));

  static void load(String yaml) {
    _data = loadYaml(yaml) as Map;
    experience = [
      for (final e in _list(_data['experience'])) TimelineEvent.fromJson(e)
    ]..sort((a, b) => b.startDate.compareTo(a.startDate));
    projects = [
      for (final p in _list(_data['projects'])) PortfolioItem.fromJson(p)
    ];
  }

  static late List<TimelineEvent> experience;
  static late List<PortfolioItem> projects;

  static String _s(String section, String key) =>
      ((_data[section] as Map?)?[key] ?? '').toString().trim();
  static List _list(dynamic v) => v is List ? v : const [];

  static String get displayName => _s('site', 'name');
  static String get siteTitle => '$displayName — Portfolio';
  static String get heroTagline => _s('site', 'tagline');
  static String get cvUrl => _s('site', 'cvUrl');
  static String get aboutMeBio => (_data['about'] ?? '').toString().trim();

  static String get contactIntro => _s('contact', 'intro');
  static String get email => _s('contact', 'email');
  static String get emailUri => 'mailto:$email';
  static String get phoneDisplay => _s('contact', 'phone');
  static String get phoneUri =>
      'tel:${phoneDisplay.replaceAll(RegExp(r'[^0-9+]'), '')}';
  static String get githubUrl => _s('contact', 'github');
  static String get linkedinUrl => _s('contact', 'linkedin');

  static String get fullLegalName => _s('legal', 'fullName');
  static List<String> get addressLines => [
        for (final l in _list((_data['legal'] as Map?)?['address'])) '$l'
      ];
  static String get supervisoryAuthority =>
      _s('legal', 'supervisoryAuthority');
}
