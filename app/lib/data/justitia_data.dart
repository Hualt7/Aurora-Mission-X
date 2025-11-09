/// Real astronomical data for asteroid 269 Justitia
/// Source: IAU Minor Planet Center, JAXA research (2021-2024)
///
/// 269 Justitia is a main-belt asteroid discovered in 1887.
/// It is notable for being one of the reddest objects in the asteroid belt,
/// with a surface composition resembling trans-Neptunian objects.
///
/// The United Arab Emirates' MBR Explorer mission will visit Justitia
/// in 2034 and deploy a lander to its surface in 2035.

class JustitiaData {
  JustitiaData._(); // Private constructor - this is a static class

  // === PHYSICAL CHARACTERISTICS ===

  /// Diameter of 269 Justitia in kilometers
  /// Source: Stellar occultation observations (2023)
  static const double diameterKm = 57.0;

  /// Rotation period in hours
  /// Source: Photometric observations
  static const double rotationPeriodHours = 33.1;

  /// Geometric albedo (reflectivity)
  /// Justitia has a very dark surface
  static const double albedo = 0.065;

  /// Estimated mass in kilograms
  /// Calculated from diameter assuming C-type asteroid density (2.5 g/cm³)
  static const double massKg = 2.4e17; // 240 quadrillion kg

  /// Surface gravity in m/s²
  /// Calculated: g = GM/r² where r = 28.5 km
  /// This is approximately 0.00002 times Earth's gravity!
  static const double surfaceGravityMps2 = 0.00020;

  /// Escape velocity in m/s
  /// Calculated: v = sqrt(2GM/r)
  static const double escapeVelocityMps = 15.2;

  // === ORBITAL CHARACTERISTICS ===

  /// Semi-major axis in AU (Astronomical Units)
  static const double semiMajorAxisAU = 2.68;

  /// Orbital period in Earth years
  static const double orbitalPeriodYears = 4.38;

  /// Orbital eccentricity
  static const double eccentricity = 0.042;

  // === COMPOSITION & SURFACE ===

  /// Surface composition description
  static const String composition =
      'Unusually red surface resembling trans-Neptunian objects. '
      'Likely contains water ice, complex organic compounds, and carbon-rich materials. '
      'May have migrated from the outer Solar System.';

  /// Surface color (spectral slope)
  static const String surfaceColor = 'Very red (similar to Pluto/Charon)';

  /// Surface temperature estimate in Kelvin
  /// At 2.68 AU from the Sun
  static const double surfaceTemperatureK = 170.0; // ~-103°C

  // === MISSION PARAMETERS ===

  /// UAE MBR Explorer mission arrival date
  static const String mbrExplorerArrival = '2034';

  /// Landing mission date
  static const String landingMissionDate = '2035';

  // === GAME PHYSICS PARAMETERS ===

  /// Gravity multiplier relative to game's base gravity
  /// Base game gravity is designed for lunar-like conditions (~1.6 m/s²)
  /// Justitia gravity is 0.0002 m/s², so multiplier = 0.0002/1.6 = 0.000125
  /// For gameplay purposes, we'll use a slightly higher value to keep it playable
  static const double gameGravityMultiplier = 0.05; // 5% of base gravity for ultra-low-g training

  /// Safe landing velocity in m/s
  /// On such low gravity, even very slow impacts are safe
  static const double safeLandingVelocityMps = 5.0;

  /// Terrain characteristics for game generation
  static const String terrainType = 'rocky_dark_red';
  static const double craterDensity = 0.3; // Moderate cratering
  static const double boulderDensity = 0.4; // Significant boulder coverage

  // === ATMOSPHERIC CONDITIONS ===

  /// Atmospheric pressure (effectively vacuum)
  static const double atmosphericPressurePa = 0.0;

  /// Wind effects (none - no atmosphere)
  static const double windSpeedMps = 0.0;

  // === MISSION CONTEXT ===

  /// Mission briefing text
  static const String missionBriefing = '''
CLASSIFIED: UAE MBR EXPLORER - JUSTITIA LANDING SIMULATION

Target: 269 Justitia
Asteroid Belt Object - Main Belt
Diameter: 57 km | Gravity: 0.0002 m/s² (Near-Microgravity)

MISSION CONTEXT:
You are training for the UAE's MBR Explorer mission to land on asteroid 269 Justitia in 2035. This unusual asteroid has a composition resembling objects from the outer Solar System - a dark, red surface rich in organic compounds and water ice.

CHALLENGE:
Justitia's gravity is approximately 1/50,000th of Earth's. Traditional landing techniques don't apply. A slight thruster burst could send you into escape velocity (15 m/s). This is precision engineering at its finest.

Your training will prepare you for the real mission where humanity will touch down on one of the most mysterious asteroids in our Solar System.

AURORA AI will guide you through progressive scenarios designed to master ultra-low-gravity landing procedures.

Good luck, Cadet. The future of asteroid exploration depends on your training.
''';

  /// Training objectives
  static const List<String> trainingObjectives = [
    'Master ultra-low-gravity thrust control',
    'Navigate near-microgravity environment without escape',
    'Execute precision landing with minimal velocity',
    'Manage fuel in extended flight time scenarios',
    'Compensate for rotation-induced drift (33-hour rotation)',
    'Identify safe landing zones on dark, cratered terrain',
    'Practice emergency system failure recovery',
  ];
}
