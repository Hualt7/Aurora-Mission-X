import '../models/mission_config.dart';
import '../widgets/mission_background.dart';

final List<MissionConfig> missions = [
  // Stage 1: Basic Descent
  const MissionConfig(
    stage: 1,
    title: 'Basic Descent',
    objective: 'Use thrust to slow your fall. Touch down safely.',
    gravity: 200,
    startingFuel: 100,
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.deepSpace,
    maxLandingSpeed: 140.0,  // Same as safe landing speed
    maxTimeSeconds: 15.0,
  ),

  // Stage 2: Rotation Control
  const MissionConfig(
    stage: 2,
    title: 'Rotation Control',
    objective: 'Keep the lander upright while descending.',
    gravity: 200,
    startingFuel: 90,
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.deepSpace,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 15.0,
  ),

  // Stage 3: Low Fuel Survival
  const MissionConfig(
    stage: 3,
    title: 'Low Fuel Survival',
    objective: 'Land with limited fuel. Every drop counts.',
    gravity: 200,
    startingFuel: 35,
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.deepSpace,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 18.0,
  ),

  // Stage 4: Hazard Dodge
  const MissionConfig(
    stage: 4,
    title: 'Hazard Dodge',
    objective: 'Avoid rocks and debris while landing.',
    gravity: 200,
    startingFuel: 70,
    windX: 0,
    nightMode: false,
    hazardsEnabled: true,
    backgroundTheme: BackgroundTheme.asteroidField,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 18.0,
  ),

  // Stage 5: Wind Drift Compensation
  const MissionConfig(
    stage: 5,
    title: 'Wind Drift Compensation',
    objective: 'Fight side push to stay on target.',
    gravity: 200,
    startingFuel: 100,
    windX: 40,
    nightMode: false,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.deepSpace,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 18.0,
  ),

  // Stage 6: Night Landing
  const MissionConfig(
    stage: 6,
    title: 'Night Landing',
    objective: 'Land with limited visibility.',
    gravity: 200,
    startingFuel: 100,
    windX: 0,
    nightMode: true,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.moonbase,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 20.0,
  ),

  // Stage 7: Horizontal Transit
  const MissionConfig(
    stage: 7,
    title: 'Horizontal Transit',
    objective: 'Fly from the left pad to the right pad.',
    gravity: 200,
    startingFuel: 120,
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.spaceStation,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 25.0,
    startX: 0.2,  // Start on left side (20% from left)
    startY: 0.75, // Start lower (75% down from top)
    landingPadX: 0.8,  // Land on right side (80% from left)
    landingPadY: 0.75, // Same height
  ),

  // Stage 8: The Long Haul (UNLIMITED FUEL)
  const MissionConfig(
    stage: 8,
    title: 'The Long Haul',
    objective: 'Epic journey - fly from ground station to distant mountain peak.',
    gravity: 200,
    startingFuel: 500,  // Unlimited fuel
    windX: -20,  // Slight headwind
    nightMode: false,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.earth,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 45.0,
    startX: 0.1,   // Start far left, ground level
    startY: 0.85,  // Near bottom
    landingPadX: 0.9,   // Far right
    landingPadY: 0.15,  // High up (mountain peak)
  ),

  // Stage 9: Sky Fortress Descent (UNLIMITED FUEL)
  const MissionConfig(
    stage: 9,
    title: 'Sky Fortress Descent',
    objective: 'Launch from floating platform, descend through hazard field to ground base.',
    gravity: 200,
    startingFuel: 500,  // Unlimited fuel
    windX: 15,
    nightMode: false,
    hazardsEnabled: true,
    backgroundTheme: BackgroundTheme.spaceStation,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 40.0,
    startX: 0.5,   // Center
    startY: 0.1,   // Start very high (sky fortress)
    landingPadX: 0.7,   // Offset landing
    landingPadY: 0.9,   // Ground level
  ),

  // Stage 10: Valley Runner (UNLIMITED FUEL)
  const MissionConfig(
    stage: 10,
    title: 'Valley Runner',
    objective: 'Navigate the valley floor - launch low, fly across, land at opposite wall.',
    gravity: 200,
    startingFuel: 500,  // Unlimited fuel
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.marsColony,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 35.0,
    startX: 0.15,  // Left wall, low
    startY: 0.8,   // Near valley floor
    landingPadX: 0.85,  // Right wall, low
    landingPadY: 0.8,   // Same height
  ),

  // Stage 11: Tower Climb (UNLIMITED FUEL)
  const MissionConfig(
    stage: 11,
    title: 'Tower Climb',
    objective: 'Launch from ground pad, ascend vertically to reach the tower summit.',
    gravity: 200,
    startingFuel: 500,  // Unlimited fuel
    windX: -25,  // Wind makes vertical climb harder
    nightMode: false,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.spaceStation,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 35.0,
    startX: 0.5,   // Center bottom
    startY: 0.85,  // Ground level
    landingPadX: 0.5,   // Center top (directly above)
    landingPadY: 0.15,  // Tower summit
  ),

  // Stage 12: Crater Crossing (UNLIMITED FUEL)
  const MissionConfig(
    stage: 12,
    title: 'Crater Crossing',
    objective: 'Dive from crater rim, cross the deep basin, land on opposite edge.',
    gravity: 200,
    startingFuel: 500,  // Unlimited fuel
    windX: 40,  // Strong crosswind
    nightMode: false,
    hazardsEnabled: true,
    backgroundTheme: BackgroundTheme.moonbase,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 45.0,
    startX: 0.2,   // Left rim
    startY: 0.3,   // High (rim edge)
    landingPadX: 0.8,   // Right rim
    landingPadY: 0.3,   // Same height (opposite rim)
  ),

  // Stage 13: Midnight Express (UNLIMITED FUEL)
  const MissionConfig(
    stage: 13,
    title: 'Midnight Express',
    objective: 'Night flight across the entire map - trust your instruments!',
    gravity: 200,
    startingFuel: 500,  // Unlimited fuel
    windX: 0,
    nightMode: true,
    hazardsEnabled: false,
    backgroundTheme: BackgroundTheme.nebula,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 50.0,
    startX: 0.05,  // Extreme left
    startY: 0.5,   // Mid-height
    landingPadX: 0.95,  // Extreme right
    landingPadY: 0.5,   // Same height
  ),

  // Stage 14: Gauntlet Run (UNLIMITED FUEL)
  const MissionConfig(
    stage: 14,
    title: 'Gauntlet Run',
    objective: 'The ultimate test - diagonal ascent through storm and hazards to victory!',
    gravity: 200,
    startingFuel: 500,  // Unlimited fuel
    windX: 50,  // Fierce wind
    nightMode: false,
    hazardsEnabled: true,
    backgroundTheme: BackgroundTheme.asteroidField,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 60.0,
    startX: 0.1,   // Bottom left corner
    startY: 0.85,  // Near ground
    landingPadX: 0.9,   // Top right corner
    landingPadY: 0.1,   // Near ceiling
  ),
];

/// Get mission config for a specific stage
MissionConfig getMissionForStage(int stage) {
  if (stage < 1 || stage > missions.length) {
    return missions[0]; // Return first mission as fallback
  }
  return missions[stage - 1];
}
