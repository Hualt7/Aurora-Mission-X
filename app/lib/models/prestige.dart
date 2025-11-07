import 'package:flutter/material.dart';

/// Prestige tier for stage replays
enum PrestigeTier {
  normal,      // Base difficulty (no prestige)
  bronze,      // +20% difficulty, 1.5x rewards
  silver,      // +40% difficulty, 2.0x rewards
  gold,        // +60% difficulty, 2.5x rewards
  platinum,    // +80% difficulty, 3.0x rewards
  diamond,     // +100% difficulty, 4.0x rewards
}

/// Prestige configuration and multipliers
class PrestigeConfig {
  final PrestigeTier tier;
  final String name;
  final String description;
  final Color color;
  final double fuelReduction;      // Reduce starting fuel by this factor
  final double speedTightening;    // Reduce max landing speed by this factor
  final double timeReduction;      // Reduce max time by this factor
  final double windIncrease;       // Increase wind strength by this factor
  final double scoreMultiplier;    // Multiply final score by this

  const PrestigeConfig({
    required this.tier,
    required this.name,
    required this.description,
    required this.color,
    required this.fuelReduction,
    required this.speedTightening,
    required this.timeReduction,
    required this.windIncrease,
    required this.scoreMultiplier,
  });

  static const configs = [
    PrestigeConfig(
      tier: PrestigeTier.normal,
      name: 'Normal',
      description: 'Standard difficulty',
      color: Color(0xFFFFFFFF),
      fuelReduction: 0.0,
      speedTightening: 0.0,
      timeReduction: 0.0,
      windIncrease: 0.0,
      scoreMultiplier: 1.0,
    ),
    PrestigeConfig(
      tier: PrestigeTier.bronze,
      name: 'Bronze Prestige',
      description: '-20% fuel, tighter landing',
      color: Color(0xFFCD7F32),
      fuelReduction: 0.2,
      speedTightening: 0.15,
      timeReduction: 0.1,
      windIncrease: 0.2,
      scoreMultiplier: 1.5,
    ),
    PrestigeConfig(
      tier: PrestigeTier.silver,
      name: 'Silver Prestige',
      description: '-40% fuel, much tighter',
      color: Color(0xFFC0C0C0),
      fuelReduction: 0.4,
      speedTightening: 0.3,
      timeReduction: 0.2,
      windIncrease: 0.4,
      scoreMultiplier: 2.0,
    ),
    PrestigeConfig(
      tier: PrestigeTier.gold,
      name: 'Gold Prestige',
      description: '-60% fuel, very tight',
      color: Color(0xFFFFD700),
      fuelReduction: 0.6,
      speedTightening: 0.45,
      timeReduction: 0.3,
      windIncrease: 0.6,
      scoreMultiplier: 2.5,
    ),
    PrestigeConfig(
      tier: PrestigeTier.platinum,
      name: 'Platinum Prestige',
      description: '-80% fuel, extreme precision',
      color: Color(0xFFE5E4E2),
      fuelReduction: 0.8,
      speedTightening: 0.6,
      timeReduction: 0.4,
      windIncrease: 0.8,
      scoreMultiplier: 3.0,
    ),
    PrestigeConfig(
      tier: PrestigeTier.diamond,
      name: 'Diamond Prestige',
      description: 'Ultimate challenge',
      color: Color(0xFFB9F2FF),
      fuelReduction: 1.0,  // Half fuel
      speedTightening: 0.75,
      timeReduction: 0.5,
      windIncrease: 1.0,
      scoreMultiplier: 4.0,
    ),
  ];

  static PrestigeConfig getConfig(PrestigeTier tier) {
    return configs.firstWhere((c) => c.tier == tier);
  }

  static PrestigeTier getNextTier(PrestigeTier current) {
    final currentIndex = PrestigeTier.values.indexOf(current);
    if (currentIndex >= PrestigeTier.values.length - 1) {
      return current; // Already at max
    }
    return PrestigeTier.values[currentIndex + 1];
  }

  static bool canPrestige(PrestigeTier current) {
    return current != PrestigeTier.diamond;
  }
}

/// Track prestige progress for a stage
class StagePrestige {
  final int stage;
  final PrestigeTier highestCompleted;
  final PrestigeTier currentTier;
  final int totalPrestigeScore;

  const StagePrestige({
    required this.stage,
    required this.highestCompleted,
    required this.currentTier,
    required this.totalPrestigeScore,
  });

  bool isUnlocked(PrestigeTier tier) {
    return tier.index <= highestCompleted.index + 1;
  }

  Map<String, dynamic> toJson() => {
        'stage': stage,
        'highestCompleted': highestCompleted.index,
        'currentTier': currentTier.index,
        'totalPrestigeScore': totalPrestigeScore,
      };

  factory StagePrestige.fromJson(Map<String, dynamic> json) {
    return StagePrestige(
      stage: json['stage'] as int,
      highestCompleted: PrestigeTier.values[json['highestCompleted'] as int],
      currentTier: PrestigeTier.values[json['currentTier'] as int],
      totalPrestigeScore: json['totalPrestigeScore'] as int,
    );
  }

  StagePrestige copyWith({
    PrestigeTier? highestCompleted,
    PrestigeTier? currentTier,
    int? totalPrestigeScore,
  }) {
    return StagePrestige(
      stage: stage,
      highestCompleted: highestCompleted ?? this.highestCompleted,
      currentTier: currentTier ?? this.currentTier,
      totalPrestigeScore: totalPrestigeScore ?? this.totalPrestigeScore,
    );
  }
}
