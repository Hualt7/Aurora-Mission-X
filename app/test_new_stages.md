# Testing New Stages (8-15)

## How to Test the New Stages

Since the new stages (8-15) are locked by progression, here are ways to test them:

### Option 1: Quick Test via Code Modification
Temporarily modify `lib/services/progression_store.dart` to unlock all stages:

```dart
// In getHighestUnlockedStage()
return 15; // Temporarily unlock all stages
```

Then rebuild and you can select any stage from the stage selection screen.

### Option 2: Complete Previous Stages
Play through stages 1-7 to naturally unlock the new stages.

### Option 3: Reset Progress and Use Debug Mode
Clear your browser's localStorage to reset progress, or add a debug button to unlock all stages.

## New Stages Added

### Stage 8: Horizontal Transit
- **Start**: Left side (20% from left)
- **Landing Pad**: Right side (80% from left)
- **Challenge**: Fly horizontally across the screen
- **Fuel**: 120 (generous for learning)

### Stage 9: Canyon Crossing
- **Start**: Far left
- **Landing Pad**: Far right
- **Challenge**: Cross with headwind (-30) and hazards!
- **Fuel**: 100

### Stage 10: Diagonal Descent
- **Start**: Upper left
- **Landing Pad**: Lower right
- **Challenge**: Navigate diagonally downward with wind
- **Fuel**: 90

### Stage 11: Precision Platform Hop
- **Start**: Left platform
- **Landing Pad**: Right platform (nearby)
- **Challenge**: Short hop without overshooting
- **Fuel**: 50 (limited!)

### Stage 12: Uphill Climb
- **Start**: Lower left
- **Landing Pad**: Upper right
- **Challenge**: Climb upward while moving right
- **Fuel**: 110

### Stage 13: Storm Traverse
- **Start**: Left
- **Landing Pad**: Right
- **Challenge**: Strong wind (60) + hazards!
- **Fuel**: 120

### Stage 14: Night Transit
- **Start**: Left
- **Landing Pad**: Right
- **Challenge**: Horizontal flight in darkness
- **Fuel**: 100

### Stage 15: Ultimate Challenge
- **Start**: Far left, high up
- **Landing Pad**: Far right, low down
- **Challenge**: Low fuel (60), wind, hazards, long journey
- **The final test!**

## Testing Checklist

- [ ] Stage 8: Verify lander starts on left, pad is on right
- [ ] Stage 9: Verify wind pushes lander back, hazards appear
- [ ] Stage 10: Verify diagonal movement challenge
- [ ] Stage 11: Verify limited fuel adds difficulty
- [ ] Stage 12: Verify upward movement is required
- [ ] Stage 13: Verify strong wind + hazards combination
- [ ] Stage 14: Verify night mode + horizontal movement
- [ ] Stage 15: Verify all challenges combined

## Quick Unlock for Testing

Add this to your browser console when the game is running:
```javascript
localStorage.setItem('highest_unlocked_stage', '15');
location.reload();
```

This will unlock all stages immediately for testing!

