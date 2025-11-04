import '../models/mission_config.dart';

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
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 15.0,
  ),

  // Stage 3: Precision Pad Landing
  const MissionConfig(
    stage: 3,
    title: 'Precision Pad Landing',
    objective: 'Touch down on the target zone.',
    gravity: 200,
    startingFuel: 80,
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 16.0,
  ),

  // Stage 4: Low Fuel Survival
  const MissionConfig(
    stage: 4,
    title: 'Low Fuel Survival',
    objective: 'Land with limited fuel. Every drop counts.',
    gravity: 200,
    startingFuel: 35,
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 18.0,
  ),

  // Stage 5: Hazard Dodge
  const MissionConfig(
    stage: 5,
    title: 'Hazard Dodge',
    objective: 'Avoid rocks and debris while landing.',
    gravity: 200,
    startingFuel: 70,
    windX: 0,
    nightMode: false,
    hazardsEnabled: true,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 18.0,
  ),

  // Stage 6: Wind Drift Compensation
  const MissionConfig(
    stage: 6,
    title: 'Wind Drift Compensation',
    objective: 'Fight side push to stay on target.',
    gravity: 200,
    startingFuel: 100,
    windX: 40,
    nightMode: false,
    hazardsEnabled: false,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 18.0,
  ),

  // Stage 7: Night Landing
  const MissionConfig(
    stage: 7,
    title: 'Night Landing',
    objective: 'Land with limited visibility.',
    gravity: 200,
    startingFuel: 100,
    windX: 0,
    nightMode: true,
    hazardsEnabled: false,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 20.0,
  ),

  // Stage 8: Horizontal Transit
  const MissionConfig(
    stage: 8,
    title: 'Horizontal Transit',
    objective: 'Fly from the left pad to the right pad.',
    gravity: 200,
    startingFuel: 120,
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 25.0,
    startX: 0.2,  // Start on left side (20% from left)
    startY: 0.75, // Start lower (75% down from top)
    landingPadX: 0.8,  // Land on right side (80% from left)
    landingPadY: 0.75, // Same height
  ),

  // Stage 9: Canyon Crossing
  const MissionConfig(
    stage: 9,
    title: 'Canyon Crossing',
    objective: 'Cross the canyon and land on the far platform.',
    gravity: 200,
    startingFuel: 100,
    windX: -30,  // Wind pushing you back
    nightMode: false,
    hazardsEnabled: true,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 30.0,
    startX: 0.15,  // Start far left
    startY: 0.7,   // Mid-height
    landingPadX: 0.85,  // Land far right
    landingPadY: 0.7,   // Same height
  ),

  // Stage 10: Diagonal Descent
  const MissionConfig(
    stage: 10,
    title: 'Diagonal Descent',
    objective: 'Navigate diagonally while descending.',
    gravity: 200,
    startingFuel: 90,
    windX: 20,
    nightMode: false,
    hazardsEnabled: false,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 22.0,
    startX: 0.25,  // Start upper left
    startY: 0.15,  // Start high
    landingPadX: 0.75,  // Land lower right
    landingPadY: 0.75,  // Land low
  ),

  // Stage 11: Precision Platform Hop
  const MissionConfig(
    stage: 11,
    title: 'Precision Platform Hop',
    objective: 'Short hop to nearby platform. Don\'t overshoot!',
    gravity: 200,
    startingFuel: 50,
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 15.0,
    startX: 0.35,  // Start left
    startY: 0.7,   // Lower height
    landingPadX: 0.65,  // Land right (not too far)
    landingPadY: 0.7,   // Same height
  ),

  // Stage 12: Uphill Climb
  const MissionConfig(
    stage: 12,
    title: 'Uphill Climb',
    objective: 'Ascend and land on the elevated platform.',
    gravity: 200,
    startingFuel: 110,
    windX: 0,
    nightMode: false,
    hazardsEnabled: false,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 25.0,
    startX: 0.3,   // Start left
    startY: 0.75,  // Start low
    landingPadX: 0.7,   // Land right
    landingPadY: 0.3,   // Land high (challenging!)
  ),

  // Stage 13: Storm Traverse
  const MissionConfig(
    stage: 13,
    title: 'Storm Traverse',
    objective: 'Heavy winds and obstacles. Stay focused!',
    gravity: 200,
    startingFuel: 120,
    windX: 60,  // Strong wind
    nightMode: false,
    hazardsEnabled: true,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 35.0,
    startX: 0.2,
    startY: 0.6,
    landingPadX: 0.8,
    landingPadY: 0.6,
  ),

  // Stage 14: Night Transit
  const MissionConfig(
    stage: 14,
    title: 'Night Transit',
    objective: 'Cross to the far pad in complete darkness.',
    gravity: 200,
    startingFuel: 100,
    windX: 0,
    nightMode: true,
    hazardsEnabled: false,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 30.0,
    startX: 0.25,
    startY: 0.7,
    landingPadX: 0.75,
    landingPadY: 0.7,
  ),

  // Stage 15: Ultimate Challenge
  const MissionConfig(
    stage: 15,
    title: 'Ultimate Challenge',
    objective: 'Low fuel, wind, hazards, and a long journey. Good luck!',
    gravity: 200,
    startingFuel: 60,  // Low fuel
    windX: 40,
    nightMode: false,
    hazardsEnabled: true,
    maxLandingSpeed: 140.0,
    maxTimeSeconds: 40.0,
    startX: 0.15,   // Start far left
    startY: 0.3,    // Start high
    landingPadX: 0.85,  // Land far right
    landingPadY: 0.75,  // Land low
  ),
];
