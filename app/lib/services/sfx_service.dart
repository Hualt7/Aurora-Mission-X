import 'package:flame_audio/flame_audio.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'settings_store.dart';

/// Centralized service for managing sound effects and haptic feedback
class SFXService {
  // Singleton pattern
  static final SFXService _instance = SFXService._internal();
  factory SFXService() => _instance;
  SFXService._internal();

  // Audio file paths
  static const String _crashSound = 'audio/crash.mp3';
  static const String _engineSound = 'audio/engine.mp3';
  static const String _touchdownSound = 'audio/touchdown.mp3';

  bool _initialized = false;
  bool _audioAvailable = true;

  /// Initialize audio system (call this once at app startup)
  Future<void> initialize() async {
    if (_initialized) return;
    
    // Disable audio on web due to format compatibility issues
    if (kIsWeb) {
      print('ℹ️ Audio disabled on web platform (use mobile for full experience)');
      _audioAvailable = false;
      _initialized = true;
      return;
    }
    
    try {
      // Pre-cache audio files for faster playback
      await FlameAudio.audioCache.loadAll([
        _crashSound,
        _engineSound,
        _touchdownSound,
      ]);
      _initialized = true;
      _audioAvailable = true;
      print('✅ SFX Service initialized successfully');
    } catch (e) {
      print('⚠️ Error initializing SFX Service: $e');
      _audioAvailable = false;
    }
  }

  /// Play crash sound effect
  Future<void> playCrash() async {
    if (!SettingsStore.enableSfx || !_audioAvailable) return;
    try {
      await FlameAudio.play(_crashSound, volume: 0.7);
    } catch (e) {
      // Silently fail on web - audio not supported
      if (!kIsWeb) {
        print('⚠️ Error playing crash sound: $e');
      }
    }
  }

  /// Play engine/thruster sound effect
  Future<void> playEngine() async {
    if (!SettingsStore.enableSfx || !_audioAvailable) return;
    try {
      await FlameAudio.play(_engineSound, volume: 0.4);
    } catch (e) {
      // Silently fail on web - audio not supported
      if (!kIsWeb) {
        print('⚠️ Error playing engine sound: $e');
      }
    }
  }

  /// Play touchdown/landing sound effect
  Future<void> playTouchdown() async {
    if (!SettingsStore.enableSfx || !_audioAvailable) return;
    try {
      await FlameAudio.play(_touchdownSound, volume: 0.6);
    } catch (e) {
      // Silently fail on web - audio not supported
      if (!kIsWeb) {
        print('⚠️ Error playing touchdown sound: $e');
      }
    }
  }

  /// Trigger light haptic feedback (for button taps, UI interactions)
  Future<void> lightHaptic() async {
    if (!SettingsStore.enableHaptics) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(duration: 30);
      }
    } catch (e) {
      print('⚠️ Error triggering light haptic: $e');
    }
  }

  /// Trigger medium haptic feedback (for successful actions)
  Future<void> mediumHaptic() async {
    if (!SettingsStore.enableHaptics) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(duration: 50);
      }
    } catch (e) {
      print('⚠️ Error triggering medium haptic: $e');
    }
  }

  /// Trigger heavy haptic feedback (for crashes, errors, impacts)
  Future<void> heavyHaptic() async {
    if (!SettingsStore.enableHaptics) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(duration: 100);
      }
    } catch (e) {
      print('⚠️ Error triggering heavy haptic: $e');
    }
  }

  /// Trigger success pattern (double pulse for landing)
  Future<void> successHaptic() async {
    if (!SettingsStore.enableHaptics) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(
          pattern: [0, 50, 100, 50],
          intensities: [0, 128, 0, 255],
        );
      }
    } catch (e) {
      print('⚠️ Error triggering success haptic: $e');
    }
  }

  /// Trigger error pattern (triple pulse for crashes)
  Future<void> errorHaptic() async {
    if (!SettingsStore.enableHaptics) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(
          pattern: [0, 80, 50, 80, 50, 80],
          intensities: [0, 255, 0, 255, 0, 255],
        );
      }
    } catch (e) {
      print('⚠️ Error triggering error haptic: $e');
    }
  }

  /// Play crash sound + heavy haptic feedback
  Future<void> onCrash() async {
    await Future.wait([
      playCrash(),
      errorHaptic(),
    ]);
  }

  /// Play touchdown sound + success haptic feedback
  Future<void> onLanding() async {
    await Future.wait([
      playTouchdown(),
      successHaptic(),
    ]);
  }

  /// Play hazard hit sound + heavy haptic
  Future<void> onHazardHit() async {
    await Future.wait([
      playCrash(),
      heavyHaptic(),
    ]);
  }
}

