import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flame/game.dart';
import '../game/lander_game.dart';
import '../models/mission_config.dart';
import '../models/tutorial_checkpoint.dart';
import '../widgets/tutorial_overlay.dart';
import '../widgets/starfield_background.dart';
import '../widgets/aurora_button.dart';
import '../services/progression_store.dart';

class TutorialGameScreen extends StatefulWidget {
  const TutorialGameScreen({super.key});

  @override
  State<TutorialGameScreen> createState() => _TutorialGameScreenState();
}

class _TutorialGameScreenState extends State<TutorialGameScreen> {
  late final LanderGame game;
  Timer? _uiTimer;
  Timer? _checkpointTimer;
  bool _showLoading = true;

  int _currentCheckpointIndex = 0;
  bool _gamePaused = false;
  TutorialState _tutorialState = TutorialState();

  final List<TutorialCheckpoint> _checkpoints = FirstFlightTutorial.checkpoints;

  @override
  void initState() {
    super.initState();

    // Create a simple tutorial mission (Stage 1)
    final tutorialMission = MissionConfig(
      stage: 1,
      title: 'Tutorial',
      objective: 'Learn the basic controls and landing techniques.',
      gravity: 150.0, // Gentle gravity for learning
      startingFuel: 150.0,
      windX: 0.0, // No wind for tutorial
      nightMode: false,
      hazardsEnabled: false,
      maxLandingSpeed: 140.0,
      maxTimeSeconds: 120.0,
    );

    game = LanderGame(
      mission: tutorialMission,
      aiChallengeMode: false,
      onMissionEnd: _handleMissionEnd,
      onMissionReset: () {
        setState(() {
          _currentCheckpointIndex = 0;
          _gamePaused = _checkpoints[0].pauseGame;
        });
      },
    );

    // Guarantee a clean slate
    WidgetsBinding.instance.addPostFrameCallback((_) {
      game.resetControls();
      _gamePaused = _checkpoints[0].pauseGame;
    });

    // UI timer for updating state
    _uiTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      _updateTutorialState();
      _checkCheckpointCompletion();
      setState(() {});
    });

    // Checkpoint timeout timer
    _checkpointTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) return;
      _checkTimeout();
    });

    // Loading delay
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _showLoading = false);
    });
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    _checkpointTimer?.cancel();
    super.dispose();
  }

  void _updateTutorialState() {
    // Update tutorial state from game state
    _tutorialState.altitude = game.lander.position.y;
    _tutorialState.verticalSpeed = game.velocity.y.abs();
    _tutorialState.fuel = game.fuel;
    _tutorialState.thrustPressed = game.thrustPressed;
    _tutorialState.leftPressed = game.leftPressed;
    _tutorialState.rightPressed = game.rightPressed;
    _tutorialState.rotation = game.rotationAngle;
    _tutorialState.elapsedTime = game.elapsedTime;
  }

  void _checkCheckpointCompletion() {
    if (_currentCheckpointIndex >= _checkpoints.length) return;

    final checkpoint = _checkpoints[_currentCheckpointIndex];

    // Check if completion condition is met
    if (checkpoint.completionCheck != null) {
      if (checkpoint.completionCheck!(_tutorialState)) {
        _advanceCheckpoint();
      }
    }
  }

  void _checkTimeout() {
    if (_currentCheckpointIndex >= _checkpoints.length) return;

    final checkpoint = _checkpoints[_currentCheckpointIndex];

    // Check if checkpoint has timed out
    if (checkpoint.timeout != null) {
      if (_tutorialState.elapsedTime >= checkpoint.timeout!.inSeconds) {
        _advanceCheckpoint();
      }
    }
  }

  void _advanceCheckpoint() {
    setState(() {
      _currentCheckpointIndex++;

      if (_currentCheckpointIndex >= _checkpoints.length) {
        // Tutorial complete!
        _completeTutorial();
      } else {
        // Update pause state for new checkpoint
        final nextCheckpoint = _checkpoints[_currentCheckpointIndex];
        _gamePaused = nextCheckpoint.pauseGame;
      }
    });
  }

  void _completeTutorial() {
    // Mark tutorial as completed in ProgressionStore
    ProgressionStore.markTutorialCompleted();
  }

  void _handleMissionEnd() {
    if (game.missionFinished && game.landingResult == 'LANDED SAFE') {
      // Successful landing completes the tutorial
      _completeTutorial();
    }
    setState(() {});
  }

  void _handleContinue() {
    setState(() {
      _gamePaused = false;
    });
  }

  void _handleExit() {
    Navigator.of(context).pop();
  }

  TutorialCheckpoint? get _currentCheckpoint {
    if (_currentCheckpointIndex >= _checkpoints.length) return null;
    return _checkpoints[_currentCheckpointIndex];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final checkpoint = _currentCheckpoint;
    final tutorialComplete = _currentCheckpointIndex >= _checkpoints.length;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Layer 1: Starfield background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 200,
              twinkle: true,
            ),
          ),

          // Layer 2: Game content
          SafeArea(
            child: Stack(
              children: [
                // Game widget
                Center(child: GameWidget(game: game)),

                // Tutorial overlay (top center)
                if (checkpoint != null && !game.missionFinished)
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: TutorialOverlay(
                      checkpoint: checkpoint,
                      onDismiss: checkpoint.pauseGame ? _handleContinue : null,
                      showContinueButton: checkpoint.pauseGame && (checkpoint.completionCheck == null || !checkpoint.completionCheck!(_tutorialState)),
                    ),
                  ),

                // Tutorial complete message
                if (tutorialComplete || (game.missionFinished && game.landingResult == 'LANDED SAFE'))
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      color: Colors.black.withOpacity(0.8),
                      child: Center(
                        child: Container(
                          margin: const EdgeInsets.all(32),
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A0F1A),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF00E0FF),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E0FF).withOpacity(0.5),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                '🎓 TUTORIAL COMPLETE',
                                style: TextStyle(
                                  fontFamily: 'Orbitron',
                                  color: Color(0xFF00E0FF),
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'Congratulations, Pilot!\n\nYou\'ve completed your first flight training.\nYou\'re now ready for real missions!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  height: 1.6,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 32),
                              AuroraButton(
                                label: 'CONTINUE TO MISSIONS',
                                onPressed: _handleExit,
                                size: AuroraButtonSize.large,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // Loading indicator
                if (_showLoading)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF00E0FF),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
