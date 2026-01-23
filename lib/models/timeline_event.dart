import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// Certificate model remains the same
class Certificate {
  final String name;
  final String url;
  final String grade;

  Certificate({required this.name, required this.url, required this.grade});

  factory Certificate.fromJson(Map<String, dynamic> json) {
    return Certificate(
      name: json['name'] as String? ?? '',
      url: json['url'] as String? ?? '',
      grade: json['grade'] as String? ?? '',
    );
  }
}

class TimelineEvent {
  final String id;
  final Timestamp startDate;
  final Timestamp? endDate; // Nullable for ongoing/single-date events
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
    final startDateTime = startDate.toDate();
    final endDateTime = endDate?.toDate();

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


  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    List<String> safeStringListCast(dynamic list) => (list is List) ? list.whereType<String>().toList() : [];
    List<Certificate> safeCertificateListCast(dynamic list) => (list is List) ? list.whereType<Map<String, dynamic>>().map((certJson) => Certificate.fromJson(certJson)).toList() : [];

    return TimelineEvent(
      id: json['id'] as String? ?? '',
      startDate: json['startDate'] as Timestamp? ?? Timestamp.now(),
      endDate: json['endDate'] as Timestamp?,
      title: json['title'] as String? ?? 'Invalid Title',
      description: json['description'] as String? ?? 'Invalid Description',
      longDescription: json['longDescription'] as String? ?? '',
      isWork: json['isWork'] as bool? ?? false,
      skills: safeStringListCast(json['skills']),
      certificates: safeCertificateListCast(json['certificates']),
      websites: safeStringListCast(json['websites']),
    );
  }
}