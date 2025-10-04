import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/timeline_event.dart';

class TimelineService {
  // Get a reference to the Firestore collection
  final CollectionReference _eventsCollection =
      FirebaseFirestore.instance.collection('timelineEvents');

  // **KEY CHANGE**: Instead of a Future, we now return a Stream.
  // A Stream will automatically push new data to our app when it changes in the database.
  Stream<List<TimelineEvent>> getEvents() {
    return _eventsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // We cast the data to Map<String, dynamic>
        final data = doc.data() as Map<String, dynamic>;
        return TimelineEvent.fromFirestore(data);
      }).toList();
    });
  }
}

