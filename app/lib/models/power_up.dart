/// Enum for different power-up types
enum PowerUpType {
  fuelCanister,
  shield,
  scoreMultiplier,
  slowMotion,
}

/// Model for power-up configuration
class PowerUpConfig {
  final PowerUpType type;
  final String displayName;
  final String emoji;
  final double effectValue;
  final double effectDuration; // seconds (0 = instant effect)
  final int scoreBonus;

  const PowerUpConfig({
    required this.type,
    required this.displayName,
    required this.emoji,
    required this.effectValue,
    required this.effectDuration,
    required this.scoreBonus,
  });

  static const fuelCanister = PowerUpConfig(
    type: PowerUpType.fuelCanister,
    displayName: 'Fuel Canister',
    emoji: '⛽',
    effectValue: 20.0, // 20% fuel restore
    effectDuration: 0, // Instant
    scoreBonus: 50,
  );

  static const shield = PowerUpConfig(
    type: PowerUpType.shield,
    displayName: 'Shield',
    emoji: '🛡️',
    effectValue: 1.0, // Flag value
    effectDuration: 5.0, // 5 seconds
    scoreBonus: 100,
  );

  static const scoreMultiplier = PowerUpConfig(
    type: PowerUpType.scoreMultiplier,
    displayName: 'Score Multiplier',
    emoji: '✨',
    effectValue: 2.0, // 2x multiplier
    effectDuration: 10.0, // 10 seconds
    scoreBonus: 75,
  );

  static const slowMotion = PowerUpConfig(
    type: PowerUpType.slowMotion,
    displayName: 'Slow Motion',
    emoji: '⏱️',
    effectValue: 0.5, // 0.5x game speed
    effectDuration: 5.0, // 5 seconds
    scoreBonus: 150,
  );

  /// Get config for a specific type
  static PowerUpConfig getConfig(PowerUpType type) {
    switch (type) {
      case PowerUpType.fuelCanister:
        return fuelCanister;
      case PowerUpType.shield:
        return shield;
      case PowerUpType.scoreMultiplier:
        return scoreMultiplier;
      case PowerUpType.slowMotion:
        return slowMotion;
    }
  }
}

/// Active power-up effect tracker
class ActivePowerUp {
  final PowerUpType type;
  final double timeRemaining;
  final PowerUpConfig config;

  ActivePowerUp({
    required this.type,
    required this.timeRemaining,
  }) : config = PowerUpConfig.getConfig(type);

  ActivePowerUp copyWith({double? timeRemaining}) {
    return ActivePowerUp(
      type: type,
      timeRemaining: timeRemaining ?? this.timeRemaining,
    );
  }

  bool get isExpired => timeRemaining <= 0;
}
