// lib/models/medal.dart

/// Medal tiers for mission completion
enum Medal {
  none,     // Failed or not attempted
  bronze,   // Basic completion
  silver,   // Good performance
  gold,     // Excellent performance
  platinum; // Perfect/near-perfect run

  /// Display name for UI
  String get displayName {
    switch (this) {
      case Medal.none:
        return 'None';
      case Medal.bronze:
        return 'Bronze';
      case Medal.silver:
        return 'Silver';
      case Medal.gold:
        return 'Gold';
      case Medal.platinum:
        return 'Platinum';
    }
  }

  /// Emoji representation (for future UI)
  String get emoji {
    switch (this) {
      case Medal.none:
        return '—';
      case Medal.bronze:
        return '🥉';
      case Medal.silver:
        return '🥈';
      case Medal.gold:
        return '🥇';
      case Medal.platinum:
        return '💎';
    }
  }

  /// Convert from stored int value
  static Medal fromInt(int value) {
    if (value < 0 || value >= Medal.values.length) {
      return Medal.none;
    }
    return Medal.values[value];
  }

  /// Convert to int for storage
  int toInt() => index;
}

