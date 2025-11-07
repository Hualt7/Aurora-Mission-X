import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/friend_challenge.dart';

class ChallengeService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Send a challenge to a friend
  static Future<String?> sendChallenge({
    required String challengerId,
    required String challengerName,
    required String challengedId,
    required String challengedName,
    required int stage,
    double? targetScore,
    String? customMissionId,
    String message = 'Can you beat my score?',
  }) async {
    try {
      final challenge = FriendChallenge(
        id: '',
        challengerId: challengerId,
        challengerName: challengerName,
        challengedId: challengedId,
        challengedName: challengedName,
        stage: stage,
        targetScore: targetScore,
        customMissionId: customMissionId,
        status: ChallengeStatus.pending,
        createdAt: DateTime.now(),
        message: message,
      );

      final docRef = await _firestore
          .collection('friend_challenges')
          .add(challenge.toFirestore());

      return docRef.id;
    } catch (e) {
      print('Error sending challenge: $e');
      return null;
    }
  }

  /// Get challenges received by a user
  static Future<List<FriendChallenge>> getReceivedChallenges(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('friend_challenges')
          .where('challengedId', isEqualTo: userId)
          .where('status', whereIn: [
            ChallengeStatus.pending.index,
            ChallengeStatus.accepted.index
          ])
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      return snapshot.docs
          .map((doc) => FriendChallenge.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting received challenges: $e');
      return [];
    }
  }

  /// Get challenges sent by a user
  static Future<List<FriendChallenge>> getSentChallenges(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('friend_challenges')
          .where('challengerId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      return snapshot.docs
          .map((doc) => FriendChallenge.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting sent challenges: $e');
      return [];
    }
  }

  /// Accept a challenge
  static Future<bool> acceptChallenge(String challengeId) async {
    try {
      await _firestore.collection('friend_challenges').doc(challengeId).update({
        'status': ChallengeStatus.accepted.index,
      });
      return true;
    } catch (e) {
      print('Error accepting challenge: $e');
      return false;
    }
  }

  /// Decline a challenge
  static Future<bool> declineChallenge(String challengeId) async {
    try {
      await _firestore.collection('friend_challenges').doc(challengeId).update({
        'status': ChallengeStatus.declined.index,
      });
      return true;
    } catch (e) {
      print('Error declining challenge: $e');
      return false;
    }
  }

  /// Submit challenge score
  static Future<bool> submitChallengeScore(
    String challengeId,
    double score,
  ) async {
    try {
      await _firestore.collection('friend_challenges').doc(challengeId).update({
        'challengedScore': score,
        'status': ChallengeStatus.completed.index,
        'completedAt': Timestamp.fromDate(DateTime.now()),
      });
      return true;
    } catch (e) {
      print('Error submitting challenge score: $e');
      return false;
    }
  }

  /// Get challenge by ID
  static Future<FriendChallenge?> getChallengeById(String challengeId) async {
    try {
      final doc = await _firestore
          .collection('friend_challenges')
          .doc(challengeId)
          .get();

      if (!doc.exists) return null;
      return FriendChallenge.fromFirestore(doc);
    } catch (e) {
      print('Error getting challenge: $e');
      return null;
    }
  }

  /// Get pending challenge count for a user
  static Future<int> getPendingChallengeCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('friend_challenges')
          .where('challengedId', isEqualTo: userId)
          .where('status', isEqualTo: ChallengeStatus.pending.index)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('Error getting pending challenge count: $e');
      return 0;
    }
  }

  /// Get completed challenges (for history)
  static Future<List<FriendChallenge>> getCompletedChallenges(String userId) async {
    try {
      // Get challenges where user was either challenger or challenged
      final sent = await _firestore
          .collection('friend_challenges')
          .where('challengerId', isEqualTo: userId)
          .where('status', isEqualTo: ChallengeStatus.completed.index)
          .orderBy('completedAt', descending: true)
          .limit(25)
          .get();

      final received = await _firestore
          .collection('friend_challenges')
          .where('challengedId', isEqualTo: userId)
          .where('status', isEqualTo: ChallengeStatus.completed.index)
          .orderBy('completedAt', descending: true)
          .limit(25)
          .get();

      final all = [
        ...sent.docs.map((doc) => FriendChallenge.fromFirestore(doc)),
        ...received.docs.map((doc) => FriendChallenge.fromFirestore(doc)),
      ];

      // Sort by completion date
      all.sort((a, b) => (b.completedAt ?? DateTime(1970))
          .compareTo(a.completedAt ?? DateTime(1970)));

      return all;
    } catch (e) {
      print('Error getting completed challenges: $e');
      return [];
    }
  }

  /// Search users by name (for sending challenges)
  /// Note: This is a simplified version. In production, you'd want a proper
  /// friend system or search API
  static Future<List<Map<String, String>>> searchUsers(String query) async {
    try {
      // This would ideally be handled by a Cloud Function with proper indexing
      // For now, we'll return empty list
      // In production, implement proper user search
      return [];
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }
}
