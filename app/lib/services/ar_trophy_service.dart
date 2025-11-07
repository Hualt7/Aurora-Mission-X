import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/ar_trophy.dart';

class ArTrophyService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Save trophy to Firestore
  static Future<bool> saveTrophy(ArTrophy trophy) async {
    try {
      await _firestore
          .collection('ar_trophies')
          .doc(trophy.id)
          .set(trophy.toFirestore());
      return true;
    } catch (e) {
      print('Error saving trophy: $e');
      return false;
    }
  }

  /// Get user's trophies
  static Future<List<ArTrophy>> getUserTrophies(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('ar_trophies')
          .where('userId', isEqualTo: userId)
          .orderBy('unlockedAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ArTrophy.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting user trophies: $e');
      return [];
    }
  }

  /// Get placed trophies (for AR visualization)
  static Future<List<ArTrophy>> getPlacedTrophies(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('ar_trophies')
          .where('userId', isEqualTo: userId)
          .where('isPlaced', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => ArTrophy.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting placed trophies: $e');
      return [];
    }
  }

  /// Update trophy placement
  static Future<bool> updateTrophyPlacement(
    String trophyId,
    String anchorId,
    Map<String, dynamic> position,
  ) async {
    try {
      await _firestore.collection('ar_trophies').doc(trophyId).update({
        'anchorId': anchorId,
        'position': position,
        'isPlaced': true,
        'placedAt': Timestamp.fromDate(DateTime.now()),
      });
      return true;
    } catch (e) {
      print('Error updating trophy placement: $e');
      return false;
    }
  }

  /// Remove trophy from AR space
  static Future<bool> removeTrophyPlacement(String trophyId) async {
    try {
      await _firestore.collection('ar_trophies').doc(trophyId).update({
        'anchorId': null,
        'position': null,
        'isPlaced': false,
        'placedAt': null,
      });
      return true;
    } catch (e) {
      print('Error removing trophy placement: $e');
      return false;
    }
  }

  /// Save AR anchors locally for persistence
  static Future<void> saveAnchorData(
    String anchorId,
    Map<String, dynamic> data,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final anchorsJson = prefs.getString('ar_anchors') ?? '{}';
      final anchors = json.decode(anchorsJson) as Map<String, dynamic>;
      anchors[anchorId] = data;
      await prefs.setString('ar_anchors', json.encode(anchors));
    } catch (e) {
      print('Error saving anchor data: $e');
    }
  }

  /// Load AR anchors from local storage
  static Future<Map<String, dynamic>> loadAnchorData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final anchorsJson = prefs.getString('ar_anchors') ?? '{}';
      return json.decode(anchorsJson) as Map<String, dynamic>;
    } catch (e) {
      print('Error loading anchor data: $e');
      return {};
    }
  }

  /// Clear all local anchor data
  static Future<void> clearAnchorData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('ar_anchors');
    } catch (e) {
      print('Error clearing anchor data: $e');
    }
  }

  /// Award trophy to user
  static Future<String?> awardTrophy({
    required String userId,
    required String userName,
    required TrophyType type,
    required String title,
    required String description,
  }) async {
    try {
      final trophy = ArTrophy(
        id: '',
        userId: userId,
        userName: userName,
        type: type,
        title: title,
        description: description,
        unlockedAt: DateTime.now(),
      );

      final docRef = await _firestore
          .collection('ar_trophies')
          .add(trophy.toFirestore());

      return docRef.id;
    } catch (e) {
      print('Error awarding trophy: $e');
      return null;
    }
  }

  /// Check if user has specific trophy
  static Future<bool> hasTrophy(String userId, TrophyType type) async {
    try {
      final snapshot = await _firestore
          .collection('ar_trophies')
          .where('userId', isEqualTo: userId)
          .where('type', isEqualTo: type.index)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking trophy: $e');
      return false;
    }
  }
}
