# Medal & Progression System Implementation

## ✅ Implementation Complete

This document summarizes the medal and progression system implementation for Justitia Quest.

## 🎯 Features Implemented

### 1. **Medal System**
- ✅ Bronze, Silver, Gold, Platinum tiers
- ✅ Score-based calculation using weighted metrics:
  - Landing Speed: 40% weight
  - Fuel Remaining: 35% weight
  - Time: 25% weight
- ✅ Medal thresholds:
  - Platinum: 95+ score
  - Gold: 80-94 score
  - Silver: 60-79 score
  - Bronze: 40-59 score

### 2. **Mission Progression**
- ✅ Stage unlocking system (requires Bronze medal minimum)
- ✅ Best medal tracking per stage
- ✅ Best scores tracking (landing speed, fuel, time)
- ✅ Attempt counter per stage
- ✅ Overall completion percentage
- ✅ Stage 1 always unlocked, others unlock sequentially

### 3. **AI Battle Tracking**
- ✅ Win/Loss records per battle type
- ✅ AI score history (last 20 battles)
- ✅ AI improvement trend calculation
- ✅ Best player score tracking
- ✅ Allows "judges" to see how AI learns from mistakes

### 4. **Persistence**
- ✅ SharedPreferences-based storage
- ✅ Automatic save on every update
- ✅ Load on app startup
- ✅ JSON serialization for complex data

## 📁 Files Created

### Core Models
1. **`lib/models/medal.dart`**
   - `Medal` enum with 5 tiers
   - Display names and emoji support
   - Serialization helpers

2. **`lib/models/mission_stats.dart`**
   - `MissionStats` class - tracks per-stage performance
   - `MissionPerformance` class - represents single attempt
   - Score calculation and medal determination logic

### Services
3. **`lib/services/progression_store.dart`**
   - Main progression management service
   - SharedPreferences integration
   - Mission stats CRUD operations
   - AI battle stats tracking
   - `AIBattleStats` class for AI learning metrics

### Utilities
4. **`lib/utils/progression_helper.dart`**
   - Helper functions for UI integration
   - Formatted display strings
   - Motivational messages
   - Player rank calculation
   - Medal colors and descriptions

### Updated Files
5. **`lib/models/mission_config.dart`**
   - Added `maxLandingSpeed` and `maxTimeSeconds` fields
   - Default values provided

6. **`lib/data/missions.dart`**
   - Added medal thresholds for all 7 stages
   - Tuned for each stage's difficulty

7. **`lib/main.dart`**
   - Added `ProgressionStore.load()` initialization

## 📚 Documentation
8. **`PROGRESSION_USAGE.md`**
   - Complete integration guide
   - Code examples
   - API reference
   - Testing instructions

## 🔧 How It Works

### Scoring Algorithm
```dart
final speedScore = (maxSpeed - landingSpeed) / maxSpeed * 100;
final fuelScore = fuelRemaining; // Already 0-100
final timeScore = (maxTime - timeSeconds) / maxTime * 100;

final totalScore = (speedScore * 0.40) + (fuelScore * 0.35) + (timeScore * 0.25);
```

### Stage Unlocking
```
Stage 1: Always unlocked
Stage 2: Requires Bronze+ on Stage 1
Stage 3: Requires Bronze+ on Stage 2
...and so on
```

### Data Persistence
```json
{
  "mission_stats_v1": {
    "1": {
      "stage": 1,
      "bestMedal": 3,  // Gold
      "attempts": 5,
      "bestLandingSpeed": 12.5,
      "bestFuelRemaining": 65.3,
      "bestTimeSeconds": 8.2
    },
    "2": {...}
  },
  "ai_battle_stats_v1": {
    "1": {
      "battleId": 1,
      "totalBattles": 10,
      "playerWins": 6,
      "playerLosses": 4,
      "bestPlayerScore": 95.5,
      "aiScoreHistory": [45.2, 48.1, 52.3, ...],
      "lastRoundNumber": 3
    }
  }
}
```

## 🎮 Integration Points

### 1. Game Start (Already Done)
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProgressionStore.load(); // ✅ Added to main.dart
  runApp(const JustitiaQuestApp());
}
```

### 2. Mission Selection Screen (TODO - UI)
```dart
// Check if stage is unlocked
bool isUnlocked = ProgressionStore.isStageUnlocked(stageNumber);

// Get stats to display
MissionStats stats = ProgressionStore.getMissionStats(stageNumber);
// Show: stats.bestMedal, stats.attempts, etc.
```

### 3. Game Over Screen (TODO - Game Integration)
```dart
// After mission ends
final performance = MissionPerformance(
  landingSpeed: /* from physics */,
  fuelRemaining: /* from game state */,
  timeSeconds: /* from timer */,
  crashed: /* collision detected */,
);

await ProgressionStore.recordMissionAttempt(
  stage: currentStage,
  performance: performance,
  maxSpeed: mission.maxLandingSpeed,
  maxTime: mission.maxTimeSeconds,
);

// Get earned medal
final medal = performance.getMedal(...);
// Display result screen with medal
```

### 4. AI Battle Screen (TODO - AI Integration)
```dart
// After AI battle ends
await ProgressionStore.recordAIBattle(
  battleId: 1,
  playerWon: playerWon,
  playerScore: playerScore,
  aiScore: aiScore,
  roundNumber: round,
);
```

## 📊 Example Usage

### Display Mission Stats
```dart
final stats = ProgressionStore.getMissionStats(3);
final formatted = ProgressionHelper.getFormattedStats(3);

print('Stage 3 - Precision Landing');
print('Medal: ${formatted['medal']} ${formatted['medal_emoji']}');
print('Attempts: ${formatted['attempts']}');
print('Best Speed: ${formatted['landing_speed']}');
print('Best Fuel: ${formatted['fuel_remaining']}');
print('Best Time: ${formatted['time']}');
```

### Check Unlocking
```dart
if (!ProgressionStore.isStageUnlocked(5)) {
  showDialog('Complete Stage 4 first!');
  return;
}
```

### Track AI Learning
```dart
final aiStats = ProgressionStore.getAIBattleStats(1);
final trend = aiStats.aiImprovementTrend;

print(ProgressionHelper.getAIImprovementText(trend));
// "AI is learning rapidly! 🚀"
```

### Player Rank
```dart
String rank = ProgressionHelper.getPlayerRank();
// "Expert Pilot", "Master Pilot", etc.
```

## 🧪 Testing Commands

```dart
// Reset all progress
await ProgressionStore.resetAll();

// Reset specific mission
await ProgressionStore.resetMission(3);

// Manually set a medal (for testing)
await ProgressionStore.recordMissionAttempt(
  stage: 1,
  performance: MissionPerformance(
    landingSpeed: 5.0,   // Very good
    fuelRemaining: 90.0, // Excellent
    timeSeconds: 6.0,    // Fast
    crashed: false,
  ),
  maxSpeed: 40.0,
  maxTime: 12.0,
);
```

## 🎨 Next Steps (UI Integration)

The code infrastructure is complete. Next steps for full integration:

1. **Mission Select Screen**
   - Show medal icons for each stage
   - Display lock icon for locked stages
   - Show attempt count
   - Add "Best Performance" display

2. **Game Over Screen**
   - Show earned medal with animation
   - Display score breakdown (speed/fuel/time)
   - Show improvement over previous best
   - Unlock notification for next stage

3. **Stats/Progress Screen**
   - Overall completion percentage
   - Player rank display
   - All medals overview
   - Best performances grid

4. **AI Battle Results**
   - Win/loss record
   - AI improvement graph
   - Learning trend indicator

5. **Settings Screen**
   - Add reset progress option (with confirmation)

## 🏆 Medal Thresholds by Stage

| Stage | Title | Max Speed | Max Time | Difficulty |
|-------|-------|-----------|----------|------------|
| 1 | Basic Descent | 40 m/s | 12s | Easy |
| 2 | Rotation Control | 35 m/s | 12s | Easy |
| 3 | Precision Landing | 30 m/s | 13s | Medium |
| 4 | Low Fuel Survival | 35 m/s | 14s | Medium |
| 5 | Hazard Dodge | 35 m/s | 15s | Hard |
| 6 | Wind Drift | 40 m/s | 14s | Hard |
| 7 | Night Landing | 25 m/s | 16s | Very Hard |

## 📝 Notes

- All data persists automatically
- Stats only improve, never decrease
- Stage 1 is always unlocked (for testing/retry)
- AI history limited to last 20 battles for performance
- Supports multiple battle types (different battleId values)
- Thread-safe with proper async/await
- Handles corrupted data gracefully

## ✨ Summary

The complete medal and progression system is now implemented with:
- ✅ **5-tier medal system** (None, Bronze, Silver, Gold, Platinum)
- ✅ **Weighted scoring** (Speed 40%, Fuel 35%, Time 25%)
- ✅ **Sequential unlocking** (Bronze required to proceed)
- ✅ **Comprehensive stats** (best scores + attempt tracking)
- ✅ **AI learning metrics** (for judges to monitor)
- ✅ **Persistent storage** (SharedPreferences)
- ✅ **Helper utilities** (for easy UI integration)
- ✅ **Complete documentation** (usage guide + examples)

**The code is ready!** UI integration can be done later as planned. 🚀

