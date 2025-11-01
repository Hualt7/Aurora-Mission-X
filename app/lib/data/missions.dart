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
];
