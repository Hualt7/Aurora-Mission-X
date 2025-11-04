# Web Platform Notes

## 🌐 Running on Web (Chrome/Firefox/Safari)

The game is **fully playable on web**, but with some limitations due to platform differences.

---

## ✅ What Works on Web

- ✅ All game mechanics (lunar lander physics)
- ✅ Graphics and animations (starfield, particles, sprites)
- ✅ AI opponent in challenge mode
- ✅ Progression system (medals, leaderboard)
- ✅ Settings persistence
- ✅ All UI screens and navigation
- ✅ Button animations
- ✅ Stage selection and mission briefings

---

## ❌ What Doesn't Work on Web

### 1. Sound Effects (SFX)
**Issue**: Web browsers have strict audio format requirements. The `.mp3` files cause `MEDIA_ELEMENT_ERROR: Format error (Code: 4)`.

**Status**: **Disabled on web** to prevent console errors.

**Solution**: Audio will work on mobile (Android/iOS). For web support, audio files would need to be:
- Converted to `.ogg` or `.wav` format
- Properly configured in `pubspec.yaml` with both formats
- flame_audio would need to use format detection

**Workaround**: Test on mobile device for full audio experience.

### 2. Haptic Feedback (Vibration)
**Issue**: Web browsers don't support the Vibration API used by the Flutter `vibration` package.

**Status**: **Gracefully fails** (no errors, just no vibration).

**Workaround**: Test on mobile device for haptic feedback.

### 3. Adaptive App Icon
**Issue**: Web apps don't use launcher icons the same way as mobile apps.

**Status**: Uses `favicon.png` instead (located in `web/` folder).

**Solution**: For Progressive Web App (PWA) support:
- Update `web/manifest.json` with proper icons
- Add icons to `web/icons/` directory
- Configure service worker for offline support

---

## ⚠️ Known Issues on Web

### UI Overflow Warnings
You may see console warnings like:
```
RenderFlex overflowed by 2.0 pixels on the bottom.
RenderFlex overflowed by 16 pixels on the bottom.
```

**Cause**: Small screen sizes or browser zoom levels can cause minor layout overflows.

**Status**: **Fixed** - Added `SingleChildScrollView` to splash screen.

**Impact**: Visual - doesn't affect gameplay, just causes warnings in debug console.

### Audio Error Messages (Before Fix)
```
AudioPlayers Exception: Format error (Code: 4)
⚠️ Error playing crash sound: PlatformException...
```

**Status**: **Fixed** - Audio now disabled on web with clean message:
```
ℹ️ Audio disabled on web platform (use mobile for full experience)
```

---

## 🚀 Recommended Testing Approach

### For Development/Testing
1. **Web (Chrome)**: Quick testing of gameplay mechanics, UI, and AI
2. **Mobile (Android/iOS)**: Full experience with audio and haptics

### For Best Experience
1. Build and install on actual mobile device:
   ```bash
   flutter build apk --release
   # or
   flutter build ios --release
   ```
2. Test all features including:
   - Sound effects
   - Haptic feedback
   - App icon
   - Performance

---

## 🔧 How to Enable Audio on Web (Advanced)

If you need audio on web, follow these steps:

### 1. Convert Audio Files
```bash
# Install ffmpeg if not already installed
sudo apt install ffmpeg

# Convert to OGG (better web support)
ffmpeg -i assets/audio/crash.mp3 assets/audio/crash.ogg
ffmpeg -i assets/audio/engine.mp3 assets/audio/engine.ogg
ffmpeg -i assets/audio/touchdown.mp3 assets/audio/touchdown.ogg
```

### 2. Update pubspec.yaml
```yaml
flutter:
  assets:
    - assets/audio/crash.mp3
    - assets/audio/crash.ogg
    - assets/audio/engine.mp3
    - assets/audio/engine.ogg
    - assets/audio/touchdown.mp3
    - assets/audio/touchdown.ogg
```

### 3. Update SFX Service
Modify `lib/services/sfx_service.dart` to detect platform and use appropriate format:
```dart
import 'package:flutter/foundation.dart' show kIsWeb;

class SFXService {
  static String _getAudioPath(String name) {
    final extension = kIsWeb ? 'ogg' : 'mp3';
    return 'audio/$name.$extension';
  }
  
  static final String _crashSound = _getAudioPath('crash');
  // etc...
}
```

### 4. Remove Web Audio Disable
Remove the `kIsWeb` check in `initialize()` method.

---

## 📊 Performance Comparison

| Feature | Web | Mobile |
|---------|-----|--------|
| Frame Rate | 60 FPS ✅ | 60 FPS ✅ |
| Loading Time | Fast ✅ | Fast ✅ |
| Graphics | Full ✅ | Full ✅ |
| Audio | ❌ | ✅ |
| Haptics | ❌ | ✅ |
| App Icon | ⚠️ Favicon | ✅ |
| Offline Play | ❌ | ✅ |

---

## 🎮 Web Deployment Tips

### For GitHub Pages or Static Hosting
```bash
# Build for web
flutter build web --release

# Deploy files from build/web/
# Upload to: GitHub Pages, Netlify, Vercel, Firebase Hosting, etc.
```

### For Progressive Web App (PWA)
1. Update `web/manifest.json` with app details
2. Add service worker for offline support
3. Configure icons in `web/icons/`
4. Test with Chrome DevTools → Application → Manifest

### Security Considerations
- Audio/video require HTTPS in production
- Some APIs (vibration, fullscreen) require user gesture
- CORS may affect asset loading from CDN

---

## ✅ Testing Checklist for Web

- [ ] Game launches without errors
- [ ] All screens render correctly
- [ ] Stage selection works
- [ ] Game physics work correctly
- [ ] Landing detection accurate
- [ ] AI opponent functions in challenge mode
- [ ] Medals are awarded correctly
- [ ] Leaderboard saves and loads
- [ ] Settings persist between sessions
- [ ] No audio errors in console
- [ ] UI doesn't overflow on different screen sizes
- [ ] Performance is smooth (60 FPS)

---

## 📝 Summary

**For Testing**: Web is great for quick iteration and testing gameplay mechanics.

**For Release**: Mobile is the primary target platform for full audio/haptic experience.

**For Users**: Deploy web version for easy access, but promote mobile app for best experience.

---

## 🐛 Troubleshooting Web Issues

### Game is slow
- Check browser hardware acceleration is enabled
- Close other tabs/applications
- Try in incognito mode (disables extensions)

### UI looks wrong
- Clear browser cache
- Hard refresh (Ctrl+Shift+R)
- Try different zoom level (100% recommended)

### Controls not working
- Click inside game area to focus
- Check keyboard layout (WASD vs arrow keys)
- Try different browser

---

## 📞 Support

If you encounter issues not covered here:
1. Check console for errors (F12 → Console)
2. Test on mobile device for comparison
3. File issue with browser version and error details

**Remember**: Web is a secondary platform. For the full Justitia Quest experience with audio and haptics, use the mobile app! 📱🚀

