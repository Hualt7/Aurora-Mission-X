/// Achievement/Trophy system
enum AchievementType {
  perfectPilot,     // Land with perfect score 10 times
  fuelSaver,        // Complete 5 missions with >50% fuel remaining
  speedDemon,       // Complete any mission in under 5 seconds
  survivor,         // Survive 10 hazard-heavy missions
  collector,        // Collect 50 power-ups
  shieldMaster,     // Use shield to survive 20 times
  marathonPilot,    // Complete all 14 stages
  noFuelLanding,    // Land with 0% fuel remaining
  preciseLanding,   // Land with <10 vertical speed 20 times
  windMaster,       // Complete 10 windy missions
}

class Achievement {
  final AchievementType type;
  final String title;
  final String description;
  final String emoji;
  final int targetCount;

  const Achievement({
    required this.type,
    required this.title,
    required this.description,
    required this.emoji,
    required this.targetCount,
  });

  static const achievements = [
    Achievement(
      type: AchievementType.perfectPilot,
      title: 'Perfect Pilot',
      description: 'Land with perfect score 10 times',
      emoji: '🏆',
      targetCount: 10,
    ),
    Achievement(
      type: AchievementType.fuelSaver,
      title: 'Fuel Saver',
      description: 'Complete 5 missions with >50% fuel remaining',
      emoji: '⛽',
      targetCount: 5,
    ),
    Achievement(
      type: AchievementType.speedDemon,
      title: 'Speed Demon',
      description: 'Complete any mission in under 5 seconds',
      emoji: '⚡',
      targetCount: 1,
    ),
    Achievement(
      type: AchievementType.survivor,
      title: 'Survivor',
      description: 'Complete 10 hazard-heavy missions',
      emoji: '💪',
      targetCount: 10,
    ),
    Achievement(
      type: AchievementType.collector,
      title: 'Collector',
      description: 'Collect 50 power-ups',
      emoji: '✨',
      targetCount: 50,
    ),
    Achievement(
      type: AchievementType.shieldMaster,
      title: 'Shield Master',
      description: 'Use shield to survive 20 times',
      emoji: '🛡️',
      targetCount: 20,
    ),
    Achievement(
      type: AchievementType.marathonPilot,
      title: 'Marathon Pilot',
      description: 'Complete all 14 stages',
      emoji: '🎯',
      targetCount: 14,
    ),
    Achievement(
      type: AchievementType.noFuelLanding,
      title: 'No Fuel Landing',
      description: 'Land with 0% fuel remaining',
      emoji: '🔥',
      targetCount: 1,
    ),
    Achievement(
      type: AchievementType.preciseLanding,
      title: 'Precise Landing',
      description: 'Land with <10 m/s vertical speed 20 times',
      emoji: '🎯',
      targetCount: 20,
    ),
    Achievement(
      type: AchievementType.windMaster,
      title: 'Wind Master',
      description: 'Complete 10 windy missions',
      emoji: '💨',
      targetCount: 10,
    ),
  ];

  static Achievement getAchievement(AchievementType type) {
    return achievements.firstWhere((a) => a.type == type);
  }
}

/// Progress tracker for achievements
class AchievementProgress {
  final AchievementType type;
  final int currentCount;
  final bool unlocked;

  const AchievementProgress({
    required this.type,
    required this.currentCount,
    required this.unlocked,
  });

  double get progress {
    final achievement = Achievement.getAchievement(type);
    return (currentCount / achievement.targetCount).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
        'type': type.index,
        'currentCount': currentCount,
        'unlocked': unlocked,
      };

  factory AchievementProgress.fromJson(Map<String, dynamic> json) {
    return AchievementProgress(
      type: AchievementType.values[json['type'] as int],
      currentCount: json['currentCount'] as int,
      unlocked: json['unlocked'] as bool,
    );
  }
}
