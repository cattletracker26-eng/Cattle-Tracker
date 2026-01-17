import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore service for cattle and activity data
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ CATTLE OPERATIONS ============

  /// Get all cattle (Global access for shared fleet management)
  Stream<QuerySnapshot> getCattleStream() {
    return _firestore.collection('cattle').snapshots();
  }

  /// Get single cattle by ID
  Future<DocumentSnapshot> getCattle(String cattleId) {
    return _firestore.collection('cattle').doc(cattleId).get();
  }

  /// Add new cattle
  Future<DocumentReference> addCattle({
    required String ownerId,
    required String name,
    required String tagId,
    required String age,
    required String sex,
    String? imageBase64,
    double? latitude,
    double? longitude,
  }) async {
    final docRef = await _firestore.collection('cattle').add({
      'ownerId': ownerId,
      'name': name,
      'tagId': tagId,
      'age': age,
      'sex': sex,
      'image': imageBase64,
      'latitude': latitude ?? 0.0,
      'longitude': longitude ?? 0.0,
      'status': 'Inside',
      'lastSeen': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Log the activity
    await logActivity(
      userId: ownerId,
      cattleId: docRef.id,
      action: 'cattle_added',
      description: 'Added cattle: $name (Tag: $tagId)',
    );

    return docRef;
  }

  /// Update cattle location
  Future<void> updateCattleLocation({
    required String cattleId,
    required double latitude,
    required double longitude,
    required String status,
    required String ownerId,
  }) async {
    await _firestore.collection('cattle').doc(cattleId).update({
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'lastSeen': FieldValue.serverTimestamp(),
    });

    // Log if status changed to outside
    if (status == 'Outside') {
      await logActivity(
        userId: ownerId,
        cattleId: cattleId,
        action: 'geofence_breach',
        description: 'Cattle left the geofence zone!',
      );
    }
  }

  /// Delete cattle
  Future<void> deleteCattle(String cattleId, String ownerId) async {
    final cattle = await getCattle(cattleId);
    final cattleData = cattle.data() as Map<String, dynamic>?;

    await _firestore.collection('cattle').doc(cattleId).delete();

    await logActivity(
      userId: ownerId,
      cattleId: cattleId,
      action: 'cattle_deleted',
      description: 'Deleted cattle: ${cattleData?['name'] ?? 'Unknown'}',
    );
  }

  // ============ ACTIVITY LOG OPERATIONS ============

  /// Log an activity
  Future<void> logActivity({
    required String userId,
    String? cattleId,
    required String action,
    required String description,
  }) async {
    await _firestore.collection('activity_logs').add({
      'userId': userId,
      'cattleId': cattleId,
      'action': action,
      'description': description,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Get activity logs for a user
  Stream<QuerySnapshot> getActivityLogsStream(String userId, {int limit = 50}) {
    return _firestore
        .collection('activity_logs')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Get recent activity logs
  Future<List<QueryDocumentSnapshot>> getRecentActivityLogs(
    String userId, {
    int limit = 10,
  }) async {
    final snapshot = await _firestore
        .collection('activity_logs')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs;
  }

  /// Get activity logs for a specific cattle
  Stream<QuerySnapshot> getCattleLogsStream(String cattleId, {int limit = 50}) {
    return _firestore
        .collection('activity_logs')
        .where('cattleId', isEqualTo: cattleId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots();
  }

  // ============ GEOFENCE SETTINGS ============

  /// Get geofence settings for user
  Future<Map<String, dynamic>?> getGeofenceSettings(String userId) async {
    final doc = await _firestore
        .collection('geofence_settings')
        .doc(userId)
        .get();
    return doc.data();
  }

  /// Update geofence settings
  Future<void> updateGeofenceSettings({
    required String userId,
    required double centerLat,
    required double centerLng,
    required double radius,
  }) async {
    await _firestore.collection('geofence_settings').doc(userId).set({
      'centerLat': centerLat,
      'centerLng': centerLng,
      'radius': radius,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await logActivity(
      userId: userId,
      action: 'geofence_updated',
      description: 'Geofence settings updated',
    );
  }
}
