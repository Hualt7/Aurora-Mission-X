class MissionConfig {
  final int stage;
  final String title;
  final String objective;
  final double gravity;
  final double startingFuel;
  final double windX;
  final bool nightMode;
  final bool hazardsEnabled;

  const MissionConfig({
    required this.stage,
    required this.title,
    required this.objective,
    required this.gravity,
    required this.startingFuel,
    required this.windX,
    required this.nightMode,
    required this.hazardsEnabled,
  });
}

