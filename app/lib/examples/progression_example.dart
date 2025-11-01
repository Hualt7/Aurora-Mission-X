// lib/examples/progression_example.dart
// 
// This file shows example code for integrating the progression system
// into game screens. Use these patterns when implementing UI later.

import 'package:flutter/material.dart';
import '../models/medal.dart';
import '../models/mission_stats.dart';
import '../services/progression_store.dart';
import '../data/missions.dart';

/// Example: Mission Selection Screen
class MissionSelectionExample {
  void buildMissionList(BuildContext context) {
    for (int i = 0; i < missions.length; i++) {
      final mission = missions[i];
      final isUnlocked = ProgressionStore.isStageUnlocked(mission.stage);
      final stats = ProgressionStore.getMissionStats(mission.stage);

      // Build mission card
      print('Stage ${mission.stage}: ${mission.title}');
      print('  Unlocked: $isUnlocked');
      print('  Medal: ${stats.bestMedal.emoji} ${stats.bestMedal.displayName}');
      print('  Attempts: ${stats.attempts}');
      
      if (!isUnlocked) {
        // Show locked UI
        print('  🔒 Complete previous stage first!');
      }
    }
  }
}

/// Example: Game Over Handler
class GameOverExample {
  Future<void> handleGameOver({
    required int stageNumber,
    required double finalLandingSpeed,
    required double remainingFuel,
    required double elapsedTime,
    required bool crashed,
  }) async {
    // Get mission config
    final mission = missions[stageNumber - 1];

    // Create performance object
    final performance = MissionPerformance(
      landingSpeed: finalLandingSpeed,
      fuelRemaining: remainingFuel,
      timeSeconds: elapsedTime,
      crashed: crashed,
    );

    // Calculate score and medal
    final score = performance.calculateScore(
      maxSpeed: mission.maxLandingSpeed,
      maxTime: mission.maxTimeSeconds,
    );
    
    final medal = performance.getMedal(
      maxSpeed: mission.maxLandingSpeed,
      maxTime: mission.maxTimeSeconds,
    );

    // Record the attempt
    await ProgressionStore.recordMissionAttempt(
      stage: mission.stage,
      performance: performance,
      maxSpeed: mission.maxLandingSpeed,
      maxTime: mission.maxTimeSeconds,
    );

    // Get updated stats
    final stats = ProgressionStore.getMissionStats(mission.stage);

    // Check if next stage unlocked
    final nextStageUnlocked = stageNumber < missions.length 
        ? ProgressionStore.isStageUnlocked(stageNumber + 1)
        : false;

    // Display results
    print('=== MISSION COMPLETE ===');
    print('Medal Earned: ${medal.emoji} ${medal.displayName}');
    print('Score: ${score.toStringAsFixed(1)}/100');
    print('');
    print('Performance:');
    print('  Landing Speed: ${finalLandingSpeed.toStringAsFixed(1)} m/s');
    print('  Fuel Remaining: ${remainingFuel.toStringAsFixed(1)}%');
    print('  Time: ${elapsedTime.toStringAsFixed(1)}s');
    print('');
    print('Best Records (Stage ${mission.stage}):');
    print('  Best Medal: ${stats.bestMedal.emoji}');
    print('  Best Speed: ${stats.bestLandingSpeed?.toStringAsFixed(1) ?? "N/A"} m/s');
    print('  Best Fuel: ${stats.bestFuelRemaining?.toStringAsFixed(1) ?? "N/A"}%');
    print('  Best Time: ${stats.bestTimeSeconds?.toStringAsFixed(1) ?? "N/A"}s');
    print('  Total Attempts: ${stats.attempts}');
    
    if (nextStageUnlocked && stats.attempts == 1) {
      print('');
      print('🎉 Stage ${stageNumber + 1} UNLOCKED! 🎉');
    }
  }
}

/// Example: AI Battle Handler
class AIBattleExample {
  Future<void> handleAIBattleEnd({
    required int battleId,
    required double playerScore,
    required double aiScore,
    required int roundNumber,
  }) async {
    final playerWon = playerScore > aiScore;

    // Record the battle
    await ProgressionStore.recordAIBattle(
      battleId: battleId,
      playerWon: playerWon,
      playerScore: playerScore,
      aiScore: aiScore,
      roundNumber: roundNumber,
    );

    // Get updated stats
    final battleStats = ProgressionStore.getAIBattleStats(battleId);

    print('=== AI BATTLE RESULT ===');
    print('Winner: ${playerWon ? "Player" : "AI"}');
    print('Player Score: ${playerScore.toStringAsFixed(1)}');
    print('AI Score: ${aiScore.toStringAsFixed(1)}');
    print('');
    print('Battle Record:');
    print('  Total Battles: ${battleStats.totalBattles}');
    print('  Wins: ${battleStats.playerWins}');
    print('  Losses: ${battleStats.playerLosses}');
    print('  Win Rate: ${battleStats.winRate.toStringAsFixed(1)}%');
    print('  Best Score: ${battleStats.bestPlayerScore?.toStringAsFixed(1) ?? "N/A"}');
    print('');
    print('AI Learning:');
    print('  Improvement Trend: ${battleStats.aiImprovementTrend.toStringAsFixed(1)}%');
    
    if (battleStats.aiImprovementTrend > 10) {
      print('  📈 AI is learning and improving!');
    } else if (battleStats.aiImprovementTrend < -10) {
      print('  📉 AI performance is declining');
    } else {
      print('  ━ AI performance is stable');
    }
  }
}

/// Example: Stats Display Screen
class StatsDisplayExample {
  void displayOverallStats() {
    print('=== PILOT STATISTICS ===');
    print('');
    
    // Overall completion
    final completion = ProgressionStore.getOverallCompletion(missions.length);
    print('Overall Completion: ${completion.toStringAsFixed(1)}%');
    
    final totalAttempts = ProgressionStore.getTotalAttempts();
    print('Total Attempts: $totalAttempts');
    print('');

    // Per-stage breakdown
    print('Mission Progress:');
    for (int i = 0; i < missions.length; i++) {
      final mission = missions[i];
      final stats = ProgressionStore.getMissionStats(mission.stage);
      final unlocked = ProgressionStore.isStageUnlocked(mission.stage);
      
      final status = !unlocked ? '🔒'
          : stats.bestMedal == Medal.none ? '⚪'
          : stats.bestMedal.emoji;
      
      print('  $status Stage ${mission.stage}: ${mission.title}');
      if (unlocked && stats.attempts > 0) {
        print('      Medal: ${stats.bestMedal.displayName}');
        print('      Attempts: ${stats.attempts}');
      }
    }
    
    // Medal count
    print('');
    print('Medal Collection:');
    int platinum = 0, gold = 0, silver = 0, bronze = 0;
    
    for (int i = 1; i <= missions.length; i++) {
      final stats = ProgressionStore.getMissionStats(i);
      switch (stats.bestMedal) {
        case Medal.platinum: platinum++; break;
        case Medal.gold: gold++; break;
        case Medal.silver: silver++; break;
        case Medal.bronze: bronze++; break;
        case Medal.none: break;
      }
    }
    
    print('  💎 Platinum: $platinum');
    print('  🥇 Gold: $gold');
    print('  🥈 Silver: $silver');
    print('  🥉 Bronze: $bronze');
  }
}

/// Example: Pre-Mission Check
class MissionStartExample {
  bool canStartMission(BuildContext context, int stage) {
    // Check if unlocked
    if (!ProgressionStore.isStageUnlocked(stage)) {
      // Show dialog or snackbar
      print('❌ Stage $stage is locked!');
      print('Complete Stage ${stage - 1} first.');
      
      final prevStats = ProgressionStore.getMissionStats(stage - 1);
      print('Current medal on Stage ${stage - 1}: ${prevStats.bestMedal.displayName}');
      print('Need: Bronze or better');
      
      return false;
    }
    
    // Get stats to show pre-mission
    final stats = ProgressionStore.getMissionStats(stage);
    print('Starting Stage $stage');
    print('Previous best: ${stats.bestMedal.displayName}');
    print('Attempts so far: ${stats.attempts}');
    
    return true;
  }
}

/// Example: Debug/Testing Utilities
class DebugProgressionExample {
  // Reset all progress
  Future<void> resetEverything() async {
    await ProgressionStore.resetAll();
    print('✅ All progress reset!');
  }

  // Unlock all stages for testing
  Future<void> unlockAllStages() async {
    for (int i = 1; i <= missions.length; i++) {
      final mission = missions[i - 1];
      
      // Give bronze medal to unlock next
      await ProgressionStore.recordMissionAttempt(
        stage: i,
        performance: MissionPerformance(
          landingSpeed: 20.0,
          fuelRemaining: 50.0,
          timeSeconds: 10.0,
          crashed: false,
        ),
        maxSpeed: mission.maxLandingSpeed,
        maxTime: mission.maxTimeSeconds,
      );
    }
    print('✅ All stages unlocked with Bronze medals!');
  }

  // Give perfect scores for testing
  Future<void> giveAllPlatinum() async {
    for (int i = 1; i <= missions.length; i++) {
      final mission = missions[i - 1];
      
      await ProgressionStore.recordMissionAttempt(
        stage: i,
        performance: MissionPerformance(
          landingSpeed: 3.0,  // Very slow
          fuelRemaining: 95.0, // Lots of fuel
          timeSeconds: 6.0,    // Very fast
          crashed: false,
        ),
        maxSpeed: mission.maxLandingSpeed,
        maxTime: mission.maxTimeSeconds,
      );
    }
    print('✅ All stages completed with Platinum medals!');
  }
}

// Usage in a real screen:
// 
// class GameScreen extends StatefulWidget {
//   @override
//   void initState() {
//     super.initState();
//     
//     // Check if stage is unlocked
//     if (!ProgressionStore.isStageUnlocked(widget.stageNumber)) {
//       Navigator.pop(context);
//       showLockedDialog();
//       return;
//     }
//   }
//   
//   void onGameOver() async {
//     await GameOverExample().handleGameOver(
//       stageNumber: currentStage,
//       finalLandingSpeed: physics.velocity.y.abs(),
//       remainingFuel: currentFuel,
//       elapsedTime: gameTimer,
//       crashed: collisionDetected,
//     );
//     
//     // Navigate to results screen
//     Navigator.pushNamed(context, '/results');
//   }
// }

