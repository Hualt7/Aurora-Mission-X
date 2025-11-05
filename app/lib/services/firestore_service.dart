import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_auth_service.dart';
import '../models/medal.dart';
import '../models/mission_stats.dart';
import '../models/ar_hotspot.dart';
import 'dart:convert';

/// Service for Firestore data storage
class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Collection references
  static String get _usersCollection => 'users';
  static String get _missionsCollection => 'missions';
  static String get _leaderboardCollection => 'leaderboard';
  static String get _chatHistoryCollection => 'chat_history';
  static String get _arHotspotsCollection => 'ar_hotspots';
  
  /// Get current user's document reference
  static DocumentReference<Map<String, dynamic>>? get _userDoc {
    final userId = FirebaseAuthService.userId;
    if (userId == null) return null;
    return _firestore.collection(_usersCollection).doc(userId);
  }
  
  // ========== USER PROFILE ==========
  
  /// Create or update user profile
  static Future<void> createUserProfile({
    required String userId,
    required String email,
    String? displayName,
  }) async {
    try {
      await _firestore.collection(_usersCollection).doc(userId).set({
        'email': email,
        'displayName': displayName ?? 'Cadet',
        'createdAt': FieldValue.serverTimestamp(),
        'lastActive': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      print('✅ User profile created/updated for $userId');
    } catch (e) {
      print('❌ Error creating user profile: $e');
      throw Exception('Failed to create user profile');
    }
  }
  
  /// Get user profile
  static Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final doc = await _userDoc?.get();
      return doc?.data();
    } catch (e) {
      print('❌ Error getting user profile: $e');
      return null;
    }
  }
  
  /// Update last active timestamp
  static Future<void> updateLastActive() async {
    try {
      await _userDoc?.update({
        'lastActive': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('⚠️ Error updating last active: $e');
    }
  }
  
  // ========== MISSION STATS ==========
  
  /// Save mission stats to Firestore
  static Future<void> saveMissionStats(int stage, MissionStats stats) async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot save mission stats');
      return;
    }
    
    try {
      await _userDoc!
          .collection(_missionsCollection)
          .doc('stage_$stage')
          .set(stats.toJson(), SetOptions(merge: true));
      print('✅ Saved mission stats for stage $stage');
    } catch (e) {
      print('❌ Error saving mission stats: $e');
      throw Exception('Failed to save mission stats');
    }
  }
  
  /// Get mission stats from Firestore
  static Future<MissionStats?> getMissionStats(int stage) async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot get mission stats');
      return null;
    }
    
    try {
      final doc = await _userDoc!
          .collection(_missionsCollection)
          .doc('stage_$stage')
          .get();
      
      if (doc.exists && doc.data() != null) {
        return MissionStats.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      print('❌ Error getting mission stats: $e');
      return null;
    }
  }
  
  /// Get all mission stats for current user
  static Future<Map<int, MissionStats>> getAllMissionStats() async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot get all mission stats');
      return {};
    }
    
    try {
      final snapshot = await _userDoc!
          .collection(_missionsCollection)
          .get();
      
      final stats = <int, MissionStats>{};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final missionStats = MissionStats.fromJson(data);
        stats[missionStats.stage] = missionStats;
      }
      
      print('✅ Loaded ${stats.length} mission stats');
      return stats;
    } catch (e) {
      print('❌ Error getting all mission stats: $e');
      return {};
    }
  }
  
  // ========== LEADERBOARD ==========
  
  /// Submit score to global leaderboard
  static Future<void> submitLeaderboardScore({
    required int stage,
    required double score,
    required String playerName,
  }) async {
    final userId = FirebaseAuthService.userId;
    if (userId == null) {
      print('⚠️ No user signed in, cannot submit leaderboard score');
      return;
    }
    
    try {
      await _firestore.collection(_leaderboardCollection).add({
        'userId': userId,
        'playerName': playerName,
        'stage': stage,
        'score': score,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('✅ Submitted leaderboard score: $score for stage $stage');
    } catch (e) {
      print('❌ Error submitting leaderboard score: $e');
      throw Exception('Failed to submit leaderboard score');
    }
  }
  
  /// Get top leaderboard scores for a stage
  static Future<List<Map<String, dynamic>>> getLeaderboardScores({
    int? stage,
    int limit = 10,
  }) async {
    try {
      Query query = _firestore.collection(_leaderboardCollection);
      
      if (stage != null) {
        query = query.where('stage', isEqualTo: stage);
      }
      
      query = query.orderBy('score', descending: true).limit(limit);
      
      final snapshot = await query.get();
      return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print('❌ Error getting leaderboard scores: $e');
      return [];
    }
  }
  
  // ========== CHAT HISTORY ==========
  
  /// Save chat message to Firestore
  static Future<void> saveChatMessage({
    required String speaker,
    required String text,
    required bool fromAurora,
    String? stageId,
  }) async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot save chat message');
      return;
    }
    
    try {
      await _userDoc!.collection(_chatHistoryCollection).add({
        'speaker': speaker,
        'text': text,
        'fromAurora': fromAurora,
        'stageId': stageId,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('✅ Saved chat message');
    } catch (e) {
      print('❌ Error saving chat message: $e');
    }
  }
  
  /// Get chat history from Firestore
  static Future<List<Map<String, dynamic>>> getChatHistory({
    String? stageId,
    int limit = 50,
  }) async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot get chat history');
      return [];
    }
    
    try {
      Query query = _userDoc!.collection(_chatHistoryCollection);
      
      if (stageId != null) {
        query = query.where('stageId', isEqualTo: stageId);
      }
      
      query = query.orderBy('timestamp', descending: false).limit(limit);
      
      final snapshot = await query.get();
      return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print('❌ Error getting chat history: $e');
      return [];
    }
  }
  
  /// Clear all chat history for current user
  static Future<void> clearChatHistory() async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot clear chat history');
      return;
    }
    
    try {
      final snapshot = await _userDoc!.collection(_chatHistoryCollection).get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      print('✅ Cleared chat history');
    } catch (e) {
      print('❌ Error clearing chat history: $e');
    }
  }
  
  // ========== SETTINGS ==========
  
  /// Save user settings to Firestore
  static Future<void> saveSettings(Map<String, dynamic> settings) async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot save settings');
      return;
    }
    
    try {
      await _userDoc!.set({
        'settings': settings,
      }, SetOptions(merge: true));
      print('✅ Saved settings');
    } catch (e) {
      print('❌ Error saving settings: $e');
      throw Exception('Failed to save settings');
    }
  }
  
  /// Get user settings from Firestore
  static Future<Map<String, dynamic>?> getSettings() async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot get settings');
      return null;
    }

    try {
      final doc = await _userDoc!.get();
      return doc.data()?['settings'] as Map<String, dynamic>?;
    } catch (e) {
      print('❌ Error getting settings: $e');
      return null;
    }
  }

  // ========== AR HOTSPOTS ==========

  /// Save AR hotspot to Firestore
  static Future<void> saveArHotspot(ArHotspot hotspot) async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot save AR hotspot');
      return;
    }

    try {
      await _userDoc!
          .collection(_arHotspotsCollection)
          .doc(hotspot.id)
          .set(hotspot.toJson(), SetOptions(merge: true));
      print('✅ Saved AR hotspot: ${hotspot.title}');
    } catch (e) {
      print('❌ Error saving AR hotspot: $e');
      throw Exception('Failed to save AR hotspot');
    }
  }

  /// Save multiple AR hotspots at once
  static Future<void> saveArHotspots(List<ArHotspot> hotspots) async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot save AR hotspots');
      return;
    }

    try {
      final batch = _firestore.batch();
      for (var hotspot in hotspots) {
        final docRef = _userDoc!.collection(_arHotspotsCollection).doc(hotspot.id);
        batch.set(docRef, hotspot.toJson(), SetOptions(merge: true));
      }
      await batch.commit();
      print('✅ Saved ${hotspots.length} AR hotspots');
    } catch (e) {
      print('❌ Error saving AR hotspots: $e');
      throw Exception('Failed to save AR hotspots');
    }
  }

  /// Load all AR hotspots from Firestore
  static Future<List<ArHotspot>> loadArHotspots() async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot load AR hotspots');
      return [];
    }

    try {
      final snapshot = await _userDoc!
          .collection(_arHotspotsCollection)
          .get();

      final hotspots = <ArHotspot>[];
      for (var doc in snapshot.docs) {
        try {
          hotspots.add(ArHotspot.fromJson(doc.data()));
        } catch (e) {
          print('⚠️ Error parsing hotspot ${doc.id}: $e');
        }
      }

      print('✅ Loaded ${hotspots.length} AR hotspots');
      return hotspots;
    } catch (e) {
      print('❌ Error loading AR hotspots: $e');
      return [];
    }
  }

  /// Delete an AR hotspot
  static Future<void> deleteArHotspot(String hotspotId) async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot delete AR hotspot');
      return;
    }

    try {
      await _userDoc!
          .collection(_arHotspotsCollection)
          .doc(hotspotId)
          .delete();
      print('✅ Deleted AR hotspot: $hotspotId');
    } catch (e) {
      print('❌ Error deleting AR hotspot: $e');
      throw Exception('Failed to delete AR hotspot');
    }
  }

  /// Clear all AR hotspots
  static Future<void> clearArHotspots() async {
    if (_userDoc == null) {
      print('⚠️ No user signed in, cannot clear AR hotspots');
      return;
    }

    try {
      final snapshot = await _userDoc!.collection(_arHotspotsCollection).get();
      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      print('✅ Cleared all AR hotspots');
    } catch (e) {
      print('❌ Error clearing AR hotspots: $e');
      throw Exception('Failed to clear AR hotspots');
    }
  }
}

