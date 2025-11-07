import 'package:flame/components.dart';
import '../models/flight_recording.dart';
import '../widgets/mission_background.dart';

class MissionConfig {
  final int stage;
  final String title;
  final String objective;
  final double gravity;
  final double startingFuel;
  final double windX;
  final bool nightMode;
  final bool hazardsEnabled;
  final BackgroundTheme backgroundTheme;
  
  // Medal scoring thresholds
  final double maxLandingSpeed;  // Maximum safe landing speed (m/s) for scoring
  final double maxTimeSeconds;   // Expected maximum time (seconds) for scoring

  // Starting position (null = default top center)
  final double? startX;  // X position (0.0 to 1.0, percentage of screen width)
  final double? startY;  // Y position (0.0 to 1.0, percentage of screen height)
  
  // Landing pad position (null = default bottom center)
  final double? landingPadX;  // X position (0.0 to 1.0, percentage of screen width)
  final double? landingPadY;  // Y position (0.0 to 1.0, percentage of screen height)

  // Moving landing pad
  final bool movingPad;            // Whether landing pad moves
  final double movingPadSpeed;     // Speed of pad movement (pixels/second)
  final double movingPadRange;     // Range of movement (pixels)

  // Multi-checkpoint mission
  final List<Vector2>? checkpoints;  // List of checkpoint positions (null = no checkpoints)
  final bool requireSequential;      // Whether checkpoints must be touched in order

  // Rescue mission
  final List<Vector2>? astronautPositions; // Positions of astronauts to rescue (null = no rescue)

  // Time trial mode
  final bool timeTrialMode;          // Whether this is a time trial
  final FlightRecording? ghostRecording; // Ghost recording to race against

  // Fuel efficiency challenge
  final bool fuelEfficiencyBonus;    // Award bonus for remaining fuel

  const MissionConfig({
    required this.stage,
    required this.title,
    required this.objective,
    required this.gravity,
    required this.startingFuel,
    required this.windX,
    required this.nightMode,
    required this.hazardsEnabled,
    this.backgroundTheme = BackgroundTheme.deepSpace,
    this.maxLandingSpeed = 50.0,  // Default max speed
    this.maxTimeSeconds = 15.0,   // Default max time
    this.startX,
    this.startY,
    this.landingPadX,
    this.landingPadY,
    this.movingPad = false,
    this.movingPadSpeed = 30.0,
    this.movingPadRange = 100.0,
    this.checkpoints,
    this.requireSequential = true,
    this.astronautPositions,
    this.timeTrialMode = false,
    this.ghostRecording,
    this.fuelEfficiencyBonus = false,
  });
}
