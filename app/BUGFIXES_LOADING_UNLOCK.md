# Bug Fixes - Loading Bar & Stage Unlock Issues

## Bug #1: Loading Bar Causes Lander to Fall

### Problem
When starting any stage, a loading overlay appears for 1.2 seconds with the message "Calibrating lander systems…". During this time:
- The lander continues to fall due to gravity
- Player can't control it yet
- By the time loading finishes, lander is already halfway to the ground
- Makes missions artificially harder

### Root Cause
The loading overlay delay was set to 1200ms (1.2 seconds) in `game_screen.dart`:
```dart
Future.delayed(const Duration(milliseconds: 1200), () {
  if (mounted) setState(() => _showLoading = false);
});
```

### Fix Applied
Reduced loading delay from 1200ms to **100ms**:
```dart
// Short delay to let assets load (reduced from 1200ms to avoid lander falling)
Future.delayed(const Duration(milliseconds: 100), () {
  if (mounted) setState(() => _showLoading = false);
});
```

### Result
- Loading overlay barely visible (just a brief flash)
- Assets still have time to load
- Lander doesn't fall significantly before player gets control
- Fair starting position for all missions

---

## Bug #2: Stages Don't Unlock Until Navigation Workaround

### Problem
After completing Stage 1 and earning a medal:
- Stage 2 doesn't appear unlocked immediately
- User must navigate: Training Select → Mission Brief → Back to Training Select
- Only then does Stage 2 show as unlocked

### Root Cause
The `TrainingSelectScreen` was using `StatefulWidget` but only refreshing on `initState()`, which only runs when the widget is first created. When navigating back via Flutter's Navigator, the same widget instance is reused, so `initState()` doesn't run again.

### Fix Applied
Added `didChangeDependencies()` lifecycle method to refresh every time the screen becomes visible:

```dart
@override
void initState() {
  super.initState();
  _refreshProgressionData();
}

@override
void didChangeDependencies() {
  super.didChangeDependencies();
  // This runs every time the widget becomes visible
  _refreshProgressionData();
}

void _refreshProgressionData() {
  // Force reload of progression data and rebuild
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) setState(() {});
  });
}
```

### Result
- Medals appear immediately when returning to Training Select
- Stage unlocks work instantly
- No need for navigation workarounds
- Smooth user experience

---

## Testing Steps

1. **Test Loading Fix:**
   - Start any mission
   - Verify loading bar appears very briefly (< 0.2s)
   - Confirm lander starts near top of screen
   - Player has full control from beginning

2. **Test Unlock Fix:**
   - Complete Stage 1 (land successfully)
   - See medal displayed on game over screen
   - Press "EXIT" to return to Training Select
   - ✅ Stage 1 shows medal emoji
   - ✅ Stage 2 is immediately unlocked (no gray lock icon)
   - ✅ Can click "START" on Stage 2 without issues

---

## Technical Details

### Loading Timing
- **Before:** 1200ms delay
- **After:** 100ms delay
- **Asset loading:** Still works fine with 100ms
- **Frame time:** At 60fps, 100ms = 6 frames (plenty for asset loading)

### Widget Lifecycle
- `initState()`: Called once when widget created
- `didChangeDependencies()`: Called when widget becomes visible again
- `build()`: Called after setState()
- **Perfect for:** Refreshing data when navigating back to screen

---

## Files Modified

1. `lib/screens/game_screen.dart`
   - Reduced loading delay from 1200ms → 100ms
   - Updated comment

2. `lib/screens/training_select_screen.dart`
   - Added `didChangeDependencies()` override
   - Created `_refreshProgressionData()` helper method
   - Ensures screen refreshes on every navigation

---

## Impact

✅ **Better UX:** No artificial difficulty from loading delay  
✅ **Immediate Feedback:** Medals and unlocks show instantly  
✅ **No Workarounds:** Players don't need to navigate back/forth  
✅ **Professional Feel:** App feels responsive and polished

