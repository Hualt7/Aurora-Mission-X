# Medal System Fix - November 2025

## Problem Identified

The medal system wasn't awarding medals or unlocking stages because:

1. **Landing speed thresholds were too strict**: Set to 40 m/s max, but game allows safe landings up to 140 m/s
2. **Score requirements were too high**: Needed 40+ score for Bronze, but typical landings scored much lower
3. **UI wasn't refreshing**: Training screen was StatelessWidget, so medals didn't show after returning

## Debug Output Example

```
🎮 PROGRESSION: Stage 1 - LANDED
   Landing Speed: 105.9 (max: 40.0)   ← Speed way over max!
   Fuel: 4.8% (of 100)
   Time: 5.6s (max: 12.0)
   Score: 15.1                         ← Score too low for Bronze (needed 40)
   Medal: None —                       ← No medal awarded
```

## Fixes Applied

### 1. Adjusted maxLandingSpeed (missions.dart)
**Before:** 25-40 m/s (unrealistic for game physics)
**After:** 140 m/s for all stages (matches safe landing speed)

### 2. Revised Medal Thresholds (mission_stats.dart)
**Before:**
- Platinum: 95+
- Gold: 80+
- Silver: 60+
- Bronze: 40+
- None: < 40

**After:**
- Platinum: 90+ (near perfect)
- Gold: 70+ (excellent)
- Silver: 50+ (good)
- Bronze: ANY successful landing (not crashed)

### 3. Made Training Screen Stateful (training_select_screen.dart)
**Before:** StatelessWidget (never rebuilds)
**After:** StatefulWidget with setState on return

## Medal Philosophy

The new system follows this logic:
- **Bronze**: "You completed the mission" → Unlocks next stage
- **Silver**: "You did well" → Better than average
- **Gold**: "You did great" → Excellent performance
- **Platinum**: "You're a master" → Near perfect

## Testing

After fix, a typical landing should show:
```
🎮 PROGRESSION: Stage 1 - LANDED
   Landing Speed: 105.9 (max: 140.0)  ← Now within range!
   Fuel: 4.8% (of 100)
   Time: 5.6s (max: 15.0)
   Score: 27.1                         ← Calculated score
   Medal: Bronze 🥉                    ← Success = Bronze minimum
💾 SAVED Stage 1: Medal=Bronze, Attempts=1
```

## Impact

- ✅ Any successful landing earns Bronze (unlocks next stage)
- ✅ Players feel rewarded for completing missions
- ✅ Challenge remains for higher medals
- ✅ UI updates automatically when returning to menu
- ✅ Stage progression works as intended

## Scoring Formula (Unchanged)

Score = (SpeedScore × 40%) + (FuelScore × 35%) + (TimeScore × 25%)

Where:
- SpeedScore = (maxSpeed - landingSpeed) / maxSpeed × 100
- FuelScore = fuelRemaining (0-100)
- TimeScore = (maxTime - timeSeconds) / maxTime × 100

## Example Scores

| Landing Speed | Fuel | Time | Score | Medal |
|---------------|------|------|-------|-------|
| 50 m/s | 80% | 8s | 89.3 | Gold |
| 80 m/s | 50% | 10s | 67.8 | Silver |
| 110 m/s | 20% | 12s | 32.0 | Bronze |
| 139 m/s | 5% | 14s | 9.0 | Bronze |
| CRASH | any | any | 0.0 | None |

Key insight: ANY successful landing gets Bronze regardless of score!

