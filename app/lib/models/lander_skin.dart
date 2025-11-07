import 'package:flutter/material.dart';

/// Enum for different lander skins
enum LanderSkinType {
  default_,       // Default white
  goldElite,      // Gold - unlock by getting 5 gold medals
  speedDemon,     // Red - unlock by completing stage in <5s
  fuelMaster,     // Green - unlock by completing with >80% fuel
  shieldBearer,   // Blue - unlock by using shield 10 times
  collector,      // Purple - unlock by collecting 25 power-ups
  nightPilot,     // Dark/stealth - unlock by completing 5 night missions
  rescueHero,     // Orange - unlock by rescuing 10 astronauts
  perfectPilot,   // Rainbow/gradient - unlock all achievements
}

class LanderSkin {
  final LanderSkinType type;
  final String name;
  final String description;
  final Color primaryColor;
  final Color? secondaryColor; // For gradients
  final String unlockCondition;
  final bool isGradient;

  const LanderSkin({
    required this.type,
    required this.name,
    required this.description,
    required this.primaryColor,
    this.secondaryColor,
    required this.unlockCondition,
    this.isGradient = false,
  });

  static const skins = [
    LanderSkin(
      type: LanderSkinType.default_,
      name: 'Default',
      description: 'Standard issue lander',
      primaryColor: Color(0xFFFFFFFF),
      unlockCondition: 'Available from start',
    ),
    LanderSkin(
      type: LanderSkinType.goldElite,
      name: 'Gold Elite',
      description: 'For medal collectors',
      primaryColor: Color(0xFFFFD700),
      unlockCondition: 'Earn 5 gold medals',
    ),
    LanderSkin(
      type: LanderSkinType.speedDemon,
      name: 'Speed Demon',
      description: 'Built for speed',
      primaryColor: Color(0xFFFF4444),
      unlockCondition: 'Complete any stage in <5 seconds',
    ),
    LanderSkin(
      type: LanderSkinType.fuelMaster,
      name: 'Fuel Master',
      description: 'Efficiency optimized',
      primaryColor: Color(0xFF00FF88),
      unlockCondition: 'Complete with >80% fuel remaining',
    ),
    LanderSkin(
      type: LanderSkinType.shieldBearer,
      name: 'Shield Bearer',
      description: 'Reinforced hull',
      primaryColor: Color(0xFF00B8FF),
      unlockCondition: 'Use shield 10 times',
    ),
    LanderSkin(
      type: LanderSkinType.collector,
      name: 'Collector',
      description: 'Power-up magnet',
      primaryColor: Color(0xFF8A2BE2),
      unlockCondition: 'Collect 25 power-ups',
    ),
    LanderSkin(
      type: LanderSkinType.nightPilot,
      name: 'Night Pilot',
      description: 'Stealth operations',
      primaryColor: Color(0xFF1A1A2E),
      secondaryColor: Color(0xFF4A4A6E),
      unlockCondition: 'Complete 5 night missions',
    ),
    LanderSkin(
      type: LanderSkinType.rescueHero,
      name: 'Rescue Hero',
      description: 'Life saver',
      primaryColor: Color(0xFFFF8800),
      unlockCondition: 'Rescue 10 astronauts',
    ),
    LanderSkin(
      type: LanderSkinType.perfectPilot,
      name: 'Perfect Pilot',
      description: 'Ultimate achievement',
      primaryColor: Color(0xFF00E0FF),
      secondaryColor: Color(0xFFFF1493),
      unlockCondition: 'Unlock all achievements',
      isGradient: true,
    ),
  ];

  static LanderSkin getSkin(LanderSkinType type) {
    return skins.firstWhere((s) => s.type == type);
  }
}

/// Skin unlock progress
class SkinUnlockData {
  final LanderSkinType type;
  final bool unlocked;

  const SkinUnlockData({
    required this.type,
    required this.unlocked,
  });

  Map<String, dynamic> toJson() => {
        'type': type.index,
        'unlocked': unlocked,
      };

  factory SkinUnlockData.fromJson(Map<String, dynamic> json) {
    return SkinUnlockData(
      type: LanderSkinType.values[json['type'] as int],
      unlocked: json['unlocked'] as bool,
    );
  }
}
