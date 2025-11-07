import 'package:flutter/material.dart';

/// Type of timed challenge
enum ChallengeType {
  daily,
  weekly,
}

/// Specific challenge objective types
enum ChallengeObjective {
  landXTimes,              // Land successfully X times
  scoreXPoints,            // Score X total points
  collectXPowerUps,        // Collect X power-ups
  completeInXSeconds,      // Complete any stage in X seconds
  saveXFuel,               // Complete with X% fuel remaining
  perfectLandings,         // Get X perfect landings
  useShield,               // Use shield X times
  rescueAstronauts,        // Rescue X astronauts
  touchCheckpoints,        // Touch X checkpoints
  winTimeTrials,           // Win X time trials
}

/// A timed challenge with specific objectives
class Challenge {
  final String id;
  final ChallengeType type;
  final String title;
  final String description;
  final ChallengeObjective objective;
  final int targetCount;
  final int rewardPoints;
  final IconData icon;
  final Color color;
  final DateTime startTime;
  final DateTime endTime;

  const Challenge({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.objective,
    required this.targetCount,
    required this.rewardPoints,
    required this.icon,
    required this.color,
    required this.startTime,
    required this.endTime,
  });

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  bool get isExpired => DateTime.now().isAfter(endTime);

  Duration get timeRemaining {
    final now = DateTime.now();
    if (isExpired) return Duration.zero;
    return endTime.difference(now);
  }

  String get timeRemainingString {
    final duration = timeRemaining;
    if (duration.inHours > 24) {
      final days = duration.inDays;
      return '$days day${days > 1 ? 's' : ''} left';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m left';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m left';
    } else {
      return 'Expired';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'title': title,
        'description': description,
        'objective': objective.index,
        'targetCount': targetCount,
        'rewardPoints': rewardPoints,
        'startTime': startTime.millisecondsSinceEpoch,
        'endTime': endTime.millisecondsSinceEpoch,
      };

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'] as String,
      type: ChallengeType.values[json['type'] as int],
      title: json['title'] as String,
      description: json['description'] as String,
      objective: ChallengeObjective.values[json['objective'] as int],
      targetCount: json['targetCount'] as int,
      rewardPoints: json['rewardPoints'] as int,
      icon: _getIconForObjective(ChallengeObjective.values[json['objective'] as int]),
      color: _getColorForType(ChallengeType.values[json['type'] as int]),
      startTime: DateTime.fromMillisecondsSinceEpoch(json['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(json['endTime'] as int),
    );
  }

  static IconData _getIconForObjective(ChallengeObjective objective) {
    switch (objective) {
      case ChallengeObjective.landXTimes:
        return Icons.landing;
      case ChallengeObjective.scoreXPoints:
        return Icons.stars;
      case ChallengeObjective.collectXPowerUps:
        return Icons.bolt;
      case ChallengeObjective.completeInXSeconds:
        return Icons.timer;
      case ChallengeObjective.saveXFuel:
        return Icons.local_gas_station;
      case ChallengeObjective.perfectLandings:
        return Icons.check_circle;
      case ChallengeObjective.useShield:
        return Icons.shield;
      case ChallengeObjective.rescueAstronauts:
        return Icons.person;
      case ChallengeObjective.touchCheckpoints:
        return Icons.flag;
      case ChallengeObjective.winTimeTrials:
        return Icons.speed;
    }
  }

  static Color _getColorForType(ChallengeType type) {
    switch (type) {
      case ChallengeType.daily:
        return const Color(0xFF00E0FF); // Cyan
      case ChallengeType.weekly:
        return const Color(0xFFFFD700); // Gold
    }
  }
}

/// Progress tracking for a challenge
class ChallengeProgress {
  final String challengeId;
  final int currentCount;
  final bool completed;
  final bool rewardClaimed;
  final DateTime? completedAt;

  const ChallengeProgress({
    required this.challengeId,
    required this.currentCount,
    required this.completed,
    required this.rewardClaimed,
    this.completedAt,
  });

  double progressPercentage(int targetCount) {
    return (currentCount / targetCount).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
        'challengeId': challengeId,
        'currentCount': currentCount,
        'completed': completed,
        'rewardClaimed': rewardClaimed,
        'completedAt': completedAt?.millisecondsSinceEpoch,
      };

  factory ChallengeProgress.fromJson(Map<String, dynamic> json) {
    return ChallengeProgress(
      challengeId: json['challengeId'] as String,
      currentCount: json['currentCount'] as int,
      completed: json['completed'] as bool,
      rewardClaimed: json['rewardClaimed'] as bool,
      completedAt: json['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['completedAt'] as int)
          : null,
    );
  }

  ChallengeProgress copyWith({
    int? currentCount,
    bool? completed,
    bool? rewardClaimed,
    DateTime? completedAt,
  }) {
    return ChallengeProgress(
      challengeId: challengeId,
      currentCount: currentCount ?? this.currentCount,
      completed: completed ?? this.completed,
      rewardClaimed: rewardClaimed ?? this.rewardClaimed,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
