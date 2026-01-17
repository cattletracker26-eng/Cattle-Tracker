import 'package:cloud_firestore/cloud_firestore.dart';

class TrackingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Listen to real-time updates for a specific tracker
  Stream<DocumentSnapshot> getTrackerStream(String trackerId) {
    return _firestore.collection('trackers').doc(trackerId).snapshots();
  }

  /// Get all active trackers
  Stream<QuerySnapshot> getAllTrackersStream() {
    return _firestore.collection('trackers').snapshots();
  }
}
