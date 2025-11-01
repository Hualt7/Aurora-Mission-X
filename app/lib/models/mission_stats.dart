// lib/models/mission_stats.dart
import 'medal.dart';

/// Statistics and performance data for a mission stage
class MissionStats {
  final int stage;
  final Medal bestMedal;
  final int attempts;
  
  // Best performance metrics
  final double? bestLandingSpeed;  // Lower is better (m/s)
  final double? bestFuelRemaining; // Higher is better (0-100)
  final double? bestTimeSeconds;   // Lower is better
  
  const MissionStats({
    required this.stage,
    this.bestMedal = Medal.none,
    this.attempts = 0,
    this.bestLandingSpeed,
    this.bestFuelRemaining,
    this.bestTimeSeconds,
  });

  /// Create from JSON map (for SharedPreferences)
  factory MissionStats.fromJson(Map<String, dynamic> json) {
    return MissionStats(
      stage: json['stage'] as int,
      bestMedal: Medal.fromInt(json['bestMedal'] as int? ?? 0),
      attempts: json['attempts'] as int? ?? 0,
      bestLandingSpeed: json['bestLandingSpeed'] as double?,
      bestFuelRemaining: json['bestFuelRemaining'] as double?,
      bestTimeSeconds: json['bestTimeSeconds'] as double?,
    );
  }

  /// Convert to JSON map (for SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'stage': stage,
      'bestMedal': bestMedal.toInt(),
      'attempts': attempts,
      'bestLandingSpeed': bestLandingSpeed,
      'bestFuelRemaining': bestFuelRemaining,
      'bestTimeSeconds': bestTimeSeconds,
    };
  }

  /// Create a copy with updated values
  MissionStats copyWith({
    Medal? bestMedal,
    int? attempts,
    double? bestLandingSpeed,
    double? bestFuelRemaining,
    double? bestTimeSeconds,
  }) {
    return MissionStats(
      stage: stage,
      bestMedal: bestMedal ?? this.bestMedal,
      attempts: attempts ?? this.attempts,
      bestLandingSpeed: bestLandingSpeed ?? this.bestLandingSpeed,
      bestFuelRemaining: bestFuelRemaining ?? this.bestFuelRemaining,
      bestTimeSeconds: bestTimeSeconds ?? this.bestTimeSeconds,
    );
  }

  /// Check if this stage is completed (has at least Bronze)
  bool get isCompleted => bestMedal.index >= Medal.bronze.index;

  /// Check if this stage is unlocked based on previous stage
  bool isUnlocked(MissionStats? previousStage) {
    // Stage 1 is always unlocked
    if (stage == 1) return true;
    
    // Other stages require previous stage to be completed
    return previousStage?.isCompleted ?? false;
  }
}

/// Performance data from a single mission attempt
class MissionPerformance {
  final double landingSpeed;   // m/s (lower is better)
  final double fuelRemaining;  // 0-100 (higher is better)
  final double timeSeconds;    // seconds (lower is better)
  final bool crashed;          // Did the mission fail?

  const MissionPerformance({
    required this.landingSpeed,
    required this.fuelRemaining,
    required this.timeSeconds,
    this.crashed = false,
  });

  /// Calculate score (0-100, higher is better)
  /// Uses weighted combination of metrics
  double calculateScore({
    required double maxSpeed,
    required double maxTime,
  }) {
    if (crashed) return 0.0;

    // Normalize each metric to 0-100 scale
    final speedScore = ((maxSpeed - landingSpeed) / maxSpeed * 100).clamp(0, 100);
    final fuelScore = fuelRemaining; // Already 0-100
    final timeScore = ((maxTime - timeSeconds) / maxTime * 100).clamp(0, 100);

    // Weighted average: speed (40%), fuel (35%), time (25%)
    final totalScore = (speedScore * 0.40) + (fuelScore * 0.35) + (timeScore * 0.25);
    
    return totalScore.clamp(0, 100);
  }

  /// Determine medal based on score
  Medal getMedal({
    required double maxSpeed,
    required double maxTime,
  }) {
    final score = calculateScore(maxSpeed: maxSpeed, maxTime: maxTime);
    
    // Any successful landing (not crashed) gets at least Bronze
    if (crashed) return Medal.none;
    
    if (score >= 90) return Medal.platinum;
    if (score >= 70) return Medal.gold;
    if (score >= 50) return Medal.silver;
    // Bronze for any successful landing
    return Medal.bronze;
  }
}

