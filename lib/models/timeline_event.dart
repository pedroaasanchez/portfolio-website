import 'package:intl/intl.dart';

class Certificate {
  final String name;
  final String url;
  final String grade;

  Certificate({required this.name, required this.url, required this.grade});

  factory Certificate.fromJson(Map json) {
    return Certificate(
      name: '${json['name'] ?? ''}',
      url: '${json['url'] ?? ''}',
      grade: '${json['grade'] ?? ''}',
    );
  }
}

class TimelineEvent {
  final String id;
  final DateTime startDate;
  final DateTime? endDate; // Nullable for ongoing/single-date events
  final String title;
  final String description;
  final String longDescription;
  final bool isWork;
  final List<String> skills;
  final List<Certificate> certificates;
  final List<String> websites;

  TimelineEvent({
    required this.id,
    required this.startDate,
    this.endDate,
    required this.title,
    required this.description,
    required this.longDescription,
    required this.isWork,
    required this.skills,
    required this.certificates,
    required this.websites,
  });

  /// --- DYNAMIC GETTER FOR DISPLAY DATE ---
  /// This getter contains all the logic to format the start and end dates
  /// into a user-friendly string.
  String get displayDate {
    final startDateTime = startDate;
    final endDateTime = endDate;

    // Ongoing event (no end date)
    if (endDateTime == null) {
      // Check if it's a single year event like a certificate
      if (startDateTime.month == 1 && startDateTime.day == 1) {
          final now = DateTime.now();
          if (startDateTime.year < now.year) {
            return DateFormat('yyyy').format(startDateTime);
          }
      }
      if (isWork) {
        return 'Since ${DateFormat('MMM yyyy').format(startDateTime)}';
      } else {
        return DateFormat('MMM yyyy').format(startDateTime);
      }
    }

    // Event within a single year
    if (startDateTime.year == endDateTime.year) {
      // Event within a single month
      if (startDateTime.month == endDateTime.month) {
        return DateFormat('MMM yyyy').format(startDateTime);
      }
      // Event spanning multiple months in the same year
      return '${DateFormat('MMM').format(startDateTime)} - ${DateFormat('MMM yyyy').format(endDateTime)}';
    }

    // Event spanning multiple years
    return '${DateFormat('MMM yyyy').format(startDateTime)} - ${DateFormat('MMM yyyy').format(endDateTime)}';
  }


  /// From one entry of `experience:` in content.yaml.
  factory TimelineEvent.fromJson(Map json) {
    List<String> strings(dynamic v) =>
        v is List ? [for (final x in v) '$x'] : [];
    String str(String key) => (json[key] ?? '').toString().trim();

    return TimelineEvent(
      id: str('id'),
      startDate: parseContentDate(str('start')) ?? DateTime(1970),
      endDate: parseContentDate(str('end')),
      title: str('title'),
      description: str('organization'),
      longDescription: str('summary'),
      isWork: str('type') == 'work',
      skills: strings(json['skills']),
      certificates: [
        for (final c in json['certificates'] is List ? json['certificates'] : [])
          if (c is Map) Certificate.fromJson(c)
      ],
      websites: strings(json['links']),
    );
  }
}

/// Parses YYYY, YYYY-MM or YYYY-MM-DD; null when empty.
DateTime? parseContentDate(String s) {
  if (s.isEmpty) return null;
  final parts = s.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts.length > 1 ? parts[1] : 1,
      parts.length > 2 ? parts[2] : 1);
}
