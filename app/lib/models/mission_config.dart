class MissionConfig {
  final int stage;
  final String title;
  final String objective;
  final double gravity;
  final double startingFuel;
  final double windX;
  final bool nightMode;
  final bool hazardsEnabled;
  
  // Medal scoring thresholds
  final double maxLandingSpeed;  // Maximum safe landing speed (m/s) for scoring
  final double maxTimeSeconds;   // Expected maximum time (seconds) for scoring

  const MissionConfig({
    required this.stage,
    required this.title,
    required this.objective,
    required this.gravity,
    required this.startingFuel,
    required this.windX,
    required this.nightMode,
    required this.hazardsEnabled,
    this.maxLandingSpeed = 50.0,  // Default max speed
    this.maxTimeSeconds = 15.0,   // Default max time
  });
}
