# Progression System Usage Guide

This guide explains how to use the medal and progression system in Justitia Quest.

## Overview

The progression system tracks:
- **Medals**: Bronze, Silver, Gold, Platinum based on performance
- **Mission Stats**: Best scores, attempts, and unlocking
- **AI Battle Stats**: Win/loss records and AI learning trends

## Core Components

### 1. Medal System (`lib/models/medal.dart`)
Enum defining medal tiers: `none`, `bronze`, `silver`, `gold`, `platinum`

### 2. Mission Stats (`lib/models/mission_stats.dart`)
- `MissionStats`: Tracks best medal, attempts, and best scores per stage
- `MissionPerformance`: Represents a single mission attempt with metrics
- `AIBattleStats`: Tracks AI battle history

### 3. Progression Store (`lib/services/progression_store.dart`)
SharedPreferences-based service for persistence

## Integration Steps

### Step 1: Initialize on App Startup

In your `main.dart` or app initialization:

```dart
import 'package:app/services/progression_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load progression data
  await ProgressionStore.load();
  
  runApp(MyApp());
}
```

### Step 2: Check Stage Unlocking

Before showing a mission, check if it's unlocked:

```dart
bool canPlayStage3 = ProgressionStore.isStageUnlocked(3);

if (!canPlayStage3) {
  // Show locked message
  showDialog(...);
  return;
}
```

### Step 3: Record Mission Results

After a mission ends (success or failure):

```dart
import 'package:app/models/mission_stats.dart';
import 'package:app/services/progression_store.dart';
import 'package:app/data/missions.dart';

// Get mission config
final mission = missions[stageIndex];

// Create performance data from game results
final performance = MissionPerformance(
  landingSpeed: finalLandingSpeed,  // m/s (from physics)
  fuelRemaining: remainingFuel,     // 0-100
  timeSeconds: elapsedTime,         // seconds
  crashed: didCrash,                // true if failed
);

// Record the attempt
await ProgressionStore.recordMissionAttempt(
  stage: mission.stage,
  performance: performance,
  maxSpeed: mission.maxLandingSpeed,
  maxTime: mission.maxTimeSeconds,
);

// Get the medal earned
final medal = performance.getMedal(
  maxSpeed: mission.maxLandingSpeed,
  maxTime: mission.maxTimeSeconds,
);

// Show results screen with medal
showMissionResults(medal);
```

### Step 4: Display Mission Stats

Show player's progress:

```dart
// Get stats for a specific stage
final stats = ProgressionStore.getMissionStats(3);

print('Stage 3:');
print('  Best Medal: ${stats.bestMedal.displayName} ${stats.bestMedal.emoji}');
print('  Attempts: ${stats.attempts}');
print('  Best Landing Speed: ${stats.bestLandingSpeed?.toStringAsFixed(1)} m/s');
print('  Best Fuel Remaining: ${stats.bestFuelRemaining?.toStringAsFixed(1)}%');
print('  Best Time: ${stats.bestTimeSeconds?.toStringAsFixed(1)}s');
print('  Completed: ${stats.isCompleted}');

// Get overall progress
final completion = ProgressionStore.getOverallCompletion(7); // 7 stages
print('Overall Completion: ${completion.toStringAsFixed(1)}%');

final totalAttempts = ProgressionStore.getTotalAttempts();
print('Total Attempts: $totalAttempts');
```

### Step 5: Record AI Battle Results

After an AI battle:

```dart
await ProgressionStore.recordAIBattle(
  battleId: 1,  // Unique ID for this battle type
  playerWon: playerScore > aiScore,
  playerScore: playerScore,
  aiScore: aiScore,
  roundNumber: currentRound,
);

// Get AI battle stats
final battleStats = ProgressionStore.getAIBattleStats(1);
print('Win Rate: ${battleStats.winRate.toStringAsFixed(1)}%');
print('AI Improvement: ${battleStats.aiImprovementTrend.toStringAsFixed(1)}%');
```

## Medal Calculation

Medals are awarded based on a weighted score (0-100):
- **Landing Speed**: 40% weight (softer = better)
- **Fuel Remaining**: 35% weight (more = better)
- **Time**: 25% weight (faster = better)

### Medal Thresholds
- **Platinum**: 95+ score (near perfect)
- **Gold**: 80-94 score (excellent)
- **Silver**: 60-79 score (good)
- **Bronze**: 40-59 score (completed)
- **None**: <40 score or crashed

## Stage Unlocking Rules

- **Stage 1**: Always unlocked
- **Stage 2-7**: Requires at least Bronze medal on previous stage

## Testing & Debug

Reset all progression (for testing):

```dart
await ProgressionStore.resetAll();
```

Reset specific mission:

```dart
await ProgressionStore.resetMission(3);
```

## Example: Full Game Flow

```dart
// On app start
await ProgressionStore.load();

// Player selects Stage 3
if (!ProgressionStore.isStageUnlocked(3)) {
  showDialog(context, 'Complete Stage 2 first!');
  return;
}

// Play mission...
// Mission ends with these results:
final performance = MissionPerformance(
  landingSpeed: 15.5,     // m/s
  fuelRemaining: 42.3,    // %
  timeSeconds: 9.2,       // seconds
  crashed: false,
);

final mission = missions[2]; // Stage 3

// Record attempt
await ProgressionStore.recordMissionAttempt(
  stage: 3,
  performance: performance,
  maxSpeed: mission.maxLandingSpeed,
  maxTime: mission.maxTimeSeconds,
);

// Get medal
final medal = performance.getMedal(
  maxSpeed: mission.maxLandingSpeed,
  maxTime: mission.maxTimeSeconds,
);

// Show results: "You earned Gold! 🥇"
showResultsScreen(medal);

// Stage 4 is now unlocked (if this was first completion)
```

## AI Learning Visualization

The AI battle system tracks score history to show improvement:

```dart
final aiStats = ProgressionStore.getAIBattleStats(1);

if (aiStats.aiImprovementTrend > 10) {
  print('AI is getting significantly better!');
} else if (aiStats.aiImprovementTrend < -10) {
  print('AI performance is declining');
} else {
  print('AI performance is stable');
}

// Show AI score history graph
final history = aiStats.aiScoreHistory;
// Plot history[0] to history[n] to visualize learning
```

## Notes

- All data persists via SharedPreferences
- Stats update automatically (best scores only improve, never decrease)
- Attempts always increment
- Stage unlocking is permanent once achieved
- AI history keeps last 20 battles for trend analysis

