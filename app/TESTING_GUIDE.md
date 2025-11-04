# Testing Guide for New Features

## 🎵 How to Test Sound Effects (SFX)

### Prerequisites
1. Make sure your device volume is on
2. Open Settings in the app and ensure "SFX / Thruster Audio" is enabled

### Test Steps
1. **Start a Mission**
   - From home screen, tap "START MISSION"
   - Select any stage

2. **Test Landing Sound**
   - Land gently on the landing pad
   - You should hear `touchdown.mp3` play
   - You should feel a **double pulse vibration** (success pattern)

3. **Test Crash Sound**
   - Land too fast or miss the pad
   - You should hear `crash.mp3` play
   - You should feel a **triple pulse vibration** (error pattern)

4. **Test Hazard Hit Sound**
   - In a stage with hazards (rocks), collide with one
   - You should hear `crash.mp3` play
   - You should feel a **heavy single pulse vibration**

---

## 📳 How to Test Vibration

### Quick Test
1. Go to **Settings** screen
2. Find "Vibration on Impact" toggle
3. Tap the "Test Vibration" button
4. You should feel a brief vibration

### In-Game Test
1. **Button Haptics**: Tap any button → feel light vibration (30ms)
2. **Landing Haptics**: Land successfully → feel double pulse
3. **Crash Haptics**: Crash → feel triple pulse
4. **Hazard Haptics**: Hit hazard → feel heavy pulse

### Disable Test
1. Go to Settings
2. Turn OFF "Vibration on Impact"
3. Play a mission and crash
4. You should **not** feel any vibration
5. Turn it back ON and crash again
6. Vibration should return

---

## 🎨 How to Test Splash Screen

### What to Look For
1. **Start the app** (or force close and reopen)
2. You should see:
   - ✨ **Animated starfield** with twinkling stars
   - 🚀 **Rotating rocket icon** in the center with gradient
   - 📱 **Pulsing animation** on the rocket
   - 🌌 **Aurora gradient** overlay
   - 📊 **"JUSTITIA QUEST"** title with gradient effect
   - 🎯 **Status dots** at the bottom
   - ⏳ **Loading progress bar**

3. **Animation Timeline**:
   - 0-800ms: Fade in
   - Continuous: Rocket pulses (0.95x to 1.05x scale)
   - Continuous: Rocket rotates (3 seconds per rotation)
   - 2500ms: Transition to home screen

---

## 🔘 How to Test Button Animations

### Test Steps
1. Go to any screen with buttons (Home, Settings, Game Over, etc.)
2. **Tap and hold** any button
3. You should:
   - See the button **scale down** to 96% size
   - Feel a **light vibration** (if haptics enabled)
4. Release the button
5. Button should **scale back up** smoothly

### Best Buttons to Test
- "START MISSION" (home screen)
- "AI CHALLENGE" (home screen)
- "RETRY MISSION" (game over screen)
- "← BACK" buttons (various screens)
- Stage selection buttons

---

## 📱 How to Test App Icon

### Android
1. **Exit the app** completely
2. Go to your **home screen** or **app drawer**
3. Find "Justitia Quest" app
4. You should see:
   - 🚀 Cyan rocket with thrust flames
   - ⭐ Stars in background
   - 🌌 Aurora gradient effect
   - Dark space background (#0A0F1A)

### Different Views
- **Home screen**: Standard icon
- **App drawer**: Standard icon
- **Recent apps**: Standard icon
- **Settings → Apps**: Adaptive icon (if Android 8.0+)

### Adaptive Icon (Android 8.0+)
On supported devices, you should see:
- **Background**: Solid dark color (#0A0F1A)
- **Foreground**: Rocket icon (can be masked by launcher)
- May appear circular, square, or rounded depending on your launcher

---

## 🎮 Integration Test (Full Experience)

### Complete Playthrough Test
1. **Launch App**
   - See enhanced splash screen (2.5 seconds)
   - Feel no vibration (splash is passive)

2. **Home Screen**
   - Tap settings button → feel light haptic
   - Tap "START MISSION" → feel light haptic

3. **Stage Select**
   - Tap a stage → feel light haptic

4. **Mission Brief**
   - Tap "LAUNCH MISSION" → feel light haptic

5. **Gameplay**
   - Control lander (no haptic during flight)
   - Land successfully:
     * Hear touchdown sound
     * Feel success haptic (double pulse)
   - Or crash:
     * Hear crash sound
     * Feel error haptic (triple pulse)

6. **Game Over Screen**
   - Tap "RETRY MISSION" → feel light haptic
   - Retry and hit a hazard:
     * Hear crash sound
     * Feel heavy haptic

7. **Settings**
   - Toggle SFX off
   - Play mission → no sound but still vibration (if enabled)
   - Toggle vibration off
   - Play mission → sound but no vibration (if SFX enabled)
   - Toggle both back on
   - Test again → both work

---

## 🐛 Troubleshooting

### No Sound
- ✅ Check device volume
- ✅ Check Settings → SFX toggle is ON
- ✅ Try on real device (emulator audio can be unreliable)
- ✅ Restart app

### No Vibration
- ✅ Check Settings → Vibration toggle is ON
- ✅ Test on real device (emulators don't support vibration)
- ✅ Check device settings (some phones have master vibration toggle)
- ✅ Try "Test Vibration" button in Settings

### Icon Not Showing
- ✅ Uninstall and reinstall the app
- ✅ Run: `dart run flutter_launcher_icons`
- ✅ Clear launcher cache (varies by device)
- ✅ Restart device

### Splash Screen Issues
- ✅ Force close app completely
- ✅ Clear app cache
- ✅ Rebuild app: `flutter clean && flutter build apk`

---

## ✅ Expected Behavior Summary

| Event | Sound | Vibration | Animation |
|-------|-------|-----------|-----------|
| App Launch | ❌ | ❌ | ✅ Splash animations |
| Button Tap | ❌ | ✅ Light (30ms) | ✅ Scale to 0.96x |
| Safe Landing | ✅ touchdown.mp3 | ✅ Double pulse | ✅ Mission complete UI |
| Crash | ✅ crash.mp3 | ✅ Triple pulse | ✅ Mission failed UI |
| Hazard Hit | ✅ crash.mp3 | ✅ Heavy (100ms) | ✅ Mission failed UI |
| Settings Toggle | ❌ | ✅ Light (30ms) | ✅ Switch animation |

---

## 📊 Performance Notes

- **Audio**: Pre-cached at startup, no loading delay
- **Haptics**: Instant response, < 5ms latency
- **Animations**: 60 FPS smooth on most devices
- **Icon**: Standard size, no performance impact
- **Memory**: SFX service uses singleton pattern (efficient)

---

## 🎯 Quality Checklist

Before considering the feature complete, verify:

- [ ] All sounds play correctly
- [ ] All haptic patterns work
- [ ] Splash screen animations are smooth
- [ ] Button feedback is responsive
- [ ] App icon displays correctly
- [ ] Settings toggles work properly
- [ ] No crashes or errors
- [ ] Works on both debug and release builds
- [ ] Performance is acceptable (60 FPS)
- [ ] User preferences persist after app restart

---

## 📝 Known Limitations

1. **Audio on Web**: May not work reliably (web audio limitations)
2. **Vibration on iOS**: Requires actual device (simulator doesn't support)
3. **Adaptive Icons**: Only on Android 8.0+ (API 26+)
4. **Haptic Patterns**: Some older devices may only support simple vibration

---

## 🎉 What's New Summary

You've successfully added:
- ✅ Complete SFX system with 3 sounds
- ✅ Sophisticated haptic feedback with patterns
- ✅ Beautiful animated splash screen
- ✅ Custom app icon with adaptive support
- ✅ Enhanced button animations with haptics
- ✅ User settings for full control
- ✅ Professional polish and UX improvements

**Enjoy your enhanced Justitia Quest experience! 🚀🎮**

