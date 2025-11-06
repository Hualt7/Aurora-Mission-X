# 🔓 Debug Unlock All Stages Button

## What Was Added

A **temporary testing button** to unlock all 14 stages instantly for testing purposes.

## Location

The button appears on the **Training Program** screen (Stage Selection), in the footer area **above** the leaderboard button.

## Button Style

- **Color**: Orange (`#FF6B00`) to stand out as a debug feature
- **Label**: "🔓 UNLOCK ALL STAGES (DEBUG)"
- **Feedback**: Shows a green snackbar message when clicked

## How It Works

When clicked, the button:
1. Calls `ProgressionStore.setHighestUnlockedStage(14)`
2. Creates bronze medal completion for all stages 1-14
3. Refreshes the screen to show all stages unlocked
4. Displays a success message: "🔓 All stages unlocked for testing!"

## Code Location

### Button UI
**File**: `lib/screens/training_select_screen.dart`  
**Lines**: 234-279

```dart
// DEBUG: Unlock All Stages Button (TODO: Remove before production)
GestureDetector(
  onTap: () async {
    await ProgressionStore.setHighestUnlockedStage(14);
    // ... shows snackbar and refreshes
  },
  child: Container(
    // Orange border and background
    decoration: BoxDecoration(
      color: const Color(0x11FF6B00),
      border: Border.all(color: const Color(0xFFFF6B00)),
    ),
    child: const Text('🔓 UNLOCK ALL STAGES (DEBUG)'),
  ),
)
```

### Backend Method
**File**: `lib/services/progression_store.dart`  
**Lines**: 276-301

```dart
static Future<void> setHighestUnlockedStage(int maxStage) async {
  // Creates completed stats with bronze medals for all stages
  for (int stage = 1; stage <= maxStage; stage++) {
    // ... creates MissionStats with Medal.bronze
  }
  await _save();
}
```

## How to Use

1. **Run the app**
   ```bash
   flutter run -d web-server --web-port=8081
   # or
   flutter run -d chrome
   ```

2. **Navigate** to Training Program (click "START MISSION")

3. **Scroll down** to see the footer with buttons

4. **Click** the orange "🔓 UNLOCK ALL STAGES (DEBUG)" button

5. **All stages** will immediately unlock!

## How to Remove (Before Production)

### Option 1: Comment Out the Button
In `training_select_screen.dart`, comment out lines 234-280:

```dart
// DEBUG: Unlock All Stages Button (TODO: Remove before production)
/*
GestureDetector(
  onTap: () async { ... },
  child: Container( ... ),
),
Gap.md,
*/
```

### Option 2: Delete the Button
Remove the entire block from lines 234-280 in `training_select_screen.dart`.

### Option 3: Conditional Display
Show only in debug mode:

```dart
if (kDebugMode) ...[
  // DEBUG: Unlock All Stages Button
  GestureDetector( ... ),
  Gap.md,
],
```

Add import:
```dart
import 'package:flutter/foundation.dart' show kDebugMode;
```

## Visual Appearance

```
┌─────────────────────────────────────────┐
│  🔓 UNLOCK ALL STAGES (DEBUG)          │  ← Orange border
│                                         │     Orange text
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│  🏆 VIEW LEADERBOARD                   │  ← Cyan border
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│  AI CHALLENGE (BETA)                   │  ← Gradient blue
└─────────────────────────────────────────┘
```

## Why This Helps

✅ **Fast Testing**: No need to complete stages 1-7 to test stages 8-14
✅ **Easy Reset**: Can test from scratch anytime
✅ **Time Saver**: Test new features immediately
✅ **Clear Intent**: Orange color makes it obvious it's a debug tool  

## Security Note

⚠️ This button should **NOT** be in production releases!  
✅ It's clearly marked "DEBUG" in the code  
✅ TODO comment reminds to remove it  
✅ Orange styling makes it visually distinct  

## Alternative: Console Method

If you prefer not to use the button, you can also unlock stages via browser console:

```javascript
localStorage.setItem('highest_unlocked_stage', '14');
location.reload();
```

But the button is much more convenient! 🎮✨

---

**Created**: November 4, 2025
**Updated**: November 6, 2025 (Stage 3 removed, now 14 total stages)
**Purpose**: Testing all stages (especially redesigned stages 8-14)
**Status**: Temporary (remove before production)  

