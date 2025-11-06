/// Configuration for practice mode with adjustable parameters
class PracticeConfig {
  final double gravityMultiplier; // 0.5 to 2.0 (50% to 200%)
  final double windMultiplier; // -1.0 to 1.0 (reversed to doubled)
  final bool unlimitedFuel;
  final bool invincibilityMode;

  const PracticeConfig({
    this.gravityMultiplier = 1.0,
    this.windMultiplier = 1.0,
    this.unlimitedFuel = false,
    this.invincibilityMode = false,
  });

  /// Default practice mode (same as normal game)
  static const PracticeConfig standard = PracticeConfig();

  /// Easy mode for beginners
  static const PracticeConfig easy = PracticeConfig(
    gravityMultiplier: 0.7,
    windMultiplier: 0.5,
    unlimitedFuel: true,
    invincibilityMode: false,
  );

  /// Hard mode for experts
  static const PracticeConfig hard = PracticeConfig(
    gravityMultiplier: 1.5,
    windMultiplier: 1.5,
    unlimitedFuel: false,
    invincibilityMode: false,
  );

  /// Sandbox mode - experiment freely
  static const PracticeConfig sandbox = PracticeConfig(
    gravityMultiplier: 1.0,
    windMultiplier: 0.0,
    unlimitedFuel: true,
    invincibilityMode: true,
  );

  PracticeConfig copyWith({
    double? gravityMultiplier,
    double? windMultiplier,
    bool? unlimitedFuel,
    bool? invincibilityMode,
  }) {
    return PracticeConfig(
      gravityMultiplier: gravityMultiplier ?? this.gravityMultiplier,
      windMultiplier: windMultiplier ?? this.windMultiplier,
      unlimitedFuel: unlimitedFuel ?? this.unlimitedFuel,
      invincibilityMode: invincibilityMode ?? this.invincibilityMode,
    );
  }

  bool get isStandard =>
      gravityMultiplier == 1.0 &&
      windMultiplier == 1.0 &&
      !unlimitedFuel &&
      !invincibilityMode;
}
