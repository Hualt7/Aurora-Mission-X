/// Represents a checkpoint in the tutorial
class TutorialCheckpoint {
  final String id;
  final String title;
  final String instruction;
  final String? hint;
  final bool pauseGame;
  final Duration? timeout; // Auto-advance after this duration
  final bool Function(TutorialState)? completionCheck;

  const TutorialCheckpoint({
    required this.id,
    required this.title,
    required this.instruction,
    this.hint,
    this.pauseGame = false,
    this.timeout,
    this.completionCheck,
  });
}

/// Current state of the tutorial
class TutorialState {
  double altitude;
  double verticalSpeed;
  double fuel;
  bool thrustPressed;
  bool leftPressed;
  bool rightPressed;
  double rotation; // radians
  double elapsedTime;

  TutorialState({
    this.altitude = 0,
    this.verticalSpeed = 0,
    this.fuel = 100,
    this.thrustPressed = false,
    this.leftPressed = false,
    this.rightPressed = false,
    this.rotation = 0,
    this.elapsedTime = 0,
  });
}

/// First Flight tutorial configuration
class FirstFlightTutorial {
  static final List<TutorialCheckpoint> checkpoints = [
    // Step 1: Welcome
    TutorialCheckpoint(
      id: 'welcome',
      title: 'Welcome, Pilot!',
      instruction: 'Welcome to your first spaceflight! I\'m AURORA, your AI co-pilot.',
      pauseGame: true,
      timeout: const Duration(seconds: 3),
    ),

    // Step 2: Learn thrust
    TutorialCheckpoint(
      id: 'learn_thrust',
      title: 'Master the Thrust',
      instruction: 'Press and HOLD the 🔥 THRUST button to fire your engine.',
      hint: 'The thrust button is at the bottom center of your screen',
      pauseGame: true,
      completionCheck: (state) => state.thrustPressed,
    ),

    // Step 3: Feel the thrust
    TutorialCheckpoint(
      id: 'feel_thrust',
      title: 'Great Work!',
      instruction: 'Feel that? You\'re fighting gravity! Keep holding to slow your fall.',
      pauseGame: false,
      timeout: const Duration(seconds: 4),
    ),

    // Step 4: Learn rotation
    TutorialCheckpoint(
      id: 'learn_rotation',
      title: 'Rotation Control',
      instruction: 'Now press the ⬅️ LEFT button to rotate your ship.',
      pauseGame: true,
      completionCheck: (state) => state.leftPressed && state.rotation < -0.2,
    ),

    // Step 5: Straighten up
    TutorialCheckpoint(
      id: 'straighten',
      title: 'Straighten Up',
      instruction: 'Good! Now press ➡️ RIGHT to straighten back up.',
      pauseGame: false,
      completionCheck: (state) => state.rotation.abs() < 0.1,
    ),

    // Step 6: Prepare for landing
    TutorialCheckpoint(
      id: 'prepare_landing',
      title: 'Prepare for Landing',
      instruction: 'You\'re doing great! Now let\'s land. Keep your ship upright and slow your descent.',
      hint: 'Use thrust to keep vertical speed below 140 m/s',
      pauseGame: false,
      timeout: const Duration(seconds: 5),
    ),

    // Step 7: Final approach
    TutorialCheckpoint(
      id: 'final_approach',
      title: 'Final Approach',
      instruction: 'Almost there! Aim for the glowing cyan landing pad below.',
      pauseGame: false,
      completionCheck: (state) => state.altitude < 100,
    ),

    // Step 8: Touchdown
    TutorialCheckpoint(
      id: 'touchdown',
      title: 'Touchdown!',
      instruction: 'Gentle now... reduce speed and touch down softly!',
      pauseGame: false,
    ),
  ];
}
