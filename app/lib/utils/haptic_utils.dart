import 'package:flutter/services.dart';

/// Utility class for consistent haptic feedback across the app
class HapticUtils {
  /// Light impact - for button taps, toggles
  static void light() {
    HapticFeedback.lightImpact();
  }
  
  /// Medium impact - for confirmations, selections
  static void medium() {
    HapticFeedback.mediumImpact();
  }
  
  /// Heavy impact - for errors, crashes
  static void heavy() {
    HapticFeedback.heavyImpact();
  }
  
  /// Selection feedback - for list items, cards
  static void selection() {
    HapticFeedback.selectionClick();
  }
  
  /// Success feedback - for achievements, wins
  static void success() {
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.lightImpact();
    });
  }
  
  /// Error feedback - for failures, crashes
  static void error() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 80), () {
      HapticFeedback.mediumImpact();
    });
  }
  
  /// Landing feedback - for touchdown
  static void landing(bool safe) {
    if (safe) {
      success();
    } else {
      error();
    }
  }
}

