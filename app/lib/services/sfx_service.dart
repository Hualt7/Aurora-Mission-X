import 'package:flame_audio/flame_audio.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'settings_store.dart';

/// Centralized service for managing sound effects and haptic feedback
class SFXService {
  // Singleton pattern
  static final SFXService _instance = SFXService._internal();
  factory SFXService() => _instance;
  SFXService._internal();

  // Audio filenames (FlameAudio is already prefixed to assets/audio/)
  static const String _crashFile = 'crash.mp3';
  static const String _engineFile = 'engine.mp3';
  static const String _touchdownFile = 'touchdown.mp3';

  bool _initialized = false;
  bool _audioAvailable = true;
  final AudioPlayer _fallbackPlayer = AudioPlayer();

  /// Initialize audio system (call this once at app startup)
  Future<void> initialize() async {
    if (_initialized) {
      print('ℹ️ SFX Service already initialized');
      return;
    }

    print('🎵 Starting SFX Service initialization...');

    // Disable audio on web due to format compatibility issues
    if (kIsWeb) {
      print('ℹ️ Audio disabled on web platform (use mobile for full experience)');
      _audioAvailable = false;
      _initialized = true;
      return;
    }

    try {
      // Configure global audio context FIRST before loading any audio
      print('🎵 Configuring audio context...');
      try {
        await AudioPlayer.global.setAudioContext(
          AudioContext(
            android: AudioContextAndroid(
              isSpeakerphoneOn: false,
              stayAwake: false,
              contentType: AndroidContentType.sonification,
              usageType: AndroidUsageType.assistanceSonification,
              audioFocus: AndroidAudioFocus.gainTransientMayDuck,
            ),
            iOS: AudioContextIOS(
              category: AVAudioSessionCategory.playback,
              options: {
                AVAudioSessionOptions.mixWithOthers,
                AVAudioSessionOptions.duckOthers,
              },
            ),
          ),
        );
        print('✅ Audio context configured');
      } catch (e) {
        print('⚠️ Audio context setup warning: $e');
      }

      // Configure fallback player for reliable short SFX
      print('🎵 Setting up fallback player...');
      await _fallbackPlayer.setPlayerMode(PlayerMode.lowLatency);
      await _fallbackPlayer.setReleaseMode(ReleaseMode.stop);
      await _fallbackPlayer.setVolume(1.0);
      print('✅ Fallback audio player ready');

      // Pre-cache audio files for faster playback
      print('🎵 Pre-caching audio files...');
      await FlameAudio.audioCache.loadAll([
        _crashFile,
        // _engineFile, // Engine sound removed per user request
        _touchdownFile,
      ]);
      print('✅ Audio files pre-cached');

      _initialized = true;
      _audioAvailable = true;
      print('✅ SFX Service initialized successfully');
    } catch (e) {
      print('⚠️ Error initializing SFX Service: $e');
      print('   Stack trace: ${StackTrace.current}');
      // Keep fallback available even if initialization fails
      _audioAvailable = true;
      _initialized = true;
    }
  }

  /// Play crash sound effect
  Future<void> playCrash() async {
    if (!SettingsStore.enableSfx || !_audioAvailable) {
      print('🔇 Sound disabled or unavailable');
      return;
    }
    print('🎵 Playing crash sound...');
    try {
      await FlameAudio.play(_crashFile, volume: 0.7);
      print('✅ Crash sound played via FlameAudio');
    } catch (e) {
      print('❌ FlameAudio failed: $e');
      if (!kIsWeb) {
        try {
          await _fallbackPlayer.stop();
          await _fallbackPlayer.setVolume(1.0);
          await _fallbackPlayer.play(AssetSource('audio/' + _crashFile));
          print('✅ Crash sound played via fallback');
        } catch (e2) {
          print('⚠️ Fallback crash sound failed: $e2');
        }
      }
    }
  }

  /// Play engine/thruster sound effect
  Future<void> playEngine() async {
    if (!SettingsStore.enableSfx || !_audioAvailable) return;
    print('🚀 Playing engine sound...');
    try {
      await FlameAudio.play(_engineFile, volume: 0.4);
      print('✅ Engine sound played via FlameAudio');
    } catch (e) {
      print('❌ FlameAudio failed: $e');
      if (!kIsWeb) {
        try {
          await _fallbackPlayer.stop();
          await _fallbackPlayer.setVolume(1.0);
          await _fallbackPlayer.play(AssetSource('audio/' + _engineFile));
          print('✅ Engine sound played via fallback');
        } catch (e2) {
          print('⚠️ Fallback engine sound failed: $e2');
        }
      }
    }
  }

  /// Play touchdown/landing sound effect
  Future<void> playTouchdown() async {
    if (!SettingsStore.enableSfx || !_audioAvailable) {
      print('🔇 Touchdown sound disabled or unavailable');
      return;
    }
    print('🎵 Playing touchdown sound...');
    try {
      await FlameAudio.play(_touchdownFile, volume: 0.6);
      print('✅ Touchdown sound played via FlameAudio');
    } catch (e) {
      print('❌ FlameAudio failed: $e');
      if (!kIsWeb) {
        try {
          await _fallbackPlayer.stop();
          await _fallbackPlayer.setVolume(1.0);
          await _fallbackPlayer.play(AssetSource('audio/' + _touchdownFile));
          print('✅ Touchdown sound played via fallback');
        } catch (e2) {
          print('⚠️ Fallback touchdown sound failed: $e2');
        }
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

