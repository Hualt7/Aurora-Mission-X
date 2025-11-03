import 'package:flame/components.dart';

/// Represents a snapshot of the AI training at a specific episode
class TrainingSnapshot {
  final int episode;
  final double successRate;
  final double avgReward;
  final double avgLandingSpeed;
  final double avgFuelRemaining;
  final int totalCrashes;
  final int totalSafeLandings;
  final LandingTrajectory? sampleTrajectory;
  
  const TrainingSnapshot({
    required this.episode,
    required this.successRate,
    required this.avgReward,
    required this.avgLandingSpeed,
    required this.avgFuelRemaining,
    required this.totalCrashes,
    required this.totalSafeLandings,
    this.sampleTrajectory,
  });
  
  factory TrainingSnapshot.fromJson(Map<String, dynamic> json) {
    return TrainingSnapshot(
      episode: json['episode'] as int,
      successRate: (json['successRate'] as num).toDouble(),
      avgReward: (json['avgReward'] as num).toDouble(),
      avgLandingSpeed: (json['avgLandingSpeed'] as num? ?? 0).toDouble(),
      avgFuelRemaining: (json['avgFuelRemaining'] as num? ?? 0).toDouble(),
      totalCrashes: json['totalCrashes'] as int? ?? 0,
      totalSafeLandings: json['totalSafeLandings'] as int? ?? 0,
      sampleTrajectory: json['sampleTrajectory'] != null 
          ? LandingTrajectory.fromJson(json['sampleTrajectory'])
          : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'episode': episode,
      'successRate': successRate,
      'avgReward': avgReward,
      'avgLandingSpeed': avgLandingSpeed,
      'avgFuelRemaining': avgFuelRemaining,
      'totalCrashes': totalCrashes,
      'totalSafeLandings': totalSafeLandings,
      'sampleTrajectory': sampleTrajectory?.toJson(),
    };
  }
}

/// Stores a recorded landing trajectory for playback
class LandingTrajectory {
  final List<Vector2> positions;
  final List<double> angles;
  final List<bool> thrustStates;
  final double finalSpeed;
  final bool crashed;
  final String outcome; // "SAFE", "CRASHED", "OFF_PAD"
  
  const LandingTrajectory({
    required this.positions,
    required this.angles,
    required this.thrustStates,
    required this.finalSpeed,
    required this.crashed,
    required this.outcome,
  });
  
  factory LandingTrajectory.fromJson(Map<String, dynamic> json) {
    return LandingTrajectory(
      positions: (json['positions'] as List)
          .map((p) => Vector2((p['x'] as num).toDouble(), (p['y'] as num).toDouble()))
          .toList(),
      angles: (json['angles'] as List).map((a) => (a as num).toDouble()).toList(),
      thrustStates: (json['thrustStates'] as List).map((t) => t as bool).toList(),
      finalSpeed: (json['finalSpeed'] as num).toDouble(),
      crashed: json['crashed'] as bool,
      outcome: json['outcome'] as String? ?? 'CRASHED',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'positions': positions.map((p) => {'x': p.x, 'y': p.y}).toList(),
      'angles': angles,
      'thrustStates': thrustStates,
      'finalSpeed': finalSpeed,
      'crashed': crashed,
      'outcome': outcome,
    };
  }
}

