import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

/// AR Trophy that can be placed in the real world
class ArTrophy {
  final String id;
  final String userId;
  final String userName;
  final TrophyType type;
  final String title;
  final String description;
  final DateTime unlockedAt;
  final DateTime? placedAt;
  final String? anchorId; // AR anchor ID for persistence
  final Map<String, dynamic>? position; // Stored position
  final bool isPlaced;

  ArTrophy({
    required this.id,
    required this.userId,
    required this.userName,
    required this.type,
    required this.title,
    required this.description,
    required this.unlockedAt,
    this.placedAt,
    this.anchorId,
    this.position,
    this.isPlaced = false,
  });

  factory ArTrophy.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ArTrophy(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      type: TrophyType.values[data['type'] ?? 0],
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      unlockedAt: (data['unlockedAt'] as Timestamp).toDate(),
      placedAt: data['placedAt'] != null
          ? (data['placedAt'] as Timestamp).toDate()
          : null,
      anchorId: data['anchorId'],
      position: data['position'] != null
          ? Map<String, dynamic>.from(data['position'])
          : null,
      isPlaced: data['isPlaced'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'type': type.index,
      'title': title,
      'description': description,
      'unlockedAt': Timestamp.fromDate(unlockedAt),
      'placedAt': placedAt != null ? Timestamp.fromDate(placedAt!) : null,
      'anchorId': anchorId,
      'position': position,
      'isPlaced': isPlaced,
    };
  }

  ArTrophy copyWith({
    String? anchorId,
    Map<String, dynamic>? position,
    bool? isPlaced,
    DateTime? placedAt,
  }) {
    return ArTrophy(
      id: id,
      userId: userId,
      userName: userName,
      type: type,
      title: title,
      description: description,
      unlockedAt: unlockedAt,
      placedAt: placedAt ?? this.placedAt,
      anchorId: anchorId ?? this.anchorId,
      position: position ?? this.position,
      isPlaced: isPlaced ?? this.isPlaced,
    );
  }

  String get emoji => type.emoji;
  int get colorValue => type.colorValue;
}

enum TrophyType {
  firstLanding,      // First successful landing
  perfectLanding,    // 10 perfect landings
  speedRunner,       // Complete mission under time
  fuelEfficient,     // Complete with 50%+ fuel remaining
  aiVictory,         // Beat AI in challenge
  tournament,        // Win tournament
  stageComplete,     // Complete all stages
  customCreator,     // Create 5 custom stages
  challengeWinner,   // Win 10 friend challenges
  legendary,         // Ultimate achievement
}

extension TrophyTypeExtension on TrophyType {
  String get emoji {
    switch (this) {
      case TrophyType.firstLanding:
        return '🚀';
      case TrophyType.perfectLanding:
        return '⭐';
      case TrophyType.speedRunner:
        return '⚡';
      case TrophyType.fuelEfficient:
        return '⛽';
      case TrophyType.aiVictory:
        return '🤖';
      case TrophyType.tournament:
        return '🏆';
      case TrophyType.stageComplete:
        return '🎯';
      case TrophyType.customCreator:
        return '🎨';
      case TrophyType.challengeWinner:
        return '👑';
      case TrophyType.legendary:
        return '💎';
    }
  }

  int get colorValue {
    switch (this) {
      case TrophyType.firstLanding:
        return 0xFF00E0FF; // Cyan
      case TrophyType.perfectLanding:
        return 0xFFFFD700; // Gold
      case TrophyType.speedRunner:
        return 0xFFFF6B6B; // Red
      case TrophyType.fuelEfficient:
        return 0xFF4ECDC4; // Teal
      case TrophyType.aiVictory:
        return 0xFF9B59B6; // Purple
      case TrophyType.tournament:
        return 0xFFF39C12; // Orange
      case TrophyType.stageComplete:
        return 0xFF2ECC71; // Green
      case TrophyType.customCreator:
        return 0xFFE74C3C; // Coral
      case TrophyType.challengeWinner:
        return 0xFFFFA500; // Orange
      case TrophyType.legendary:
        return 0xFFDA70D6; // Orchid
    }
  }

  String get displayName {
    switch (this) {
      case TrophyType.firstLanding:
        return 'First Landing';
      case TrophyType.perfectLanding:
        return 'Perfect Pilot';
      case TrophyType.speedRunner:
        return 'Speed Runner';
      case TrophyType.fuelEfficient:
        return 'Fuel Master';
      case TrophyType.aiVictory:
        return 'AI Challenger';
      case TrophyType.tournament:
        return 'Tournament Champion';
      case TrophyType.stageComplete:
        return 'Stage Master';
      case TrophyType.customCreator:
        return 'Level Designer';
      case TrophyType.challengeWinner:
        return 'Challenge King';
      case TrophyType.legendary:
        return 'Legendary Pilot';
    }
  }
}

/// AR Training checkpoint for guided courses
class ArTrainingCheckpoint {
  final String id;
  final String title;
  final String instruction;
  final vector.Vector3 position;
  final double radius;
  final int order;
  final bool isCompleted;

  ArTrainingCheckpoint({
    required this.id,
    required this.title,
    required this.instruction,
    required this.position,
    this.radius = 0.5,
    required this.order,
    this.isCompleted = false,
  });

  ArTrainingCheckpoint copyWith({bool? isCompleted}) {
    return ArTrainingCheckpoint(
      id: id,
      title: title,
      instruction: instruction,
      position: position,
      radius: radius,
      order: order,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
