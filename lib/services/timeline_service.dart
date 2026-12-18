import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/timeline_event.dart';

class TimelineService {
  final CollectionReference _eventsCollection =
      FirebaseFirestore.instance.collection('timelineEvents');

  Stream<List<TimelineEvent?>> getEvents() {
    return _eventsCollection
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        try {
          final data = doc.data() as Map<String, dynamic>;
          return TimelineEvent.fromJson(data);
        } catch (e) {
          print('Error parsing document ${doc.id}: $e');
          return null;
        }
      }).toList();
    });
  }

  Future<TimelineEvent?> getEvent(String id) async {
    final doc = await _eventsCollection.doc(id).get();
    final data = doc.data() as Map<String, dynamic>?;
    return data == null ? null : TimelineEvent.fromJson(data);
  }
}
