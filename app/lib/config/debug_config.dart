import 'package:flutter/foundation.dart';

/// Debug Configuration
/// Controls debug-only features that should be hidden in production builds
class DebugConfig {
  /// Enable debug mode features
  ///
  /// AUTOMATIC MODE (recommended):
  /// Uses Flutter's built-in kDebugMode - automatically TRUE in debug builds, FALSE in release
  static const bool _useFlutterDebugMode = true;

  /// MANUAL OVERRIDE MODE:
  /// Set _useFlutterDebugMode to false and uncomment one of these:
  // static const bool _manualDebugMode = true;  // Force enable for development
  // static const bool _manualDebugMode = false; // Force disable for production

  /// Internal debug mode value
  static bool get _debugEnabled {
    if (_useFlutterDebugMode) {
      return kDebugMode; // Flutter's built-in constant
    }
    // return _manualDebugMode; // Uncomment for manual control
    return false;
  }

  /// Show "UNLOCK ALL STAGES" button in training select
  static bool get showUnlockAllButton => _debugEnabled;

  /// Show debug overlays and performance monitors
  static bool get showDebugOverlays => _debugEnabled;

  /// Enable developer console logging
  static bool get enableVerboseLogging => _debugEnabled;

  /// Skip tutorial for faster testing
  static bool get skipTutorialInDebug => false; // Set true if you want to skip tutorial during dev
}
