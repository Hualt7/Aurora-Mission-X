import 'package:cloud_firestore/cloud_firestore.dart';

/// A challenge sent from one player to another
class FriendChallenge {
  final String id;
  final String challengerId;
  final String challengerName;
  final String challengedId;
  final String challengedName;
  final int stage; // Which mission stage
  final double? targetScore; // Score to beat (optional for custom missions)
  final String? customMissionId; // For custom mission challenges
  final ChallengeStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final double? challengedScore;
  final String message; // Optional message from challenger

  FriendChallenge({
    required this.id,
    required this.challengerId,
    required this.challengerName,
    required this.challengedId,
    required this.challengedName,
    required this.stage,
    this.targetScore,
    this.customMissionId,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.challengedScore,
    this.message = 'Can you beat my score?',
  });

  factory FriendChallenge.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FriendChallenge(
      id: doc.id,
      challengerId: data['challengerId'] ?? '',
      challengerName: data['challengerName'] ?? '',
      challengedId: data['challengedId'] ?? '',
      challengedName: data['challengedName'] ?? '',
      stage: data['stage'] ?? 1,
      targetScore: data['targetScore']?.toDouble(),
      customMissionId: data['customMissionId'],
      status: ChallengeStatus.values[data['status'] ?? 0],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      challengedScore: data['challengedScore']?.toDouble(),
      message: data['message'] ?? 'Can you beat my score?',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'challengerId': challengerId,
      'challengerName': challengerName,
      'challengedId': challengedId,
      'challengedName': challengedName,
      'stage': stage,
      'targetScore': targetScore,
      'customMissionId': customMissionId,
      'status': status.index,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'challengedScore': challengedScore,
      'message': message,
    };
  }

  bool get isPending => status == ChallengeStatus.pending;
  bool get isAccepted => status == ChallengeStatus.accepted;
  bool get isCompleted => status == ChallengeStatus.completed;
  bool get isDeclined => status == ChallengeStatus.declined;

  bool didChallengedWin() {
    if (targetScore == null || challengedScore == null) return false;
    return challengedScore! > targetScore!;
  }
}

enum ChallengeStatus {
  pending,    // Waiting for challenged player to accept
  accepted,   // Challenge accepted, in progress
  completed,  // Challenge completed
  declined,   // Challenge declined
  expired,    // Challenge expired
}
