import 'dart:math';
import 'package:flutter/material.dart';

/// System Failure Manager
/// Simulates realistic spacecraft system failures during missions
/// Including thruster malfunctions, sensor degradation, fuel leaks, etc.
class SystemFailureManager {
  SystemFailureManager._(); // Private constructor for singleton

  static final SystemFailureManager instance = SystemFailureManager._();

  final Random _random = Random();

  // Active failures
  final List<SystemFailure> _activeFailures = [];

  // Failure probability increases with mission difficulty
  double _failureProbability = 0.0;

  // Time since last failure check
  double _timeSinceLastCheck = 0.0;

  // Check interval (seconds)
  static const double _checkInterval = 5.0;

  /// Initialize failure manager for a mission
  void initializeForMission({
    required int stageNumber,
    required bool enableFailures,
  }) {
    _activeFailures.clear();
    _timeSinceLastCheck = 0.0;

    if (!enableFailures) {
      _failureProbability = 0.0;
      return;
    }

    // Failure probability increases with stage difficulty
    // Stage 1-3: 5% chance
    // Stage 4-7: 10% chance
    // Stage 8+: 15% chance
    if (stageNumber <= 3) {
      _failureProbability = 0.05;
    } else if (stageNumber <= 7) {
      _failureProbability = 0.10;
    } else {
      _failureProbability = 0.15;
    }
  }

  /// Update failure system (call each frame)
  void update(double dt) {
    _timeSinceLastCheck += dt;

    // Update existing failures
    for (final failure in List.from(_activeFailures)) {
      failure.timeRemaining -= dt;

      // Remove expired failures
      if (failure.timeRemaining <= 0) {
        _activeFailures.remove(failure);
        print('✅ System restored: ${failure.type.name}');
      }
    }

    // Check for new failures periodically
    if (_timeSinceLastCheck >= _checkInterval) {
      _timeSinceLastCheck = 0.0;
      _checkForNewFailure();
    }
  }

  /// Check if a new failure should occur
  void _checkForNewFailure() {
    // Don't add too many failures at once (max 2 concurrent)
    if (_activeFailures.length >= 2) return;

    // Random chance of failure
    if (_random.nextDouble() < _failureProbability) {
      _triggerRandomFailure();
    }
  }

  /// Trigger a random system failure
  void _triggerRandomFailure() {
    final failureTypes = SystemFailureType.values;
    final type = failureTypes[_random.nextInt(failureTypes.length)];

    // Don't trigger same failure twice
    if (_activeFailures.any((f) => f.type == type)) {
      return;
    }

    final failure = _createFailure(type);
    _activeFailures.add(failure);

    print('⚠️ SYSTEM FAILURE: ${failure.type.name} - ${failure.description}');
  }

  /// Create a failure of specific type
  SystemFailure _createFailure(SystemFailureType type) {
    switch (type) {
      case SystemFailureType.thrusterMalfunction:
        return SystemFailure(
          type: type,
          severity: _randomSeverity(),
          duration: 10.0 + _random.nextDouble() * 10.0, // 10-20 seconds
          description:
              'Thruster system malfunction detected. Reduced thrust efficiency.',
          effect: 'Thrust reduced to ${(50 + _random.nextInt(40))}%',
        );

      case SystemFailureType.sensorDegradation:
        return SystemFailure(
          type: type,
          severity: _randomSeverity(),
          duration: 8.0 + _random.nextDouble() * 7.0, // 8-15 seconds
          description:
              'Sensor array experiencing interference. Reading accuracy compromised.',
          effect: 'Altitude/velocity readings ±${5 + _random.nextInt(15)}% error',
        );

      case SystemFailureType.fuelLeak:
        return SystemFailure(
          type: type,
          severity: FailureSeverity.critical,
          duration: 15.0 + _random.nextDouble() * 15.0, // 15-30 seconds
          description: 'Fuel containment breach detected. Fuel depleting rapidly.',
          effect: 'Losing ${(0.5 + _random.nextDouble() * 1.5).toStringAsFixed(1)}% fuel per second',
        );

      case SystemFailureType.rotationStuck:
        return SystemFailure(
          type: type,
          severity: _randomSeverity(),
          duration: 6.0 + _random.nextDouble() * 6.0, // 6-12 seconds
          description:
              'Rotation control system jammed. Manual override required.',
          effect: 'Rotation input reduced or unresponsive',
        );

      case SystemFailureType.communicationLoss:
        return SystemFailure(
          type: type,
          severity: FailureSeverity.moderate,
          duration: 12.0 + _random.nextDouble() * 8.0, // 12-20 seconds
          description:
              'Communication with Mission Control lost. Operating independently.',
          effect: 'No AI assistance or telemetry upload',
        );

      case SystemFailureType.powerFluctuation:
        return SystemFailure(
          type: type,
          severity: _randomSeverity(),
          duration: 5.0 + _random.nextDouble() * 5.0, // 5-10 seconds
          description:
              'Power system fluctuations detected. HUD may flicker.',
          effect: 'Intermittent display glitches',
        );
    }
  }

  FailureSeverity _randomSeverity() {
    final roll = _random.nextDouble();
    if (roll < 0.5) return FailureSeverity.minor;
    if (roll < 0.85) return FailureSeverity.moderate;
    return FailureSeverity.critical;
  }

  /// Get all active failures
  List<SystemFailure> get activeFailures => List.unmodifiable(_activeFailures);

  /// Check if a specific failure type is active
  bool hasFailure(SystemFailureType type) {
    return _activeFailures.any((f) => f.type == type);
  }

  /// Get failure of specific type (if active)
  SystemFailure? getFailure(SystemFailureType type) {
    try {
      return _activeFailures.firstWhere((f) => f.type == type);
    } catch (_) {
      return null;
    }
  }

  /// Apply thruster malfunction effect to thrust value
  double applyThrusterMalfunction(double normalThrust) {
    final failure = getFailure(SystemFailureType.thrusterMalfunction);
    if (failure == null) return normalThrust;

    // Reduce thrust based on severity
    double reduction;
    switch (failure.severity) {
      case FailureSeverity.minor:
        reduction = 0.25; // 25% reduction
        break;
      case FailureSeverity.moderate:
        reduction = 0.40; // 40% reduction
        break;
      case FailureSeverity.critical:
        reduction = 0.60; // 60% reduction
        break;
    }

    return normalThrust * (1.0 - reduction);
  }

  /// Apply sensor degradation to readings
  double applySensorDegradation(double trueValue) {
    final failure = getFailure(SystemFailureType.sensorDegradation);
    if (failure == null) return trueValue;

    // Add random error based on severity
    double errorPercent;
    switch (failure.severity) {
      case FailureSeverity.minor:
        errorPercent = 0.05; // ±5%
        break;
      case FailureSeverity.moderate:
        errorPercent = 0.12; // ±12%
        break;
      case FailureSeverity.critical:
        errorPercent = 0.20; // ±20%
        break;
    }

    final error = (Random().nextDouble() * 2 - 1) * errorPercent;
    return trueValue * (1.0 + error);
  }

  /// Calculate fuel leak rate per second
  double getFuelLeakRate() {
    final failure = getFailure(SystemFailureType.fuelLeak);
    if (failure == null) return 0.0;

    // Fuel loss percentage per second
    switch (failure.severity) {
      case FailureSeverity.minor:
        return 0.5; // 0.5% per second
      case FailureSeverity.moderate:
        return 1.0; // 1.0% per second
      case FailureSeverity.critical:
        return 2.0; // 2.0% per second
    }
  }

  /// Apply rotation control degradation
  double applyRotationDegradation(double normalRotation) {
    final failure = getFailure(SystemFailureType.rotationStuck);
    if (failure == null) return normalRotation;

    // Reduce rotation responsiveness
    double reduction;
    switch (failure.severity) {
      case FailureSeverity.minor:
        reduction = 0.30; // 30% reduction
        break;
      case FailureSeverity.moderate:
        reduction = 0.50; // 50% reduction
        break;
      case FailureSeverity.critical:
        reduction = 0.75; // 75% reduction (nearly stuck)
        break;
    }

    return normalRotation * (1.0 - reduction);
  }

  /// Check if HUD should flicker
  bool shouldFlickerHUD() {
    if (!hasFailure(SystemFailureType.powerFluctuation)) return false;

    // Flicker randomly (30% chance each check)
    return _random.nextDouble() < 0.3;
  }

  /// Clear all failures (for testing or mission reset)
  void clearAllFailures() {
    _activeFailures.clear();
  }

  /// Manually trigger a specific failure (for testing/training)
  void triggerFailure(SystemFailureType type) {
    if (_activeFailures.any((f) => f.type == type)) {
      return; // Already active
    }

    final failure = _createFailure(type);
    _activeFailures.add(failure);
    print('🧪 MANUAL FAILURE TRIGGERED: ${failure.type.name}');
  }
}

/// Types of system failures
enum SystemFailureType {
  thrusterMalfunction,
  sensorDegradation,
  fuelLeak,
  rotationStuck,
  communicationLoss,
  powerFluctuation,
}

/// Severity levels for failures
enum FailureSeverity {
  minor,
  moderate,
  critical,
}

/// Represents an active system failure
class SystemFailure {
  final SystemFailureType type;
  final FailureSeverity severity;
  final String description;
  final String effect;
  double timeRemaining; // Duration in seconds

  SystemFailure({
    required this.type,
    required this.severity,
    required double duration,
    required this.description,
    required this.effect,
  }) : timeRemaining = duration;

  Color get severityColor {
    switch (severity) {
      case FailureSeverity.minor:
        return const Color(0xFFFFD700); // Yellow
      case FailureSeverity.moderate:
        return const Color(0xFFFF8800); // Orange
      case FailureSeverity.critical:
        return const Color(0xFFFF0000); // Red
    }
  }

  IconData get icon {
    switch (type) {
      case SystemFailureType.thrusterMalfunction:
        return Icons.rocket_launch_outlined;
      case SystemFailureType.sensorDegradation:
        return Icons.sensors_off;
      case SystemFailureType.fuelLeak:
        return Icons.local_gas_station_outlined;
      case SystemFailureType.rotationStuck:
        return Icons.screen_rotation_outlined;
      case SystemFailureType.communicationLoss:
        return Icons.signal_wifi_off;
      case SystemFailureType.powerFluctuation:
        return Icons.power_off;
    }
  }
}
