class TimelineEvent {
  final String id;
  final String date;
  final String title;
  final String description;
  final String longDescription;
  final bool isWork;
  final List<String> skills;
  final List<Certificate> certificates;
  final List<String> websites;

  TimelineEvent({
    required this.id,
    required this.date,
    required this.title,
    required this.description,
    required this.longDescription,
    required this.isWork,
    required this.skills,
    required this.certificates,
    required this.websites,
  });

  // **KEY CHANGE**: We now use fromFirestore to handle potential data type issues
  factory TimelineEvent.fromFirestore(Map<String, dynamic> json) {
    return TimelineEvent(
      id: json['id'] ?? '',
      date: json['date'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      longDescription: json['longDescription'] ?? '',
      isWork: json['isWork'] ?? false,
      skills: List<String>.from(json['skills'] ?? []),
      certificates: (json['certificates'] as List? ?? [])
          .map((certJson) => Certificate.fromFirestore(certJson))
          .toList(),
      websites: List<String>.from(json['websites'] ?? []),
    );
  }

  // **KEY CHANGE**: Added toJson for writing data to Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'title': title,
      'description': description,
      'longDescription': longDescription,
      'isWork': isWork,
      'skills': skills,
      'certificates': certificates.map((cert) => cert.toJson()).toList(),
      'websites': websites,
    };
  }
}

class Certificate {
  final String name;
  final String grade;
  final String url;

  Certificate({required this.name, required this.grade, required this.url});

  factory Certificate.fromFirestore(Map<String, dynamic> json) {
    return Certificate(
      name: json['name'] ?? '',
      grade: json['grade'] ?? '',
      url: json['url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'grade': grade,
      'url': url,
    };
  }
}

