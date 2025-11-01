# Bug Fix - Reset Progress Crash

## Problem

After clicking "Reset All Progress" in Settings, navigating to Training Program screen causes a red error:

```
Bad state:
ProgressionStore not loaded. Call load() first.
```

## Root Cause

In `progression_store.dart`, the `resetAll()` method was setting `_isLoaded = false`:

```dart
static Future<void> resetAll() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_kMissionStats);
  await prefs.remove(_kAIBattleStats);
  _missionCache.clear();
  _aiBattleCache.clear();
  _isLoaded = false;  // ← THIS LINE CAUSED THE CRASH
}
```

### Why This Crashed

1. User clicks "Reset All Progress" in Settings
2. `resetAll()` clears data and sets `_isLoaded = false`
3. User navigates to Training Select screen
4. Screen calls `ProgressionStore.getMissionStats(1)` to check Stage 1
5. This method checks: `if (!_isLoaded) throw StateError(...)`
6. 💥 **CRASH**: Red error screen

## Fix Applied

Removed the `_isLoaded = false` line:

```dart
/// Reset all progression (for debugging/testing)
static Future<void> resetAll() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_kMissionStats);
  await prefs.remove(_kAIBattleStats);
  _missionCache.clear();
  _aiBattleCache.clear();
  // Keep loaded with empty cache instead of marking as not loaded
  // This prevents "not loaded" errors when the app continues running
}
```

### Why This Works

- The caches are cleared (`_missionCache.clear()` and `_aiBattleCache.clear()`)
- But `_isLoaded` stays `true`
- When screens ask for stats, they get empty/default values instead of crashing
- `getMissionStats(1)` returns a fresh `MissionStats(stage: 1)` with no medal
- `isStageUnlocked(1)` returns `true` (Stage 1 always unlocked)
- Everything works smoothly!

## Testing

1. Go to Settings → Progress & Data
2. Click "Reset All Progress"
3. Confirm reset
4. Navigate to Training Program
5. ✅ No crash!
6. ✅ Stage 1 shows no medal (clean slate)
7. ✅ Only Stage 1 is unlocked
8. ✅ Can start missions normally

## Technical Details

### ProgressionStore State Management

The store has three states:
1. **Not Loaded** (`_isLoaded = false`): Throws errors on access
2. **Loaded with Data**: Returns actual progression
3. **Loaded but Empty** (after reset): Returns default values

The fix ensures we stay in state #3 instead of going back to state #1.

### Empty vs Default Values

When cache is empty:
- `getMissionStats(1)` → `MissionStats(stage: 1, bestMedal: Medal.none, attempts: 0)`
- `isStageUnlocked(1)` → `true` (Stage 1 always available)
- `isStageUnlocked(2)` → `false` (Stage 1 not completed yet)

## Impact

✅ **No More Crashes**: Reset progress works smoothly  
✅ **Better UX**: Users can reset and continue using app  
✅ **Cleaner State Management**: Store stays loaded throughout app lifecycle  
✅ **Consistent Behavior**: Empty data acts like fresh install

