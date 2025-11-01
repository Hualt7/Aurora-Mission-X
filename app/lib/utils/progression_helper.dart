// lib/utils/progression_helper.dart

import '../models/medal.dart';
import '../models/mission_stats.dart';
import '../services/progression_store.dart';
import '../data/missions.dart';

/// Helper utilities for working with the progression system
class ProgressionHelper {
  /// Get a human-readable description of a medal
  static String getMedalDescription(Medal medal) {
    switch (medal) {
      case Medal.none:
        return 'Mission not completed';
      case Medal.bronze:
        return 'Basic completion - Good start!';
      case Medal.silver:
        return 'Good performance - Keep improving!';
      case Medal.gold:
        return 'Excellent performance - Outstanding!';
      case Medal.platinum:
        return 'Perfect execution - Legendary!';
    }
  }

  /// Get the medal required to unlock the next stage
  static Medal getRequiredMedalForUnlock() {
    return Medal.bronze; // Minimum medal needed to unlock next stage
  }

  /// Check if player can proceed to next stage
  static bool canUnlockNextStage(int currentStage) {
    final stats = ProgressionStore.getMissionStats(currentStage);
    return stats.bestMedal.index >= Medal.bronze.index;
  }

  /// Get a motivational message based on attempts
  static String getMotivationalMessage(int attempts, Medal bestMedal) {
    if (bestMedal == Medal.platinum) {
      return 'Perfect! You are a master pilot!';
    }
    if (bestMedal == Medal.gold) {
      return 'Excellent work! Can you get platinum?';
    }
    if (attempts == 1 && bestMedal.index >= Medal.bronze.index) {
      return 'First try success! Impressive!';
    }
    if (attempts <= 3) {
      return 'Quick learner! Keep it up!';
    }
    if (attempts <= 10) {
      return 'Practice makes perfect!';
    }
    return 'Persistence is key to mastery!';
  }

  /// Get summary of all unlocked stages
  static List<Map<String, dynamic>> getUnlockedStagesSummary() {
    final List<Map<String, dynamic>> summary = [];
    
    for (int i = 0; i < missions.length; i++) {
      final mission = missions[i];
      final isUnlocked = ProgressionStore.isStageUnlocked(mission.stage);
      final stats = ProgressionStore.getMissionStats(mission.stage);
      
      summary.add({
        'stage': mission.stage,
        'title': mission.title,
        'unlocked': isUnlocked,
        'medal': stats.bestMedal,
        'attempts': stats.attempts,
        'completed': stats.isCompleted,
      });
    }
    
    return summary;
  }

  /// Get formatted performance summary for display
  static Map<String, String> getFormattedStats(int stage) {
    final stats = ProgressionStore.getMissionStats(stage);
    
    return {
      'medal': stats.bestMedal.displayName,
      'medal_emoji': stats.bestMedal.emoji,
      'attempts': '${stats.attempts}',
      'landing_speed': stats.bestLandingSpeed != null 
          ? '${stats.bestLandingSpeed!.toStringAsFixed(1)} m/s'
          : 'N/A',
      'fuel_remaining': stats.bestFuelRemaining != null
          ? '${stats.bestFuelRemaining!.toStringAsFixed(1)}%'
          : 'N/A',
      'time': stats.bestTimeSeconds != null
          ? '${stats.bestTimeSeconds!.toStringAsFixed(1)}s'
          : 'N/A',
    };
  }

  /// Calculate score for a performance (0-100)
  static double calculatePerformanceScore({
    required double landingSpeed,
    required double fuelRemaining,
    required double timeSeconds,
    required double maxSpeed,
    required double maxTime,
    required bool crashed,
  }) {
    final performance = MissionPerformance(
      landingSpeed: landingSpeed,
      fuelRemaining: fuelRemaining,
      timeSeconds: timeSeconds,
      crashed: crashed,
    );
    
    return performance.calculateScore(
      maxSpeed: maxSpeed,
      maxTime: maxTime,
    );
  }

  /// Get color for medal (for UI)
  static String getMedalColorHex(Medal medal) {
    switch (medal) {
      case Medal.none:
        return '#666666';
      case Medal.bronze:
        return '#CD7F32';
      case Medal.silver:
        return '#C0C0C0';
      case Medal.gold:
        return '#FFD700';
      case Medal.platinum:
        return '#E5E4E2';
    }
  }

  /// Format AI improvement trend as readable text
  static String getAIImprovementText(double trend) {
    if (trend > 20) {
      return 'AI is learning rapidly! 🚀';
    } else if (trend > 10) {
      return 'AI is improving steadily 📈';
    } else if (trend > -10) {
      return 'AI performance is stable ━';
    } else if (trend > -20) {
      return 'AI is struggling 📉';
    } else {
      return 'AI needs more practice 🤔';
    }
  }

  /// Get best overall player statistics across all missions
  static Map<String, dynamic> getOverallBestStats() {
    final allStats = ProgressionStore.getAllMissionStats();
    
    double? bestSpeed;
    double? bestFuel;
    double? bestTime;
    int totalGold = 0;
    int totalPlatinum = 0;
    
    for (final stats in allStats.values) {
      // Best speed (lowest)
      if (stats.bestLandingSpeed != null) {
        if (bestSpeed == null || stats.bestLandingSpeed! < bestSpeed) {
          bestSpeed = stats.bestLandingSpeed;
        }
      }
      
      // Best fuel (highest)
      if (stats.bestFuelRemaining != null) {
        if (bestFuel == null || stats.bestFuelRemaining! > bestFuel) {
          bestFuel = stats.bestFuelRemaining;
        }
      }
      
      // Best time (lowest)
      if (stats.bestTimeSeconds != null) {
        if (bestTime == null || stats.bestTimeSeconds! < bestTime) {
          bestTime = stats.bestTimeSeconds;
        }
      }
      
      // Count medals
      if (stats.bestMedal == Medal.gold) totalGold++;
      if (stats.bestMedal == Medal.platinum) totalPlatinum++;
    }
    
    return {
      'best_landing_speed': bestSpeed,
      'best_fuel_remaining': bestFuel,
      'best_time': bestTime,
      'total_gold_medals': totalGold,
      'total_platinum_medals': totalPlatinum,
      'total_attempts': ProgressionStore.getTotalAttempts(),
      'completion_percent': ProgressionStore.getOverallCompletion(missions.length),
    };
  }

  /// Get rank title based on overall performance
  static String getPlayerRank() {
    final completion = ProgressionStore.getOverallCompletion(missions.length);
    final allStats = ProgressionStore.getAllMissionStats();
    
    int platinumCount = 0;
    int goldCount = 0;
    
    for (final stats in allStats.values) {
      if (stats.bestMedal == Medal.platinum) platinumCount++;
      if (stats.bestMedal == Medal.gold) goldCount++;
    }
    
    // Rank based on medals and completion
    if (platinumCount >= missions.length) {
      return 'Legendary Pilot';
    } else if (platinumCount >= missions.length * 0.7) {
      return 'Master Pilot';
    } else if (goldCount + platinumCount >= missions.length * 0.7) {
      return 'Expert Pilot';
    } else if (completion >= 100) {
      return 'Certified Pilot';
    } else if (completion >= 50) {
      return 'Pilot in Training';
    } else {
      return 'Cadet';
    }
  }
}

