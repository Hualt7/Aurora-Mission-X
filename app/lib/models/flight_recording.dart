import 'dart:convert';
import 'package:flame/components.dart';

/// Represents a single frame in a flight recording
class FlightFrame {
  final double timestamp; // seconds since start
  final Vector2 position;
  final Vector2 velocity;
  final double angle;
  final double fuel;
  final bool thrustPressed;
  final bool leftPressed;
  final bool rightPressed;

  const FlightFrame({
    required this.timestamp,
    required this.position,
    required this.velocity,
    required this.angle,
    required this.fuel,
    required this.thrustPressed,
    required this.leftPressed,
    required this.rightPressed,
  });

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp,
        'posX': position.x,
        'posY': position.y,
        'velX': velocity.x,
        'velY': velocity.y,
        'angle': angle,
        'fuel': fuel,
        'thrust': thrustPressed,
        'left': leftPressed,
        'right': rightPressed,
      };

  factory FlightFrame.fromJson(Map<String, dynamic> json) => FlightFrame(
        timestamp: json['timestamp'] as double,
        position: Vector2(json['posX'] as double, json['posY'] as double),
        velocity: Vector2(json['velX'] as double, json['velY'] as double),
        angle: json['angle'] as double,
        fuel: json['fuel'] as double,
        thrustPressed: json['thrust'] as bool,
        leftPressed: json['left'] as bool,
        rightPressed: json['right'] as bool,
      );
}

/// Complete flight recording including metadata
class FlightRecording {
  final int stage;
  final DateTime recordedAt;
  final double duration; // seconds
  final List<FlightFrame> frames;
  final bool successful; // landed safe or not
  final double finalScore;
  final String playerName;

  const FlightRecording({
    required this.stage,
    required this.recordedAt,
    required this.duration,
    required this.frames,
    required this.successful,
    required this.finalScore,
    required this.playerName,
  });

  Map<String, dynamic> toJson() => {
        'stage': stage,
        'recordedAt': recordedAt.toIso8601String(),
        'duration': duration,
        'frames': frames.map((f) => f.toJson()).toList(),
        'successful': successful,
        'finalScore': finalScore,
        'playerName': playerName,
      };

  factory FlightRecording.fromJson(Map<String, dynamic> json) => FlightRecording(
        stage: json['stage'] as int,
        recordedAt: DateTime.parse(json['recordedAt'] as String),
        duration: json['duration'] as double,
        frames: (json['frames'] as List)
            .map((f) => FlightFrame.fromJson(f as Map<String, dynamic>))
            .toList(),
        successful: json['successful'] as bool,
        finalScore: json['finalScore'] as double,
        playerName: json['playerName'] as String,
      );

  String toJsonString() => jsonEncode(toJson());
  factory FlightRecording.fromJsonString(String jsonString) =>
      FlightRecording.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);

  /// Get flight path as list of positions for visualization
  List<Vector2> get flightPath => frames.map((f) => f.position).toList();

  /// Get input timeline for analysis
  Map<double, Set<String>> get inputTimeline {
    final timeline = <double, Set<String>>{};
    for (final frame in frames) {
      final inputs = <String>{};
      if (frame.thrustPressed) inputs.add('thrust');
      if (frame.leftPressed) inputs.add('left');
      if (frame.rightPressed) inputs.add('right');
      if (inputs.isNotEmpty) {
        timeline[frame.timestamp] = inputs;
      }
    }
    return timeline;
  }
}
