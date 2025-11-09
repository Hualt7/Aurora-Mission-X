import 'dart:io';
import 'package:flutter/foundation.dart';

/// AR Availability Checker
/// Determines if AR is available on the current device
class ArAvailability {
  /// Check if AR is available on this device
  /// - iOS: Always returns true (ARKit is built-in on iPhone 6S+)
  /// - Android: Returns true (assumes ARCore might be available)
  /// - Web/Desktop: Returns false
  static bool isSupported() {
    if (kIsWeb) {
      return false; // Web doesn't support native AR
    }

    if (Platform.isIOS) {
      return true; // ARKit is available on all iOS devices we support
    }

    if (Platform.isAndroid) {
      // We can't reliably check ARCore availability without native code
      // So we return true and handle errors gracefully in the AR screen
      return true;
    }

    return false; // Desktop platforms
  }

  /// Get AR platform name
  static String getPlatformName() {
    if (Platform.isIOS) {
      return 'ARKit';
    } else if (Platform.isAndroid) {
      return 'ARCore';
    }
    return 'Unknown';
  }

  /// Get AR requirements message for Android
  static String getAndroidRequirements() {
    return 'AR mode requires Google Play Services for AR (ARCore).\n\n'
        'To use AR features:\n'
        '1. Open Google Play Store\n'
        '2. Search for "Google Play Services for AR"\n'
        '3. Install or update the app\n'
        '4. Restart AURORA Mission X\n\n'
        'Note: ARCore is only available on supported devices.';
  }
}
