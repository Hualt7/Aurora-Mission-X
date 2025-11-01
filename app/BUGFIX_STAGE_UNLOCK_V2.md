# Bug Fix - Stages Not Unlocking After Mission Complete (v2)

## Problem

After completing a stage and earning a medal:
1. Click EXIT to return to Training Program
2. The medal doesn't show on the completed stage
3. The next stage remains locked (gray with lock icon)
4. User has to navigate away and back for changes to appear

## Root Cause

The `TrainingSelectScreen` wasn't receiving notification that the mission was completed. The lifecycle methods (`initState`, `didChangeDependencies`) don't reliably fire when navigating back via `Navigator.pop()` because Flutter reuses the existing widget instance from the navigation stack.

## Solution: Callback Chain

Implemented a callback chain that propagates completion signals back through the navigation stack:

### 1. Game Screen Returns Success Signal

When user clicks EXIT after completing a mission:

```dart
// lib/screens/game_screen.dart
AuroraButton(
  label: 'EXIT',
  onTap: () {
    // Pop and return a signal to refresh
    Navigator.pop(context, true);  // ← Returns true on exit
  },
)
```

### 2. Stage Brief Screen Forwards Signal

The stage brief screen waits for the game to complete and forwards the signal:

```dart
// lib/screens/stage_brief_screen.dart
onTap: () async {
  // Wait for game to complete and check if we should refresh
  final shouldRefresh = await AuroraNav.pushSlideUp(
    context: context,
    page: GameScreen(mission: mission),
  );
  
  // If game was completed, pop back to training select with refresh signal
  if (shouldRefresh == true && context.mounted) {
    Navigator.pop(context, true);  // ← Forward the signal
  }
}
```

### 3. Training Select Screen Receives Signal and Refreshes

The training select screen awaits the navigation result and rebuilds:

```dart
// lib/screens/training_select_screen.dart
onStart: () async {  // ← Made async
  if (!isUnlocked) {
    // Show locked dialog
    return;
  }
  
  // Navigate to stage brief and wait for result
  final shouldRefresh = await AuroraNav.pushSlideUp(
    context: context,
    page: StageBriefScreen(mission: missionConfig),
  );
  
  // If mission was completed, refresh to show new medals/unlocks
  if (shouldRefresh == true && context.mounted) {
    print('🔄 Training Screen: Mission completed, refreshing');
    setState(() {});  // ← Rebuild with fresh data!
  }
}
```

## Flow Diagram

```
User completes mission
        ↓
[Game Screen] EXIT button clicked
        ↓ (returns true)
[Stage Brief Screen] receives true
        ↓ (pops and returns true)
[Training Select Screen] receives true
        ↓
setState() called → Screen rebuilds
        ↓
ProgressionStore.getMissionStats() called
        ↓
✅ New medals appear
✅ Next stage unlocks
```

## Additional Improvements

Also added debug logging to track screen lifecycle:

```dart
class _TrainingSelectScreenState extends State<TrainingSelectScreen> 
    with WidgetsBindingObserver {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    print('🔄 Training Screen: initState');
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    print('🔄 Training Screen: didChangeDependencies');
    // Also trigger rebuild here as backup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }
}
```

## Testing

1. **Complete Stage 1:**
   - Play Stage 1
   - Land successfully
   - See medal on game over screen
   - Click EXIT

2. **Verify Immediate Update:**
   - ✅ Training Screen shows immediately
   - ✅ Stage 1 has medal emoji (🥉🥈🥇💎)
   - ✅ Stage 2 is unlocked (no lock icon, cyan colors)
   - ✅ Can click START on Stage 2

3. **Check Debug Logs:**
   ```
   🎮 PROGRESSION: Stage 1 - LANDED
   💾 SAVED Stage 1: Medal=Bronze, Attempts=1
   🔄 Training Screen: Mission completed, refreshing
   ```

## Technical Details

### Why This Works

1. **`await` on navigation:** We wait for the screen to pop before continuing
2. **Return values:** Each screen returns `true` when mission completes
3. **Explicit setState:** We manually trigger rebuild instead of relying on lifecycle
4. **context.mounted check:** Ensures widget still exists before calling setState

### Alternative Approaches Considered

- ❌ Lifecycle methods (`didChangeDependencies`) - unreliable for pop navigation
- ❌ Global state management - overkill for this use case
- ❌ Timer-based polling - wasteful and laggy
- ✅ **Callback chain** - explicit, reliable, efficient

## Files Modified

1. `lib/screens/game_screen.dart`
   - EXIT button returns `true` instead of just popping

2. `lib/screens/stage_brief_screen.dart`
   - START button made async, awaits game result
   - Forwards completion signal back to training screen

3. `lib/screens/training_select_screen.dart`
   - Mission card onStart made async
   - Awaits navigation result
   - Calls setState() when mission completes
   - Added WidgetsBindingObserver for additional lifecycle monitoring

## Impact

✅ **Immediate Feedback:** Medals appear instantly on return  
✅ **Smooth UX:** No navigation workarounds needed  
✅ **Reliable:** Works every time, no race conditions  
✅ **Debug-Friendly:** Console logs show exactly what's happening  
✅ **Professional:** App feels responsive and polished

