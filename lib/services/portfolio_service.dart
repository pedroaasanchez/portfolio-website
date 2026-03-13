import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_website/models/portfolio_item.dart';

class PortfolioService {
  final CollectionReference _eventsCollection =
      FirebaseFirestore.instance.collection('portFolioItems');

  Stream<List<PortfolioItem?>> getItems() {
    return _eventsCollection
        .orderBy('lastUpdate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        try {
          final data = doc.data() as Map<String, dynamic>;
          return PortfolioItem.fromJson(data);
        } catch (e) {
          print('Error parsing document ${doc.id}: $e');
          return null;
        }
      }).toList();
    });
  }
}