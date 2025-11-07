import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/custom_mission.dart';

class CustomMissionService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Save a custom mission
  static Future<String?> saveMission(CustomMission mission) async {
    try {
      final docRef = await _firestore
          .collection('custom_missions')
          .add(mission.toFirestore());
      return docRef.id;
    } catch (e) {
      print('Error saving custom mission: $e');
      return null;
    }
  }

  /// Get custom missions by creator
  static Future<List<CustomMission>> getMissionsByCreator(String creatorId) async {
    try {
      final snapshot = await _firestore
          .collection('custom_missions')
          .where('creatorId', isEqualTo: creatorId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => CustomMission.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting user missions: $e');
      return [];
    }
  }

  /// Get public missions (community)
  static Future<List<CustomMission>> getPublicMissions({
    int limit = 20,
    String? tag,
  }) async {
    try {
      Query query = _firestore
          .collection('custom_missions')
          .where('isPublic', isEqualTo: true);

      if (tag != null) {
        query = query.where('tags', arrayContains: tag);
      }

      final snapshot = await query
          .orderBy('playCount', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => CustomMission.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting public missions: $e');
      return [];
    }
  }

  /// Get popular missions
  static Future<List<CustomMission>> getPopularMissions(int limit) async {
    try {
      final snapshot = await _firestore
          .collection('custom_missions')
          .where('isPublic', isEqualTo: true)
          .orderBy('likeCount', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => CustomMission.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting popular missions: $e');
      return [];
    }
  }

  /// Search missions by title
  static Future<List<CustomMission>> searchMissions(String query) async {
    try {
      final snapshot = await _firestore
          .collection('custom_missions')
          .where('isPublic', isEqualTo: true)
          .orderBy('title')
          .get();

      // Client-side filtering (Firestore doesn't support case-insensitive contains)
      return snapshot.docs
          .map((doc) => CustomMission.fromFirestore(doc))
          .where((mission) =>
              mission.title.toLowerCase().contains(query.toLowerCase()) ||
              mission.description.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      print('Error searching missions: $e');
      return [];
    }
  }

  /// Increment play count
  static Future<void> incrementPlayCount(String missionId) async {
    try {
      await _firestore.collection('custom_missions').doc(missionId).update({
        'playCount': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error incrementing play count: $e');
    }
  }

  /// Like a mission
  static Future<void> likeMission(String missionId) async {
    try {
      await _firestore.collection('custom_missions').doc(missionId).update({
        'likeCount': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error liking mission: $e');
    }
  }

  /// Delete a mission
  static Future<bool> deleteMission(String missionId) async {
    try {
      await _firestore.collection('custom_missions').doc(missionId).delete();
      return true;
    } catch (e) {
      print('Error deleting mission: $e');
      return false;
    }
  }

  /// Update mission visibility
  static Future<bool> updateVisibility(String missionId, bool isPublic) async {
    try {
      await _firestore.collection('custom_missions').doc(missionId).update({
        'isPublic': isPublic,
      });
      return true;
    } catch (e) {
      print('Error updating visibility: $e');
      return false;
    }
  }

  /// Get mission by ID
  static Future<CustomMission?> getMissionById(String missionId) async {
    try {
      final doc = await _firestore
          .collection('custom_missions')
          .doc(missionId)
          .get();

      if (!doc.exists) return null;
      return CustomMission.fromFirestore(doc);
    } catch (e) {
      print('Error getting mission: $e');
      return null;
    }
  }
}
