import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../models/mission_config.dart';
import '../models/medal.dart';
import '../models/mission_stats.dart';
import '../models/practice_config.dart';
import '../models/lander_skin.dart';
import '../models/daily_challenge.dart';
import '../models/coop_config.dart';
import '../models/flight_recording.dart';
import '../services/progression_store.dart';
import '../services/challenge_manager.dart';
import '../services/sfx_service.dart';
import 'hazard_manager.dart';
import 'ai_controller.dart';
import 'thruster.dart';
import 'demo_runner.dart';
import 'environmental_effects.dart';
import 'flight_recorder.dart';
import 'collectibles.dart';
import '../models/power_up.dart';
import 'rescue_astronaut.dart';
import 'components/wind_particles.dart';

// Flags
bool kDemoMuteHazards = true;      // hide hazards during demo
bool kDemoMuteWind    = true;      // no wind during demo

// NOTE: Flame 1.33.0 doesn't support TapDetector mixin
// Tap-to-retry will be handled in the Flutter UI layer (game_screen.dart)
class LanderGame extends FlameGame {
  // Sprite asset paths
  static const String kUserLanderPng = 'assets/images/lander_user.png';
  static const String kAiLanderPng = 'assets/images/lander_ai.png';
  static const String kRockPng = 'assets/images/rock.png';
  
  // Feature flag: keep sprites OFF until files are confirmed in place
  static const bool useSpriteLander = true;
  LanderGame({
    required this.mission,
    this.onMissionEnd,
    this.onMissionReset,
    this.aiChallengeMode = false,
    this.practiceConfig,
    this.coopConfig,
  });

  final MissionConfig mission;
  final void Function()? onMissionEnd;
  final void Function()? onMissionReset;
  final bool aiChallengeMode;
  final PracticeConfig? practiceConfig;
  final CoopConfig? coopConfig;
  
  // Flutter UI change notifier (for non-Listenable updates from Flame)
  void Function()? onStateChanged;

  late PositionComponent lander;
  PositionComponent? aiLander;
  late RectangleComponent landingPad;
  RectangleComponent? startPad; // Start pad for stages 7+ (green pad - landing surface)
  
  // Sprite references (for when using sprites)
  Sprite? _userLanderSprite;
  Sprite? _aiLanderSprite;
  Sprite? _rockSprite;
  
  // Thruster components (particle emitters)
  Thruster? _playerThruster;
  Thruster? _aiThruster;
  late TextComponent hudText;
  HazardManager? hazardManager;
  LanderAIController? aiController;
  bool aiFinished = false;
  bool aiLandedSafe = false;
  bool aiCrashed = false;

  // Environmental effects
  MeteorShower? meteorShower;
  WindParticles? windParticles;

  // Flight recording
  FlightRecorder? flightRecorder;
  bool enableRecording = true; // Enabled by default for stats and replay

  // Power-ups system
  CollectibleManager? collectibleManager;
  final List<ActivePowerUp> _activePowerUps = [];
  bool hasShield = false;
  double scoreMultiplier = 1.0;
  double gameSpeedMultiplier = 1.0;

  // Moving landing pad
  double _padMovementDirection = 1.0; // 1 = right, -1 = left
  double _padStartX = 0.0; // Original X position

  // Multi-checkpoint system
  List<PositionComponent> checkpointMarkers = [];
  Set<int> touchedCheckpoints = {};
  int nextRequiredCheckpoint = 0;

  // Rescue mission system
  RescueManager? rescueManager;
  bool allAstronautsRescued = false;

  // Ghost racing
  PositionComponent? ghostLander;

  // demo
  bool isDemoPlaying = false;
  DemoRunner? _demo;
  
  final double landingPadWidth = 80;
  final double landingPadHeight = 20;
  final double safeLandingSpeed = 140; // was 50, too strict for gravity=200
  
  final double uiControlHeight = 120.0; // height of the bottom control bar
  final double groundHeight = 60.0;     // rock ground strip
  
  // layout constants (computed in onLoad)
  double groundY = 0;
  double padY = 0;

  // physics state
  Vector2 velocity = Vector2(0, 0);
  double rotationAngle = 0; // radians
  double angularVelocity = 0;
  
  // physics tune (smoother controls)
  double thrustForce = 300;
  double rotationForce = 2.0;
  final double maxRotationSpeed = 1.5;
  double _thrustCurrent = 0.0; // smooth thrust value

  // game state
  double fuel = 100.0;
  final double fuelConsumption = 20.0;
  bool gameEnded = false;
  int score = 0;
  bool missionFinished = false;
  double elapsedTime = 0.0;
  
  // PLAYER result tracking for AI Challenge
  bool playerFinished = false;
  bool playerLandedSafe = false;
  bool playerCrashed = false;
  
  // AI Challenge summary
  bool battleFinished = false;
  String battleResultTitle = '';
  String battleResultDetail = '';
  
  // WIND state
  double currentWindX = 0.0;        // actual wind applied right now
  double _windTargetX = 0.0;        // where the wind is trying to go
  double _windTimer = 0.0;          // time accumulator for gust logic
  
  // landing result tracking
  String? landingResult; // "LANDED SAFE", "CRASHED", "LANDED OFF TARGET"
  String? resultTitleOverride; // For special cases like "HIT HAZARD ❌"
  double impactSpeed = 0;
  double lastImpactSpeed = 0.0;
  
  // Progression tracking
  MissionPerformance? lastMissionPerformance;
  Medal? lastEarnedMedal;
  
  // store last result info for overlay
  String lastImpactSpeedText = "";
  String lastFuelRemainingText = "";
  String lastAdviceText = "";
  
  // Starfield for game background
  final List<_GameStar> _stars = [];
  bool _starsInitialized = false;
  _ShootingStar? _shootingStar;
  double _nextShootingStarTime = 5.0; // First shooting star at 5s

  // Camera shake system
  Vector2 _cameraShakeOffset = Vector2.zero();
  double _shakeIntensity = 0.0;
  double _shakeDecay = 0.0;
  
  // Private fields for final result data
  String _finalSubtitle = '';
  String _finalAdvice = '';
  double _finalImpactSpeed = 0.0;
  double _finalFuelAtEnd = 0.0;

  // input state
  bool leftPressed = false;
  bool rightPressed = false;
  bool thrustPressed = false;
  bool inputEnabled = true; // disabled during demo
  bool _wasThrusterActive = false; // Track thruster state for audio

  // Co-op mode input state
  bool player1ThrustPressed = false;
  bool player1LeftPressed = false;
  bool player1RightPressed = false;
  bool player2ThrustPressed = false;
  bool player2LeftPressed = false;
  bool player2RightPressed = false;

  // Alternating turns state
  ActivePlayer activePlayer = ActivePlayer.player1;
  double _turnTimer = 0.0;

  // loading state
  bool isLoaded = false;

  /// Reset all control inputs to false (called when screen opens)
  void resetControls() {
    leftPressed = false;
    rightPressed = false;
    thrustPressed = false;
    player1ThrustPressed = false;
    player1LeftPressed = false;
    player1RightPressed = false;
    player2ThrustPressed = false;
    player2LeftPressed = false;
    player2RightPressed = false;
  }

  /// Update combined control state from co-op players
  void _updateCoopControls() {
    if (coopConfig == null) return;

    switch (coopConfig!.controlSplit) {
      case CoopControlSplit.thrustAndRotation:
        // Player 1: Thrust only, Player 2: Rotation only
        thrustPressed = player1ThrustPressed;
        leftPressed = player2LeftPressed;
        rightPressed = player2RightPressed;
        break;

      case CoopControlSplit.leftAndRight:
        // Player 1: Thrust + left, Player 2: Thrust + right
        thrustPressed = player1ThrustPressed || player2ThrustPressed;
        leftPressed = player1LeftPressed;
        rightPressed = player2RightPressed;
        break;

      case CoopControlSplit.alternatingTurns:
        // Only active player has control
        if (activePlayer == ActivePlayer.player1) {
          thrustPressed = player1ThrustPressed;
          leftPressed = player1LeftPressed;
          rightPressed = player1RightPressed;
        } else {
          thrustPressed = player2ThrustPressed;
          leftPressed = player2LeftPressed;
          rightPressed = player2RightPressed;
        }
        break;
    }
  }
  
  // HUD display smoothing
  double _displayAltitude = 0;
  double _displayVSpeed = 0;

  // AURORA live coach
  String coachMessage = '';
  double _coachTimer = 0.0;

  // Helper getter for night mode readability
  bool get isNight => mission.nightMode == true;

  /// Trigger camera shake with given intensity (0-10 range recommended)
  void _triggerCameraShake(double intensity) {
    _shakeIntensity = intensity;
    _shakeDecay = intensity / 0.3; // Decay over 0.3 seconds
  }

  /// Get the completed flight recording (if available)
  FlightRecording? getFlightRecording() {
    return flightRecorder?.getRecording();
  }

  /// Spawn dust cloud effect at landing position
  void _spawnDustCloud(Vector2 position, double intensity) {
    final dustCloud = DustCloud(
      position: position,
      intensity: intensity.clamp(0.0, 1.0),
    );
    add(dustCloud);
  }

  @override
  Future<void> onLoad() async {
    // Make sure Flame doesn't prepend its own folder to your full paths
    images.prefix = '';

    // Try to load sprites if enabled
    if (useSpriteLander) {
      try {
        final userImage = await images.load(kUserLanderPng);
        _userLanderSprite = Sprite(userImage);
        print('✅ Loaded user lander sprite: $kUserLanderPng (${userImage.width}x${userImage.height})');
      } catch (e, stackTrace) {
        print('⚠️ Lander sprite failed to load ($kUserLanderPng), using fallback rectangle.');
        print('   Error: $e');
        print('   Stack: $stackTrace');
        _userLanderSprite = null;
      }
      
      // Always try to load AI sprite (needed even if not in challenge mode for future use)
      try {
        final aiImage = await images.load(kAiLanderPng);
        _aiLanderSprite = Sprite(aiImage);
        print('✅ Loaded AI lander sprite: $kAiLanderPng (${aiImage.width}x${aiImage.height})');
      } catch (e, stackTrace) {
        print('⚠️ AI lander sprite failed to load ($kAiLanderPng), using fallback rectangle.');
        print('   Error: $e');
        print('   Stack: $stackTrace');
        _aiLanderSprite = null;
      }
    }
    
    // Load rock sprite for hazards (independent of useSpriteLander flag)
    try {
      final rockImage = await images.load(kRockPng);
      _rockSprite = Sprite(rockImage);
      print('✅ Loaded rock sprite: $kRockPng (${rockImage.width}x${rockImage.height})');
    } catch (e, stackTrace) {
      print('⚠️ Rock sprite failed to load ($kRockPng), using fallback rectangle.');
      print('   Error: $e');
      print('   Stack: $stackTrace');
      _rockSprite = null;
    }
    
    // Create lander (sprite or rectangle) with custom starting position
    final double startPosX = mission.startX != null
        ? (size.x * mission.startX!) - 20
        : size.x / 2 - 20;

    // For stages with start pad (7+), spawn lander ON TOP of the pad
    final double startPosY;
    if (mission.startX != null && mission.startY != null) {
      // Lander should spawn on top of start pad, not inside it
      final double startPadY = size.y * mission.startY!;
      startPosY = startPadY - 40; // 40 is lander height
    } else {
      startPosY = 100; // Default spawn height
    }

    final landerPosition = Vector2(startPosX, startPosY);
    final landerSize = Vector2(40, 40);
    
    // Get selected skin color
    final selectedSkinType = ProgressionStore.getSelectedSkin();
    final selectedSkin = LanderSkin.getSkin(selectedSkinType);
    final landerColor = selectedSkin.primaryColor;

    if (useSpriteLander && _userLanderSprite != null) {
      lander = SpriteComponent(
        sprite: _userLanderSprite!,
        position: landerPosition,
        size: landerSize,
      );
      print('✅ Created SpriteComponent for user lander');
    } else {
      lander = RectangleComponent(
        position: landerPosition,
        size: landerSize,
        paint: Paint()..color = landerColor,
      );
      print('⚠️ Created RectangleComponent fallback for user lander with skin: ${selectedSkin.name}');
    }
    add(lander);
    
    // Create and attach player thruster
    _playerThruster = Thruster()
      ..anchor = Anchor.topCenter
      ..position = Vector2(lander.size.x / 2, lander.size.y); // bottom-center
    lander.add(_playerThruster!);
    _playerThruster!.setActive(false);

    // If AI Challenge Mode, spawn AI lander (cyan-ish) near the top-left of player
    if (aiChallengeMode) {
      final aiLanderPosition = Vector2(size.x / 2 - 80, 90);
      final aiLanderSize = Vector2(40, 40);
      
      if (useSpriteLander && _aiLanderSprite != null) {
        aiLander = SpriteComponent(
          sprite: _aiLanderSprite!,
          position: aiLanderPosition,
          size: aiLanderSize,
        );
        print('✅ Created SpriteComponent for AI lander');
      } else {
        aiLander = RectangleComponent(
          position: aiLanderPosition,
          size: aiLanderSize,
          paint: Paint()..color = const Color(0xFF00E0FF),
        );
        print('⚠️ Created RectangleComponent fallback for AI lander (sprite was null: ${_aiLanderSprite == null})');
      }
      add(aiLander!);
      
      // Create and attach AI thruster
      _aiThruster = Thruster()
        ..anchor = Anchor.topCenter
        ..position = Vector2(aiLander!.size.x / 2, aiLander!.size.y);
      aiLander!.add(_aiThruster!);
      _aiThruster!.setActive(false);
    }

    // HUD (top-left)
    hudText = TextComponent(
      text: '',
      position: Vector2(16, 16),
      textRenderer: TextPaint(
        style: const TextStyle(
          fontFamily: 'Orbitron',
          color: Color(0xFF00E0FF),
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.2,
        ),
      ),
    );
    add(hudText);

    // Compute layout constants
    groundY = size.y - uiControlHeight - groundHeight;

    // For stages with custom landing pad positions (elevated platforms),
    // adjust groundY to be below the lowest point to prevent instant collision
    if (mission.landingPadY != null || mission.startY != null) {
      final lowestY = [
        mission.landingPadY ?? 0,
        mission.startY ?? 0,
      ].reduce((a, b) => a > b ? a : b);

      // Only adjust if custom positions are above default ground
      final customGroundY = size.y * lowestY + 100; // 100px below lowest point
      if (customGroundY > groundY) {
        groundY = customGroundY;
      }
    }

    padY = groundY - landingPadHeight;

    // Create START PAD if this is a two-pad stage (stages 7+)
    if (mission.startX != null && mission.startY != null) {
      final double startPadX = (size.x * mission.startX!) - landingPadWidth / 2;
      final double startPadY = size.y * mission.startY!;

      startPad = RectangleComponent(
        position: Vector2(startPadX, startPadY),
        size: Vector2(landingPadWidth, landingPadHeight),
        paint: Paint()
          ..shader = ui.Gradient.linear(
            const ui.Offset(0, 0),
            ui.Offset(0, landingPadHeight.toDouble()),
            const [
              Color(0xFF00FF88), // green glow edge (start pad)
              Color(0xFF003B30), // darker green core
            ],
          ),
      );

      if (isNight) {
        startPad!.paint = Paint()
          ..shader = ui.Gradient.radial(
            ui.Offset(startPad!.size.x / 2, startPad!.size.y / 2),
            landingPadWidth * 1.2,
            const [
              Color(0xFF00FF88),   // bright green core
              Color(0x5500FF88),   // softer green halo
              Color(0x0000FF88),   // fade to transparent
            ],
            [0.0, 0.4, 1.0],
          );
      }

      add(startPad!);
    }

    // Calculate landing pad position (use custom position or default)
    final double padX = mission.landingPadX != null
        ? (size.x * mission.landingPadX!) - landingPadWidth / 2
        : size.x / 2 - landingPadWidth / 2;

    final double customPadY = mission.landingPadY != null
        ? size.y * mission.landingPadY!
        : padY;

    // Create DESTINATION/LANDING PAD (cyan - the target)
    landingPad = RectangleComponent(
      position: Vector2(padX, customPadY),
      size: Vector2(landingPadWidth, landingPadHeight),
      paint: Paint()
        ..shader = ui.Gradient.linear(
          const ui.Offset(0, 0),
          ui.Offset(0, landingPadHeight.toDouble()),
          const [
            Color(0xFF00E0FF), // cyan glow edge
            Color(0xFF003B47), // darker inner core
          ],
        ),
    );

    if (isNight) {
      landingPad.paint = Paint()
        ..shader = ui.Gradient.radial(
          // center of glow
          ui.Offset(landingPad.size.x / 2, landingPad.size.y / 2),
          // radius of glow
          landingPadWidth * 1.2,
          // colors inner→outer
          const [
            Color(0xFF00E0FF),   // bright cyan core
            Color(0x5500E0FF),   // softer cyan halo
            Color(0x0000E0FF),   // fade to transparent
          ],
          // stops
          [0.0, 0.4, 1.0],
        );
    }

    add(landingPad);

    // Store initial pad position for moving pad
    _padStartX = landingPad.position.x;

    // Create checkpoints if configured
    if (mission.checkpoints != null && mission.checkpoints!.isNotEmpty) {
      for (int i = 0; i < mission.checkpoints!.length; i++) {
        final checkpointPos = mission.checkpoints![i];
        final checkpoint = RectangleComponent(
          position: checkpointPos,
          size: Vector2(30, 30),
          paint: Paint()
            ..color = const Color(0xFFFFD700).withOpacity(0.6), // Gold
        );
        add(checkpoint);
        checkpointMarkers.add(checkpoint);
      }
    }

    // Create rescue mission if configured
    if (mission.astronautPositions != null && mission.astronautPositions!.isNotEmpty) {
      rescueManager = RescueManager(
        astronautPositions: mission.astronautPositions!,
        onRescue: (index) {
          score += (200 * scoreMultiplier).toInt();
          _showCoachMessage('Astronaut Rescued! ${rescueManager!.rescuedCount}/${rescueManager!.totalAstronauts}', 2.0);
          // Track challenge progress
          ChallengeManager.incrementProgress(ChallengeObjective.rescueAstronauts);
        },
        onAllRescued: () {
          allAstronautsRescued = true;
          score += (500 * scoreMultiplier).toInt();
          _showCoachMessage('All Astronauts Rescued! Bonus +500!', 3.0);
        },
      );
      add(rescueManager!);
    }

    // Create ghost lander for time trial mode
    if (mission.timeTrialMode && mission.ghostRecording != null) {
      ghostLander = RectangleComponent(
        position: Vector2(size.x / 2 - 60, 90),
        size: Vector2(40, 40),
        paint: Paint()..color = const Color(0x8800E0FF), // Semi-transparent cyan
      );
      add(ghostLander!);
    }

    // Initialize fuel from mission config
    fuel = mission.startingFuel;

    // Initialize AI controller (with its own fuel) if needed
    if (aiChallengeMode) {
      aiController = LanderAIController()..fuel = mission.startingFuel;
      aiFinished = false;
      aiLandedSafe = false;
      aiCrashed = false;
    }

    // Initialize wind from mission config
    currentWindX = mission.windX;
    _windTargetX = mission.windX;
    _windTimer = 0.0;

    // Initialize hazard manager if hazards are enabled
    if (mission.hazardsEnabled) {
      hazardManager = HazardManager(
        gameRefSize: size,
        groundY: groundY,
        rockSprite: _rockSprite,
      );
    }

    // Add meteor shower for dramatic stages (8+, night mode, or hazard stages)
    if (mission.stage >= 8 || mission.nightMode || mission.hazardsEnabled) {
      meteorShower = MeteorShower(
        gameSize: size,
        spawnInterval: mission.nightMode ? 2.5 : 4.0, // More frequent at night
      );
      add(meteorShower!);
    }

    // Add wind particle effects if wind is present
    if (mission.windX.abs() > 0.05) {
      windParticles = WindParticles();
      windParticles!.updateScreenSize(size.x, size.y);
      windParticles!.windStrength = mission.windX / 30.0; // Normalize to -1.0 to 1.0
      add(windParticles!);
    }

    // Initialize flight recorder if enabled (not in demo or AI challenge mode)
    if (enableRecording && !aiChallengeMode) {
      flightRecorder = FlightRecorder(
        stage: mission.stage,
        playerName: 'Player', // TODO: Get from user profile
      );
      add(flightRecorder!);
      flightRecorder!.startRecording();
    }

    // Initialize collectible manager (not in practice mode or AI challenge)
    if (!aiChallengeMode && practiceConfig == null) {
      collectibleManager = CollectibleManager(
        gameSize: size,
        onCollect: _handlePowerUpCollect,
        spawnInterval: 15.0,
        maxCollectibles: 3,
      );
      add(collectibleManager!);
    }

    // Mark as loaded
    isLoaded = true;
  }

  @override
  void update(double dt) {
    // Prevent giant jumps if a frame lags. Limit to ~1/30s per tick.
    if (dt > 1 / 30) {
      dt = 1 / 30;
    }

    super.update(dt);

    // Tick down coach message timer
    if (_coachTimer > 0) {
      _coachTimer -= dt;
      if (_coachTimer <= 0) {
        coachMessage = '';
        _coachTimer = 0;
      }
    }

    // Don't update before loaded
    if (!isLoaded) return;

    // Demo mode: skip normal physics, let DemoRunner control lander
    if (isDemoPlaying) {
      // Still update HUD and consume fuel when thrusting
      _updateHUD();
      
      // Consume fuel when thruster is active in demo (except for unlimited fuel stages)
      if (_playerThruster != null && _playerThruster!.isActive && fuel > 0) {
        // Stage 8+ has unlimited fuel, don't consume
        if (mission.stage < 8) {
          fuel = (fuel - fuelConsumption * dt).clamp(0, mission.startingFuel);
        }

        // Turn off thruster if fuel reaches 0
        if (fuel <= 0) {
          _playerThruster!.setActive(false);
        }
      }
      
      // Update hazards in demo mode
      hazardManager?.step(dt);
      
      return;
    }

    // Don't update if game ended
    if (gameEnded) return;

    // Update co-op controls
    if (coopConfig != null) {
      // Handle alternating turns timer
      if (coopConfig!.controlSplit == CoopControlSplit.alternatingTurns &&
          coopConfig!.turnDuration != null) {
        _turnTimer += dt;
        if (_turnTimer >= coopConfig!.turnDuration!) {
          // Switch active player
          activePlayer = activePlayer == ActivePlayer.player1
              ? ActivePlayer.player2
              : ActivePlayer.player1;
          _turnTimer = 0.0;
          _showCoachMessage(
            activePlayer == ActivePlayer.player1
                ? '${coopConfig!.player1Name}\'s Turn!'
                : '${coopConfig!.player2Name}\'s Turn!',
            1.5,
          );
        }
      }

      // Update combined control state
      _updateCoopControls();
    }

    // Apply game speed multiplier (slow motion power-up)
    dt *= gameSpeedMultiplier;

    // Update power-ups
    _updatePowerUps(dt);

    // Check collectible collisions
    collectibleManager?.checkCollisions(lander);

    // Update moving landing pad
    if (mission.movingPad && !gameEnded) {
      final newX = landingPad.position.x + (mission.movingPadSpeed * _padMovementDirection * dt);

      // Check bounds and reverse direction
      if (newX > _padStartX + mission.movingPadRange) {
        _padMovementDirection = -1.0;
        landingPad.position.x = _padStartX + mission.movingPadRange;
      } else if (newX < _padStartX - mission.movingPadRange) {
        _padMovementDirection = 1.0;
        landingPad.position.x = _padStartX - mission.movingPadRange;
      } else {
        landingPad.position.x = newX;
      }
    }

    // Check checkpoint collisions
    if (checkpointMarkers.isNotEmpty && !gameEnded) {
      for (int i = 0; i < checkpointMarkers.length; i++) {
        // Skip if already touched
        if (touchedCheckpoints.contains(i)) continue;

        // Skip if requires sequential and not the next one
        if (mission.requireSequential && i != nextRequiredCheckpoint) continue;

        final checkpoint = checkpointMarkers[i];
        final distance = lander.position.distanceTo(checkpoint.position);

        if (distance < 50) { // Collision radius
          touchedCheckpoints.add(i);
          if (mission.requireSequential) {
            nextRequiredCheckpoint++;
          }

          // Visual feedback - change checkpoint color
          if (checkpoint is RectangleComponent) {
            checkpoint.paint = Paint()..color = const Color(0xFF00FF00); // Green when touched
          }

          // Score bonus
          score += (100 * scoreMultiplier).toInt();
          _showCoachMessage('Checkpoint ${i + 1}/${checkpointMarkers.length}!', 2.0);

          // Track challenge progress
          ChallengeManager.incrementProgress(ChallengeObjective.touchCheckpoints);
        }
      }
    }

    // Check rescue collisions
    rescueManager?.checkCollisions(lander);

    // Update ghost lander for time trial mode
    if (mission.timeTrialMode && ghostLander != null && mission.ghostRecording != null) {
      final recording = mission.ghostRecording!;
      // Find frame closest to current elapsed time
      final targetFrame = recording.frames.firstWhere(
        (frame) => frame.timestamp >= elapsedTime,
        orElse: () => recording.frames.last,
      );
      ghostLander!.position = targetFrame.position.clone();
      ghostLander!.angle = targetFrame.angle;
    }

    // Track elapsed time
    elapsedTime += dt;

    // Update camera shake
    if (_shakeIntensity > 0) {
      final random = math.Random();
      _cameraShakeOffset = Vector2(
        (random.nextDouble() - 0.5) * _shakeIntensity * 2,
        (random.nextDouble() - 0.5) * _shakeIntensity * 2,
      );
      _shakeIntensity -= _shakeDecay * dt;
      if (_shakeIntensity < 0) {
        _shakeIntensity = 0;
        _cameraShakeOffset = Vector2.zero();
      }
    }

    // Apply rotation input (with smoothing)
    if (inputEnabled) {
      final targetRotVel = (leftPressed ? -1.0 : 0.0) + (rightPressed ? 1.0 : 0.0);
      angularVelocity = ui.lerpDouble(angularVelocity, targetRotVel * rotationForce, 0.12)!;
      angularVelocity = angularVelocity.clamp(-maxRotationSpeed, maxRotationSpeed);
      rotationAngle += angularVelocity * dt;
      lander.angle = rotationAngle;
    }

    // Apply gravity from mission config (with practice mode multiplier)
    final effectiveGravity = mission.gravity * (practiceConfig?.gravityMultiplier ?? 1.0);
    velocity.y += effectiveGravity * dt;

    // --- WIND / DRIFT SIMULATION ---
    final effectiveWindMultiplier = practiceConfig?.windMultiplier ?? 1.0;
    if (mission.windX != 0 && !gameEnded) {
      // advance timer
      _windTimer += dt;

      // every ~2 seconds, pick a new wind target around mission.windX
      if (_windTimer > 2.0) {
        _windTimer = 0.0;
        // pick a new gust target within +/- 20% of mission.windX (with practice mode multiplier)
        final base = mission.windX * effectiveWindMultiplier;
        final variation = (base.abs() * 0.2); // 20% wiggle
        final randSign = (math.Random().nextBool() ? 1.0 : -1.0);
        final offset = math.Random().nextDouble() * variation * randSign;
        _windTargetX = base + offset;
      }

      // smoothly move currentWindX toward _windTargetX
      // (like lerp each frame)
      const windResponse = 1.5; // how fast it follows target
      currentWindX = ui.lerpDouble(currentWindX, _windTargetX, dt * windResponse)!;

      // apply wind as horizontal acceleration
      // feels like "the air is pushing me sideways"
      velocity.x += currentWindX * dt;

      // Update wind particle effects to match current wind
      if (windParticles != null) {
        windParticles!.windStrength = currentWindX / 30.0; // Normalize to -1.0 to 1.0
      }
    }

    // Apply thrust (with smoothing)
    if (inputEnabled) {
      final desiredThrust = thrustPressed && fuel > 0 ? thrustForce : 0.0;
      _thrustCurrent = ui.lerpDouble(_thrustCurrent, desiredThrust, 0.18)!;

      if (_thrustCurrent > 1.0) {
        final thrustX = -_thrustCurrent * math.sin(rotationAngle);
        final thrustY = -_thrustCurrent * math.cos(rotationAngle);
        velocity.x += thrustX * dt;
        velocity.y += thrustY * dt;
        // Consume fuel unless unlimited fuel is enabled (practice mode or stage 8+)
        final hasUnlimitedFuel = (practiceConfig?.unlimitedFuel ?? false) || mission.stage >= 8;
        if (!hasUnlimitedFuel) {
          fuel = (fuel - fuelConsumption * dt).clamp(0, mission.startingFuel);
        }

        // Camera shake from thrusting (subtle, continuous)
        _triggerCameraShake(1.5);
      }
    }
    
    final playerThrustOn = thrustPressed && fuel > 0;
    if (playerThrustOn) {

      // visual color when thrusting (only for rectangle fallback, not sprites)
      if (lander is RectangleComponent) {
        final rectLander = lander as RectangleComponent;
        if (isNight) {
          // warm engine glow in the dark
          rectLander.paint.color = const Color(0xFFFFC15A); // soft amber
          rectLander.paint.maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.outer, 12);
        } else {
          rectLander.paint.color = Colors.orangeAccent;
          rectLander.paint.maskFilter = null;
        }
      }
    } else {
      // idle color (only for rectangle fallback, not sprites)
      if (lander is RectangleComponent) {
        final rectLander = lander as RectangleComponent;
        if (isNight) {
          // muted cyan so you can still see the craft at night
          rectLander.paint.color = const Color(0xFF00E0FF);
          rectLander.paint.maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.outer, 12);
        } else {
          rectLander.paint.color = Colors.white;
          rectLander.paint.maskFilter = null;
        }
      }
    }
    
    // Toggle player thruster based on thrust input
    final showPlayerFlame = thrustPressed && fuel > 0 && !missionFinished;
    _playerThruster?.setActive(showPlayerFlame);

    // Engine sound removed per user request (was annoying)
    // if (showPlayerFlame && !_wasThrusterActive) {
    //   SFXService().playEngine();
    // }
    _wasThrusterActive = showPlayerFlame;

    // Set thruster intensity based on current thrust level
    if (_playerThruster != null) {
      final normalizedThrust = _thrustCurrent / thrustForce;
      _playerThruster!.setIntensity(normalizedThrust);
    }

    // Apply horizontal friction (dt-scaled for consistent feel across frame rates)
    final frictionStrength = 3.0; // higher = more damping
    velocity.x -= velocity.x * frictionStrength * dt;
    angularVelocity *= 0.95; // keep angular damping as-is for now

    // Update position
    lander.position += velocity * dt;

    // Record frame if recorder is active and it's time for a new frame
    if (flightRecorder != null && flightRecorder!.shouldRecordFrame()) {
      flightRecorder!.recordFrame(
        position: lander.position,
        velocity: velocity,
        angle: rotationAngle,
        fuel: fuel,
        thrustPressed: thrustPressed && inputEnabled,
        leftPressed: leftPressed && inputEnabled,
        rightPressed: rightPressed && inputEnabled,
      );
    }

    // --- HAZARD COLLISION CHECK ---
    hazardManager?.step(dt);

    if (!gameEnded && mission.hazardsEnabled && hazardManager != null) {
      // Build lander rect for AABB collision
      final landerRect = Rect.fromLTWH(
        lander.position.x,
        lander.position.y,
        lander.size.x,
        lander.size.y,
      );

      final hit = hazardManager!.checkLanderCollision(landerRect);

      if (hit) {
        // Shield protects from hazard collision
        if (hasShield) {
          hasShield = false; // Shield consumed
          _activePowerUps.removeWhere((p) => p.type == PowerUpType.shield);
          _showCoachMessage('🛡️ Shield Absorbed Impact!', 2.0);
          _triggerCameraShake(4.0); // Reduced shake
          return;
        }

        lastImpactSpeed = velocity.length; // total speed on hit
        _triggerCameraShake(8.0); // Strong shake on hazard hit
        _finalizeResult(
          title: "HIT HAZARD ❌",
          subtitle: "Collision detected",
          advice: "Avoid incoming debris. Stay mobile and don't hover under rocks.",
          awardScore: false,
          landedOnPad: false,
        );
        return; // stop running landing logic this frame
      }
    }

    // Landing collision calculations
    final double landerBottom = lander.position.y + lander.size.y;

    // pad collision surface (the top of the pad)
    final double padTopY = landingPad.position.y;
    final double padLeft = landingPad.position.x;
    final double padRight = landingPad.position.x + landingPad.size.x;
    final double landerCenterX = lander.position.x + lander.size.x / 2;

    final bool horizontallyOnPad =
        landerCenterX >= padLeft && landerCenterX <= padRight;

    // -------------------- COACHING TRIGGERS (pre-result logic) --------------------
    // Altitude above ground
    final double altitude = (groundY - lander.position.y).clamp(0, double.infinity);
    // High vertical speed warning (falling fast)
    final verticalSpeed = velocity.y;
    if (!gameEnded && verticalSpeed > 180) {
      showCoachMessage('AURORA: TOO FAST. FIRE THRUSTER.');
    }
    // Spinning too fast
    if (!gameEnded && angularVelocity.abs() > 1.2) {
      showCoachMessage('AURORA: STABILIZE ROTATION.');
    }
    // Low fuel
    if (!gameEnded && fuel < 20) {
      showCoachMessage('AURORA: FUEL CRITICAL. LAND NOW.');
    }
    // Good approach
    if (!gameEnded && altitude < 80 && horizontallyOnPad) {
      showCoachMessage('AURORA: NICE APPROACH. KEEP IT STEADY.');
    }

    // BLUE PAD (LANDING PAD) COLLISION CHECK - Solid from all sides
    // Check for collision with the landing pad from any direction
    final landerRect = Rect.fromLTWH(
      lander.position.x,
      lander.position.y,
      lander.size.x,
      lander.size.y,
    );
    final landingPadRect = Rect.fromLTWH(
      landingPad.position.x,
      landingPad.position.y,
      landingPad.size.x,
      landingPad.size.y,
    );

    // Check if lander is colliding with the pad
    if (!gameEnded && landerRect.overlaps(landingPadRect)) {
      // Determine which side of the pad the lander is hitting
      final landerCenterY = lander.position.y + lander.size.y / 2;
      final padCenterY = landingPad.position.y + landingPad.size.y / 2;

      // If hitting from above (landing on top)
      if (landerBottom >= padTopY && landerBottom <= padTopY + 15 && horizontallyOnPad) {
        // snap to sit exactly on top of the pad
        lander.position.y = padTopY - lander.size.y;

        // BLUE PAD WIN CONDITION - Check landing speed
        final impactSpeedValue = velocity.y.abs();
        lastImpactSpeed = impactSpeedValue;

        final isInvincible = practiceConfig?.invincibilityMode ?? false;
        if (impactSpeedValue < safeLandingSpeed || isInvincible) {
          // Safe landing on BLUE PAD = MISSION WIN!
          velocity.y = 0; // Stop vertical movement
          _triggerCameraShake(2.0); // Gentle shake on safe landing
          _spawnDustCloud(lander.position + Vector2(lander.size.x / 2, lander.size.y), impactSpeedValue / safeLandingSpeed);
          _finalizeResult(
            title: "MISSION SUCCESS ✅",
            subtitle: isInvincible && impactSpeedValue >= safeLandingSpeed
                ? "Blue pad reached! (invincibility enabled)"
                : "Blue pad reached!",
            advice: "Excellent! You reached the target pad.",
            awardScore: true,
            landedOnPad: true,
          );
        } else {
          // Too fast on BLUE PAD = CRASH (unless shield protects)
          if (hasShield) {
            hasShield = false; // Shield consumed
            _activePowerUps.removeWhere((p) => p.type == PowerUpType.shield);
            _showCoachMessage('🛡️ Shield Absorbed Impact!', 2.0);
            _triggerCameraShake(5.0); // Reduced shake
            _spawnDustCloud(lander.position + Vector2(lander.size.x / 2, lander.size.y), 0.5);
            // Continue with reduced speed
            velocity.y = 0;
            velocity.x *= 0.5;
          } else {
            _triggerCameraShake(10.0); // Strong shake on crash
            _spawnDustCloud(lander.position + Vector2(lander.size.x / 2, lander.size.y), 1.0);
            _finalizeResult(
              title: "CRASHED ❌",
              subtitle: "Hard impact on blue pad",
              advice: "Reduce vertical speed before touchdown.",
              awardScore: false,
              landedOnPad: true,
            );
          }
        }
        return;
      }
      // If hitting from below
      else if (lander.position.y < landingPad.position.y && landerCenterY < padCenterY) {
        // Prevent passing through from below
        lander.position.y = landingPad.position.y + landingPad.size.y;
        velocity.y = velocity.y.abs() * 0.3; // Bounce slightly downward
      }
      // If hitting from the sides
      else {
        // Prevent horizontal pass-through
        final landerCenterX = lander.position.x + lander.size.x / 2;
        final padCenterX = landingPad.position.x + landingPad.size.x / 2;

        if (landerCenterX < padCenterX) {
          // Hit from left side
          lander.position.x = landingPad.position.x - lander.size.x;
        } else {
          // Hit from right side
          lander.position.x = landingPad.position.x + landingPad.size.x;
        }
        velocity.x *= -0.3; // Small bounce effect
      }
      return;
    }

    // GREEN PAD (START PAD) COLLISION CHECK - Solid from all sides (stages 7+)
    // The start pad acts as a resting surface but doesn't trigger mission success
    if (startPad != null && !gameEnded) {
      final startPadRect = Rect.fromLTWH(
        startPad!.position.x,
        startPad!.position.y,
        startPad!.size.x,
        startPad!.size.y,
      );

      // Check if lander is colliding with the start pad
      if (landerRect.overlaps(startPadRect)) {
        final double startPadTopY = startPad!.position.y;
        final double startPadLeft = startPad!.position.x;
        final double startPadRight = startPad!.position.x + startPad!.size.x;
        final bool horizontallyOnStartPad =
            landerCenterX >= startPadLeft && landerCenterX <= startPadRight;

        final landerCenterY = lander.position.y + lander.size.y / 2;
        final padCenterY = startPad!.position.y + startPad!.size.y / 2;

        // If landing on top of the green pad
        if (landerBottom >= startPadTopY && landerBottom <= startPadTopY + 15 && horizontallyOnStartPad) {
          // Lander is on the start pad - snap to top and stop falling
          lander.position.y = startPadTopY - lander.size.y;
          velocity.y = 0; // Stop vertical movement
          velocity.x *= 0.95; // Apply slight friction

          // Don't end the mission - just let the lander rest here
          // Player can thrust to take off toward the blue target pad
          return; // Skip ground collision check
        }
        // If hitting from below
        else if (lander.position.y < startPad!.position.y && landerCenterY < padCenterY) {
          // Prevent passing through from below
          lander.position.y = startPad!.position.y + startPad!.size.y;
          velocity.y = velocity.y.abs() * 0.3; // Bounce slightly downward
        }
        // If hitting from the sides
        else {
          // Prevent horizontal pass-through
          final padCenterX = startPad!.position.x + startPad!.size.x / 2;

          if (landerCenterX < padCenterX) {
            // Hit from left side
            lander.position.x = startPad!.position.x - lander.size.x;
          } else {
            // Hit from right side
            lander.position.x = startPad!.position.x + startPad!.size.x;
          }
          velocity.x *= -0.3; // Small bounce effect
        }
        return;
      }
    }

    // GROUND LANDING CHECK
    if (!gameEnded && landerBottom >= groundY) {
      // snap to ground
      lander.position.y = groundY - lander.size.y;

      final impactSpeedValue = velocity.y.abs();
      lastImpactSpeed = impactSpeedValue;

      final isInvincible = practiceConfig?.invincibilityMode ?? false;
      if (impactSpeedValue < safeLandingSpeed || isInvincible) {
        // safe OFF PAD (or invincible)
        _triggerCameraShake(2.5); // Gentle shake on safe landing
        _spawnDustCloud(lander.position + Vector2(lander.size.x / 2, lander.size.y), impactSpeedValue / safeLandingSpeed);
        _finalizeResult(
          title: "LANDED OFF TARGET 🟡",
          subtitle: isInvincible && impactSpeedValue >= safeLandingSpeed
              ? "Safe but off-pad (invincibility enabled)"
              : "Safe but off-pad",
          advice: "Good recovery. Try to reach the cyan pad for full score.",
          awardScore: true,
          landedOnPad: false,
        );
      } else {
        // too fast OFF PAD
        // Shield protects from crash
        if (hasShield) {
          hasShield = false; // Shield consumed
          _activePowerUps.removeWhere((p) => p.type == PowerUpType.shield);
          _showCoachMessage('🛡️ Shield Absorbed Impact!', 2.0);
          _triggerCameraShake(5.0); // Reduced shake
          _spawnDustCloud(lander.position + Vector2(lander.size.x / 2, lander.size.y), 0.5);
          // Continue with reduced speed
          velocity.y = 0;
          velocity.x *= 0.5;
        } else {
          _triggerCameraShake(10.0); // Strong shake on crash
          _spawnDustCloud(lander.position + Vector2(lander.size.x / 2, lander.size.y), 1.0);
          _finalizeResult(
            title: "CRASHED ❌",
            subtitle: "Hard impact",
            advice: "Slow down earlier. Keep vertical speed under $safeLandingSpeed.",
            awardScore: false,
            landedOnPad: false,
          );
        }
      }
      return;
    }

    // Update HUD
    _updateHUD();

    // -------------------- AI CHALLENGE MODE --------------------
    if (aiChallengeMode && aiLander != null && aiController != null && !aiFinished) {
      final controller = aiController!;

      // Step AI logic with current world state
      controller.updateAI(
        dt: dt,
        landerPos: aiLander!.position.clone(),
        padPos: landingPad.position.clone(),
        gravity: mission.gravity,
      );

      // Apply AI orientation to its component
      aiLander!.angle = controller.rotationAngle;

      // Apply movement
      aiLander!.position += controller.velocity * dt;
      
      // Toggle AI thruster based on thrust condition (AI thrusts when falling fast and has fuel)
      final aiBurning = controller.velocity.y > 120 && controller.fuel > 0;
      _aiThruster?.setActive(aiBurning && !missionFinished);

      // Collisions with hazards for AI
      if (mission.hazardsEnabled && hazardManager != null && !controller.hasCrashed && !controller.hasLanded) {
        final aiRect = Rect.fromLTWH(
          aiLander!.position.x,
          aiLander!.position.y,
          aiLander!.size.x,
          aiLander!.size.y,
        );
        final aiHit = hazardManager!.checkLanderCollision(aiRect);
        if (aiHit) {
          controller.hasCrashed = true;
          aiCrashed = true;
          aiFinished = true;
          _evaluateBattle();
        }
      }

      // Landing checks for AI (replicate player logic without affecting gameEnded)
      if (!controller.hasCrashed && !controller.hasLanded) {
        final double groundYLocal = size.y - uiControlHeight - groundHeight;
        final double aiBottom = aiLander!.position.y + aiLander!.size.y;
        final double padTopY = landingPad.position.y;
        final double padLeft = landingPad.position.x;
        final double padRight = landingPad.position.x + landingPad.size.x;
        final double aiCenterX = aiLander!.position.x + aiLander!.size.x / 2;
        final bool onPadHoriz = aiCenterX >= padLeft && aiCenterX <= padRight;

        // PAD LANDING
        if (onPadHoriz && aiBottom >= padTopY && aiBottom <= padTopY + 10) {
          aiLander!.position.y = padTopY - aiLander!.size.y;
          final impactSpeedValue = controller.velocity.y.abs();
          if (impactSpeedValue < safeLandingSpeed) {
            controller.hasLanded = true;
            aiLandedSafe = true;
          } else {
            controller.hasCrashed = true;
            aiCrashed = true;
          }
          aiFinished = true;
          _evaluateBattle();
        }

        // GROUND LANDING
        if (!aiFinished && aiBottom >= groundYLocal) {
          aiLander!.position.y = groundYLocal - aiLander!.size.y;
          final impactSpeedValue = controller.velocity.y.abs();
          if (impactSpeedValue < safeLandingSpeed) {
            controller.hasLanded = true;
            aiLandedSafe = true;
          } else {
            controller.hasCrashed = true;
            aiCrashed = true;
          }
          aiFinished = true;
          _evaluateBattle();
        }
      }
    }

    // Notify Flutter UI after all state changes in this tick
    if (onStateChanged != null) {
      onStateChanged!();
    }
  }

  @override
  void render(Canvas canvas) {
    // Apply camera shake
    canvas.save();
    canvas.translate(_cameraShakeOffset.x, _cameraShakeOffset.y);

    // 1. draw mission-specific background
    _renderMissionBackground(canvas);

    // draw landingPad, lander, hazards, etc.
    super.render(canvas);

    // Draw hazards after everything else
    hazardManager?.renderAll(canvas);

    // Draw enhanced wind streaks for wind missions
    if (mission.windX != 0 || (isDemoPlaying && currentWindX != 0)) {
      final windStrength = currentWindX.abs();
      final windDir = currentWindX > 0 ? 1.0 : -1.0;
      final t = elapsedTime;
      
      // Multiple layers of wind particles for depth - centered on screen
      // Layer 1: Subtle background streaks
      final bgStreakPaint = Paint()
        ..color = const Color(0xFF00E0FF).withOpacity(0.06)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      
      for (int i = 0; i < 10; i++) {
        final yBase = (i * 50.0 + (t * 25.0)) % groundY;
        final xStart = (i * size.x / 10.0 + (t * windStrength * 0.4 * windDir)) % size.x;
        canvas.drawLine(
          Offset(xStart, yBase),
          Offset(xStart + (30.0 * windDir), yBase + 4),
          bgStreakPaint,
        );
      }
      
      // Layer 2: Medium intensity flowing lines - full screen coverage
      final midStreakPaint = Paint()
        ..color = const Color(0xFF00E0FF).withOpacity(0.14)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      
      for (int i = 0; i < 7; i++) {
        final yBase = (i * 70.0 + (t * 60.0)) % groundY;
        final xStart = (i * size.x / 7.0 + (t * windStrength * 0.7 * windDir)) % size.x;
        canvas.drawLine(
          Offset(xStart, yBase),
          Offset(xStart + (50.0 * windDir), yBase - 6),
          midStreakPaint,
        );
      }
      
      // Layer 3: Strong foreground streaks
      final fgStreakPaint = Paint()
        ..color = const Color(0xFF00E0FF).withOpacity(0.22)
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      
      for (int i = 0; i < 5; i++) {
        final yBase = (i * 100.0 + (t * 90.0)) % groundY;
        final xStart = (i * size.x / 5.0 + (t * windStrength * 1.2 * windDir)) % size.x;
        
        // Draw dash-like streaks
        final dashLength = 60.0;
        canvas.drawLine(
          Offset(xStart, yBase),
          Offset(xStart + (dashLength * windDir), yBase - 10),
          fgStreakPaint,
        );
      }
    }

    // 2. NIGHT OVERLAY
    if (isNight) {
      // 2a. faint global dark layer (less aggressive than before)
      canvas.saveLayer(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint(),
      );

      // fill with semi-transparent black
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = Colors.black.withOpacity(0.6), // was 0.85 = too dark
      );

      // 2b. spotlight cutout around the lander
      final spotlightRadius = 160.0; // bigger radius than before
      final landerCenter = Offset(
        lander.position.x + lander.size.x / 2,
        lander.position.y + lander.size.y / 2,
      );

      final spotlightPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.9),
          ],
          stops: const [0.0, 1.0],
        ).createShader(
          Rect.fromCircle(center: landerCenter, radius: spotlightRadius),
        )
        ..blendMode = BlendMode.dstOut;

      canvas.drawCircle(
        landerCenter,
        spotlightRadius,
        spotlightPaint,
      );

      canvas.restore();

      // 2c. faint horizon line so player knows where the floor is
      final horizonPaint = Paint()
        ..color = const Color(0xFF00E0FF).withOpacity(0.15);
      canvas.drawRect(
        Rect.fromLTWH(
          0,
          groundY - 2,
          size.x,
          2,
        ),
        horizonPaint,
      );
    }

    // Restore canvas after camera shake
    canvas.restore();
  }

  void _updateHUD() {
    final rawAltitude = (groundY - lander.position.y).clamp(0, double.infinity);
    final rawVSpeed = velocity.y;

    // Smooth the displayed values a bit
    const smoothing = 10.0; // higher = smoother/slower
    _displayAltitude += (rawAltitude - _displayAltitude) / smoothing;
    _displayVSpeed += (rawVSpeed - _displayVSpeed) / smoothing;

    final nightNote = mission.nightMode ? '\nVIS LOW' : '';

    // Enhanced HUD for AI challenge mode
    if (aiChallengeMode) {
      final aiAltitude = aiLander != null 
          ? (groundY - aiLander!.position.y).clamp(0, double.infinity) 
          : 0.0;
      final aiStatus = aiFinished 
          ? (aiLandedSafe ? '✓ SAFE' : '✗ CRASH')
          : 'ACTIVE';
      
      hudText.text =
          '━━ YOU ━━\n'
          'ALT   ${_displayAltitude.toStringAsFixed(1)}\n'
          'VSPD  ${_displayVSpeed.toStringAsFixed(1)}\n'
          'FUEL  ${fuel.toStringAsFixed(0)}%\n'
          '\n━━ AI ━━\n'
          'ALT   ${aiAltitude.toStringAsFixed(1)}\n'
          'STAT  $aiStatus'
          '$nightNote';
    } else {
    hudText.text =
        'ALT   ${_displayAltitude.toStringAsFixed(1)}\n'
        'VSPD  ${_displayVSpeed.toStringAsFixed(1)}\n'
        'FUEL  ${fuel.toStringAsFixed(0)}%\n'
        'SCORE $score'
        '$nightNote';
    }
  }

  // ========== POWER-UP SYSTEM ==========

  /// Handle power-up collection
  void _handlePowerUpCollect(PowerUpType type) {
    final config = PowerUpConfig.getConfig(type);

    switch (type) {
      case PowerUpType.fuelCanister:
        // Instant fuel restore
        fuel = (fuel + config.effectValue).clamp(0, 100);
        _showCoachMessage('⛽ +${config.effectValue.toInt()}% Fuel!', 2.0);
        break;

      case PowerUpType.shield:
        // Activate shield for duration
        hasShield = true;
        _activePowerUps.add(ActivePowerUp(
          type: type,
          timeRemaining: config.effectDuration,
        ));
        _showCoachMessage('🛡️ Shield Active!', 2.0);
        break;

      case PowerUpType.scoreMultiplier:
        // Activate score multiplier
        scoreMultiplier = config.effectValue;
        _activePowerUps.add(ActivePowerUp(
          type: type,
          timeRemaining: config.effectDuration,
        ));
        _showCoachMessage('✨ 2x Score Multiplier!', 2.0);
        break;

      case PowerUpType.slowMotion:
        // Activate slow motion
        gameSpeedMultiplier = config.effectValue;
        _activePowerUps.add(ActivePowerUp(
          type: type,
          timeRemaining: config.effectDuration,
        ));
        _showCoachMessage('⏱️ Slow Motion!', 2.0);
        break;
    }

    // Add score bonus
    score += (config.scoreBonus * scoreMultiplier).toInt();

    // Track challenge progress
    ChallengeManager.incrementProgress(ChallengeObjective.collectXPowerUps);

    // Track shield usage specifically
    if (type == PowerUpType.shield) {
      ChallengeManager.incrementProgress(ChallengeObjective.useShield);
    }
  }

  /// Update active power-ups
  void _updatePowerUps(double dt) {
    final expired = <ActivePowerUp>[];

    for (var i = 0; i < _activePowerUps.length; i++) {
      final powerUp = _activePowerUps[i];
      final updated = powerUp.copyWith(
        timeRemaining: powerUp.timeRemaining - dt,
      );

      if (updated.isExpired) {
        expired.add(updated);
        // Deactivate effect
        switch (powerUp.type) {
          case PowerUpType.shield:
            hasShield = false;
            _showCoachMessage('Shield Expired', 1.5);
            break;
          case PowerUpType.scoreMultiplier:
            scoreMultiplier = 1.0;
            _showCoachMessage('Multiplier Expired', 1.5);
            break;
          case PowerUpType.slowMotion:
            gameSpeedMultiplier = 1.0;
            _showCoachMessage('Slow Motion Expired', 1.5);
            break;
          case PowerUpType.fuelCanister:
            // Instant effect, no expiration
            break;
        }
      } else {
        _activePowerUps[i] = updated;
      }
    }

    // Remove expired power-ups
    _activePowerUps.removeWhere((p) => expired.contains(p));
  }

  void _showCoachMessage(String message, double duration) {
    coachMessage = message;
    _coachTimer = duration;
  }

  void resetMission() {
    // physics
    velocity = Vector2.zero();
    angularVelocity = 0;
    rotationAngle = 0;
    lander.angle = 0;

    // respawn position (use custom or default)
    final double resetX = mission.startX != null
        ? (size.x * mission.startX!) - 20
        : size.x / 2 - 20;

    // For stages with start pad (7+), spawn lander ON TOP of the pad
    final double resetY;
    if (mission.startX != null && mission.startY != null) {
      // Lander should spawn on top of start pad, not inside it
      final double startPadY = size.y * mission.startY!;
      resetY = startPadY - 40; // 40 is lander height
    } else {
      resetY = 100; // Default spawn height
    }
    lander.position = Vector2(resetX, resetY);

    // refuel from mission config
    fuel = mission.startingFuel;
    
    // reset HUD display smoothing
    _displayAltitude = 0;
    _displayVSpeed = 0;

    // reset wind state
    currentWindX = mission.windX;
    _windTargetX = mission.windX;
    _windTimer = 0.0;
    elapsedTime = 0.0;

    // reset hazards if present
    hazardManager?.reset();
    
    // turn off thrusters
    _playerThruster?.setActive(false);
    _aiThruster?.setActive(false);

    // clear end state
    gameEnded = false;
    missionFinished = false;
    landingResult = null;
    playerFinished = false;
    playerLandedSafe = false;
    playerCrashed = false;
    battleFinished = false;
    battleResultTitle = '';
    battleResultDetail = '';
    aiFinished = false;
    aiLandedSafe = false;
    aiCrashed = false;
    
    // Reset progression tracking
    lastMissionPerformance = null;
    lastEarnedMedal = null;
    if (aiChallengeMode) {
      if (aiController != null) {
        aiController!.hasCrashed = false;
        aiController!.hasLanded = false;
        aiController!.velocity = Vector2.zero();
        aiController!.rotationAngle = 0.0;
        aiController!.angularVelocity = 0.0;
        aiController!.fuel = mission.startingFuel;
      }
      // respawn AI near player spawn
      if (aiLander != null) {
        aiLander!.position = Vector2(size.x / 2 - 80, 90);
      }
    }
    
    // clear summary info
    resultTitleOverride = null;
    lastImpactSpeedText = "";
    lastFuelRemainingText = "";
    lastAdviceText = "";
    impactSpeed = 0;
    _finalSubtitle = '';
    _finalAdvice = '';
    _finalImpactSpeed = 0.0;
    _finalFuelAtEnd = 0.0;
    lastImpactSpeed = 0.0;
    
    // reset demo state
    stopDemo();
    _thrustCurrent = 0.0;
    inputEnabled = true;

    // tell Flutter UI
    onMissionReset?.call();
  }
  
  void startDemo(int stage) {
    isDemoPlaying = true;

    // Stage-specific demo settings
    if (stage == 4) {
      // Stage 4: Hazard Dodge - Show hazards but increase spawn rate
      if (hazardManager != null) {
        hazardManager!.enabled = true;
        hazardManager!.demoMode = true; // Will increase spawn rate
        hazardManager!.reset(); // Clear existing hazards and restart spawning
      }
    }
    // Note: Hazards remain visible during demos for all stages (no longer hidden)
    // This prevents the flashing/disappearing bug

    // Stage 5: Wind Drift Compensation - Keep wind enabled to show animation
    if (stage == 5) {
      // Keep wind active for visual effect
      currentWindX = mission.windX;
      _windTargetX = mission.windX;
    } else if (kDemoMuteWind) {
      currentWindX = 0.0;
      _windTargetX = 0.0;
    }

    // disable player input while demo plays
    inputEnabled = false;

    // Reset lander to starting position (use custom or default)
    final double demoResetX = mission.startX != null
        ? (size.x * mission.startX!) - 20
        : size.x / 2 - 20;
    final double demoResetY = mission.startY != null
        ? size.y * mission.startY!
        : 100;
    lander.position = Vector2(demoResetX, demoResetY);
    lander.angle = 0;
    velocity = Vector2.zero();
    angularVelocity = 0;

    // Set fuel based on stage - all demos start at 100% except stage 3
    if (stage == 3) {
      fuel = 35.0; // Stage 3: Low Fuel Survival (starts at 35%)
    } else {
      fuel = 100.0; // All other stages start at full fuel
    }

    // Spawn the runner with position adjustment for screen center
    _demo?.removeFromParent();
    _demo = DemoRunner(
      stage: stage,
      setPosition: (p) {
        // Adjust x position to be centered on pad (game size aware)
        final adjustedX = size.x / 2 - lander.size.x / 2;
        lander.position = Vector2(adjustedX, p.y);
      },
      setAngle: (a) => lander.angle = a,
      setFlameVisible: (show) => _playerThruster?.setActive(show),
      onFinished: () {
        stopDemo();
      },
    );
    
    // Set fuel check callback and priority
    _demo!.checkFuelAvailable = () => fuel > 0;
    _demo!.priority = 100000; // update late
    
    add(_demo!);
  }

  void stopDemo() {
    isDemoPlaying = false;
    inputEnabled = true;
    _playerThruster?.setActive(false);
    
    // restore hazards/wind
    if (hazardManager != null) {
      hazardManager!.enabled = mission.hazardsEnabled;
      hazardManager!.demoMode = false; // Reset demo mode
    }
    if (kDemoMuteWind) {
      currentWindX = mission.windX;
      _windTargetX = mission.windX;
    }
    
    _demo?.removeFromParent();
    _demo = null;
  }
  
  void _showSummary() {
    // This method is kept for future use if needed, but UI rendering is now in Flutter
  }

  void _finalizeResult({
    required String title,
    required String subtitle,
    required String advice,
    required bool awardScore,
    required bool landedOnPad,
  }) {
    // award points only if allowed and only if it was a "safe" landing
    if (awardScore) {
      if (landedOnPad) {
        score += 10;
      } else {
        score += 4;
      }

      // Fuel efficiency bonus
      if (mission.fuelEfficiencyBonus && fuel > 0) {
        final fuelBonus = (fuel * 5).toInt(); // 5 points per 1% fuel remaining
        score += (fuelBonus * scoreMultiplier).toInt();
        _showCoachMessage('Fuel Efficiency Bonus: +$fuelBonus!', 2.5);
      }

      // Rescue mission completion check
      if (rescueManager != null && !allAstronautsRescued) {
        subtitle = '$subtitle (${rescueManager!.rescuedCount}/${rescueManager!.totalAstronauts} rescued)';
        advice = 'Rescue all astronauts for full score!';
      }
    }

    // Lock game
    gameEnded = true;
    missionFinished = true;
    playerFinished = true;
    // Map player outcome flags for AI battle
    final titleNow = title;
    playerLandedSafe = (titleNow == "LANDED SAFE ✅" || titleNow == "LANDED OFF TARGET 🟡");
    playerCrashed = (titleNow == "CRASHED ❌" || titleNow == "HIT HAZARD ❌");

    // Play sound effects and haptics based on outcome
    if (!isDemoPlaying) {
      try {
        if (titleNow == "HIT HAZARD ❌") {
          SFXService().onHazardHit();
        } else if (playerCrashed) {
          SFXService().onCrash();
        } else if (playerLandedSafe) {
          SFXService().onLanding();
        }
      } catch (e) {
        print('⚠️ Error playing sound effect: $e');
      }
    }

    // Freeze motion
    velocity = Vector2.zero();
    angularVelocity = 0;

    // Turn off thrusters
    _playerThruster?.setActive(false);

    // Record progression (only in non-AI mode and non-demo mode)
    if (!aiChallengeMode && !isDemoPlaying) {
      final performance = MissionPerformance(
        landingSpeed: lastImpactSpeed,
        fuelRemaining: fuel,
        timeSeconds: elapsedTime,
        crashed: playerCrashed,
      );

      // Store the performance for later display
      lastMissionPerformance = performance;
      
      // Calculate and store the medal
      lastEarnedMedal = performance.getMedal(
        maxSpeed: mission.maxLandingSpeed,
        maxTime: mission.maxTimeSeconds,
      );
      
      // Debug logging
      print('🎮 PROGRESSION: Stage ${mission.stage} - ${playerCrashed ? "CRASHED" : "LANDED"}');
      print('   Landing Speed: ${lastImpactSpeed.toStringAsFixed(1)} (max: ${mission.maxLandingSpeed})');
      print('   Fuel: ${fuel.toStringAsFixed(1)}% (of 100)');
      print('   Time: ${elapsedTime.toStringAsFixed(1)}s (max: ${mission.maxTimeSeconds})');
      print('   Score: ${performance.calculateScore(maxSpeed: mission.maxLandingSpeed, maxTime: mission.maxTimeSeconds).toStringAsFixed(1)}');
      print('   Medal: ${lastEarnedMedal?.displayName ?? "NONE"} ${lastEarnedMedal?.emoji ?? ""}');
      
      // Record to progression store (async, fire and forget)
      ProgressionStore.recordMissionAttempt(
        stage: mission.stage,
        performance: performance,
        maxSpeed: mission.maxLandingSpeed,
        maxTime: mission.maxTimeSeconds,
      );

      // Track challenge progress
      if (playerLandedSafe) {
        // Track successful landing
        ChallengeManager.incrementProgress(ChallengeObjective.landXTimes);

        // Track score milestone
        ChallengeManager.incrementProgress(ChallengeObjective.scoreXPoints, amount: score);

        // Track speed completion
        if (elapsedTime < 10) {
          ChallengeManager.incrementProgress(ChallengeObjective.completeInXSeconds);
        }

        // Track fuel efficiency
        if (fuel >= 80) {
          ChallengeManager.incrementProgress(ChallengeObjective.saveXFuel);
        }

        // Track perfect landings
        if (lastEarnedMedal == Medal.gold) {
          ChallengeManager.incrementProgress(ChallengeObjective.perfectLandings);
        }

        // Track time trial wins
        if (mission.timeTrialMode && ghostLander != null) {
          // Player won if they finished (ghost might still be flying)
          ChallengeManager.incrementProgress(ChallengeObjective.winTimeTrials);
        }
      }

      // Stop flight recorder if active
      if (flightRecorder != null && flightRecorder!.isRecording) {
        flightRecorder!.stopRecording(
          successful: playerLandedSafe,
          finalScore: score.toDouble(),
        );

        // Save recording to replay library
        final recording = flightRecorder!.getRecording();
        if (recording != null) {
          ProgressionStore.saveReplay(recording);
        }
      }
    }
    _aiThruster?.setActive(false);

    // Store result fields for the overlay getters
    resultTitleOverride = title;
    _finalSubtitle = subtitle;
    _finalAdvice = advice;
    _finalImpactSpeed = lastImpactSpeed;     // make sure lastImpactSpeed is set before calling this
    _finalFuelAtEnd = fuel;

    // Build summary text for compatibility with existing getters
    lastImpactSpeedText = "${_finalImpactSpeed.toStringAsFixed(1)} m/s";
    lastFuelRemainingText = "${_finalFuelAtEnd.toStringAsFixed(0)}%";
    lastAdviceText = advice;

    onMissionEnd?.call();
    _evaluateBattle();

    // Final AURORA debrief message
    if (title == 'LANDED SAFE ✅' || title == 'LANDED OFF TARGET 🟡') {
      showCoachMessage('AURORA: TOUCHDOWN CONFIRMED. WELL DONE.', durationSeconds: 4.0);
    } else if (title == 'CRASHED ❌' || title == 'HIT HAZARD ❌') {
      showCoachMessage('AURORA: IMPACT FAILURE. YOU MUST SLOW BEFORE CONTACT.', durationSeconds: 4.0);
    }
  }

  void _evaluateBattle() {
    if (!aiChallengeMode) return;
    if (battleFinished) return;

    if (playerFinished && aiFinished) {
      // both done -> decide winner
      if (playerLandedSafe && !aiLandedSafe) {
        battleResultTitle = 'YOU WIN';
        battleResultDetail = 'You landed safe. AURORA_AI failed.';
      } else if (!playerLandedSafe && aiLandedSafe) {
        battleResultTitle = 'AURORA_AI WINS';
        battleResultDetail = 'AURORA_AI landed safe. You crashed.';
      } else if (playerLandedSafe && aiLandedSafe) {
        battleResultTitle = 'DRAW';
        battleResultDetail = 'Both landed safely.';
      } else {
        battleResultTitle = 'DRAW';
        battleResultDetail = 'Both crashed. Nobody qualified.';
      }
      battleFinished = true;
    } else if (playerFinished && !aiFinished) {
      // player finished first
      if (playerLandedSafe) {
        battleResultTitle = 'YOU WIN';
        battleResultDetail = 'You landed safely before AURORA_AI could finish.';
        battleFinished = true;
      } else if (playerCrashed) {
        // Player crashed before AI finished → declare AI the winner immediately
        battleResultTitle = 'AURORA_AI WINS';
        battleResultDetail = 'You crashed before landing.';
        battleFinished = true;

        // Override mission summary to reflect AI victory state for consistency
        resultTitleOverride = 'AURORA_AI WINS';
        _finalSubtitle = 'CRASHED';
        _finalAdvice = 'Keep descent under control before final burn.';
      }
    } else if (aiFinished && !playerFinished) {
      // ai finished first
      if (aiLandedSafe) {
        battleResultTitle = 'AURORA_AI WINS';
        battleResultDetail = 'AURORA_AI achieved safe landing before you.';
        battleFinished = true;
      } else if (aiCrashed) {
        // can't decide yet, wait for player to finish
      }
    }
  }

  // Getters for Flutter UI to read mission result state
  String get resultTitle => resultTitleOverride ?? "";

  String get resultSubtitle => _finalSubtitle;

  String get resultStats {
    return "Impact Speed: $lastImpactSpeedText\nFuel Remaining: $lastFuelRemainingText";
  }

  String get resultAdvice => lastAdviceText;

  // ==================== BACKGROUND RENDERING ====================

  void _renderMissionBackground(Canvas canvas) {
    // Determine background theme based on stage
    if (mission.stage <= 3) {
      _renderBasicSpaceBackground(canvas);
    } else if (mission.stage <= 6) {
      _renderMoonbaseBackground(canvas);
    } else if (mission.stage <= 10) {
      _renderMarsColonyBackground(canvas);
    } else {
      _renderDeepSpaceStationBackground(canvas);
    }
  }

  void _renderBasicSpaceBackground(Canvas canvas) {
    // Dark blue-black space
    final bgPaint = Paint()..color = const Color(0xFF000010);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    // Initialize and render stars
    if (!_starsInitialized) _initializeStars();
    _renderStarfield(canvas);

    // Subtle glow at top
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1A1F2A).withOpacity(0.5),
          const Color(0xFF000010).withOpacity(0.0),
        ],
        stops: const [0.0, 0.8],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y * 0.6));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y * 0.6), glowPaint);

    // Ground strip - gray rock
    final groundPaint = Paint()..color = const Color(0xFF2B2B33);
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.x, groundHeight), groundPaint);
  }

  void _renderMoonbaseBackground(Canvas canvas) {
    // Slightly brighter, more structures
    final bgPaint = Paint()..color = const Color(0xFF0A0F1A);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    if (!_starsInitialized) _initializeStars();
    _renderStarfield(canvas);

    // Cyan-tinted glow (moonbase atmosphere)
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1A2F3A).withOpacity(0.6),
          const Color(0xFF0A0F1A).withOpacity(0.0),
        ],
        stops: const [0.0, 0.8],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y * 0.6));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y * 0.6), glowPaint);

    // Draw moonbase structures in background
    _renderMoonbaseStructures(canvas);

    // Ground - lighter gray with metal panels
    final groundPaint = Paint()..color = const Color(0xFF3A3A42);
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.x, groundHeight), groundPaint);

    // Panel lines on ground
    final panelPaint = Paint()
      ..color = const Color(0xFF2A2A32)
      ..strokeWidth = 2;
    for (double x = 0; x < size.x; x += 50) {
      canvas.drawLine(
        Offset(x, groundY),
        Offset(x, groundY + groundHeight),
        panelPaint,
      );
    }
  }

  void _renderMarsColonyBackground(Canvas canvas) {
    // Reddish Mars atmosphere
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        const ui.Offset(0, 0),
        ui.Offset(0, size.y),
        const [
          Color(0xFF1A0808), // Dark red-black top
          Color(0xFF2A1010), // Slightly lighter bottom
        ],
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    if (!_starsInitialized) _initializeStars();
    _renderStarfield(canvas);

    // Warm reddish glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF3A1A1A).withOpacity(0.7),
          const Color(0xFF1A0808).withOpacity(0.0),
        ],
        stops: const [0.0, 0.8],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y * 0.6));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y * 0.6), glowPaint);

    // Draw distant Mars mountains
    _renderMarsianTerrain(canvas);

    // Ground - red Martian soil
    final groundPaint = Paint()
      ..shader = ui.Gradient.linear(
        ui.Offset(0, groundY),
        ui.Offset(0, groundY + groundHeight),
        const [
          Color(0xFF8B4513), // Sandy brown
          Color(0xFF6B3413), // Darker rust
        ],
      );
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.x, groundHeight), groundPaint);
  }

  void _renderDeepSpaceStationBackground(Canvas canvas) {
    // Very dark, deep space
    final bgPaint = Paint()..color = const Color(0xFF000005);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    if (!_starsInitialized) _initializeStars();
    _renderStarfield(canvas);

    // Purple nebula glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF2A1A3A).withOpacity(0.5),
          const Color(0xFF000005).withOpacity(0.0),
        ],
        stops: const [0.0, 0.8],
      ).createShader(Rect.fromLTWH(size.x * 0.7, size.y * 0.2, size.x * 0.8, size.y * 0.8));
    canvas.drawCircle(
      Offset(size.x * 0.7, size.y * 0.2),
      size.x * 0.5,
      glowPaint,
    );

    // Draw space station structure in background
    _renderSpaceStationStructures(canvas);

    // Ground - metallic space station platform
    final groundPaint = Paint()
      ..shader = ui.Gradient.linear(
        ui.Offset(0, groundY),
        ui.Offset(0, groundY + groundHeight),
        const [
          Color(0xFF4A4A5A), // Metallic gray
          Color(0xFF2A2A3A), // Darker
        ],
      );
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.x, groundHeight), groundPaint);

    // Tech grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFF00E0FF).withOpacity(0.3)
      ..strokeWidth = 1;
    for (double x = 0; x < size.x; x += 30) {
      canvas.drawLine(
        Offset(x, groundY),
        Offset(x, groundY + groundHeight),
        gridPaint,
      );
    }
  }

  void _renderMoonbaseStructures(Canvas canvas) {
    // Draw simple rectangular structures in the background
    final structurePaint = Paint()..color = const Color(0xFF2A3540).withOpacity(0.6);

    // Left structure
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.1, groundY - 60, 40, 60),
      structurePaint,
    );

    // Right structure
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.75, groundY - 80, 50, 80),
      structurePaint,
    );

    // Add antenna lights
    final lightPaint = Paint()..color = const Color(0xFF00E0FF);
    canvas.drawCircle(Offset(size.x * 0.1 + 20, groundY - 65), 2, lightPaint);
    canvas.drawCircle(Offset(size.x * 0.75 + 25, groundY - 85), 2, lightPaint);
  }

  void _renderMarsianTerrain(Canvas canvas) {
    // Draw distant mountains/hills
    final mountainPaint = Paint()..color = const Color(0xFF5A2A1A).withOpacity(0.4);

    final path = Path();
    path.moveTo(0, groundY);
    path.lineTo(size.x * 0.2, groundY - 40);
    path.lineTo(size.x * 0.4, groundY - 80);
    path.lineTo(size.x * 0.6, groundY - 50);
    path.lineTo(size.x * 0.8, groundY - 100);
    path.lineTo(size.x, groundY - 60);
    path.lineTo(size.x, groundY);
    path.close();

    canvas.drawPath(path, mountainPaint);
  }

  void _renderSpaceStationStructures(Canvas canvas) {
    // Draw space station beams and structures
    final beamPaint = Paint()
      ..color = const Color(0xFF3A4A5A).withOpacity(0.5)
      ..strokeWidth = 3;

    // Vertical beams
    canvas.drawLine(
      Offset(size.x * 0.2, 0),
      Offset(size.x * 0.2, groundY),
      beamPaint,
    );
    canvas.drawLine(
      Offset(size.x * 0.8, 0),
      Offset(size.x * 0.8, groundY),
      beamPaint,
    );

    // Horizontal beam
    canvas.drawLine(
      Offset(0, groundY - 100),
      Offset(size.x, groundY - 100),
      beamPaint,
    );

    // Add glowing nodes
    final nodePaint = Paint()
      ..color = const Color(0xFF00E0FF)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3);
    canvas.drawCircle(Offset(size.x * 0.2, groundY - 100), 3, nodePaint);
    canvas.drawCircle(Offset(size.x * 0.8, groundY - 100), 3, nodePaint);
  }

  // ==================== STARFIELD BACKGROUND ====================

  void _initializeStars() {
    final random = math.Random(42); // Fixed seed for consistent starfield
    _stars.clear();
    
    // Create 200 stars with random positions and properties
    for (int i = 0; i < 200; i++) {
      _stars.add(_GameStar(
        x: random.nextDouble() * size.x,
        y: random.nextDouble() * size.y,
        brightness: 0.3 + random.nextDouble() * 0.7, // 0.3 to 1.0
        size: 0.5 + random.nextDouble() * 1.5, // 0.5 to 2.0
        twinkleSpeed: 0.5 + random.nextDouble() * 2.0, // 0.5 to 2.5
        twinklePhase: random.nextDouble() * math.pi * 2,
      ));
    }
    
    _starsInitialized = true;
  }
  
  void _renderStarfield(Canvas canvas) {
    // Draw distant nebula clouds first (background)
    _renderNebulaClouds(canvas);
    
    // Update and render shooting star
    _updateShootingStar();
    if (_shootingStar != null && _shootingStar!.isActive) {
      _renderShootingStar(canvas, _shootingStar!);
    }
    
    // Then draw stars on top
    final starPaint = Paint()..style = PaintingStyle.fill;
    
    for (final star in _stars) {
      // Calculate twinkling brightness
      final twinkle = (math.sin(elapsedTime * star.twinkleSpeed + star.twinklePhase) + 1.0) / 2.0;
      final alpha = (star.brightness * twinkle * 255).toInt().clamp(0, 255);
      
      starPaint.color = Color.fromARGB(alpha, 255, 255, 255);
      
      // Draw star as a small circle
      canvas.drawCircle(
        Offset(star.x, star.y),
        star.size,
        starPaint,
      );
    }
  }
  
  void _updateShootingStar() {
    // Spawn new shooting star occasionally
    if (elapsedTime >= _nextShootingStarTime && (_shootingStar == null || !_shootingStar!.isActive)) {
      final random = math.Random();
      _shootingStar = _ShootingStar(
        startX: size.x * (0.3 + random.nextDouble() * 0.4),
        startY: size.y * (0.1 + random.nextDouble() * 0.3),
        angle: math.pi / 4 + random.nextDouble() * math.pi / 6, // Downward diagonal
        speed: 150.0 + random.nextDouble() * 100.0,
        length: 30.0 + random.nextDouble() * 20.0,
        birthTime: elapsedTime,
      );
      // Next shooting star in 8-15 seconds
      _nextShootingStarTime = elapsedTime + 8.0 + random.nextDouble() * 7.0;
    }
  }
  
  void _renderShootingStar(Canvas canvas, _ShootingStar star) {
    final age = elapsedTime - star.birthTime;
    if (age > star.lifetime) {
      star.isActive = false;
      return;
    }
    
    // Current position based on velocity
    final currentX = star.startX + math.cos(star.angle) * star.speed * age;
    final currentY = star.startY + math.sin(star.angle) * star.speed * age;
    
    // Fade in and out
    final fadeIn = (age / 0.2).clamp(0.0, 1.0);
    final fadeOut = ((star.lifetime - age) / 0.3).clamp(0.0, 1.0);
    final alpha = (fadeIn * fadeOut * 200).toInt().clamp(0, 255);
    
    // Draw streak with gradient
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(currentX, currentY),
        Offset(
          currentX - math.cos(star.angle) * star.length,
          currentY - math.sin(star.angle) * star.length,
        ),
        [
          Color.fromARGB(alpha, 255, 255, 255),
          Color.fromARGB(0, 255, 255, 255),
        ],
      )
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(
      Offset(currentX, currentY),
      Offset(
        currentX - math.cos(star.angle) * star.length,
        currentY - math.sin(star.angle) * star.length,
      ),
      paint,
    );
  }
  
  void _renderNebulaClouds(Canvas canvas) {
    // Distant purple nebula (top-right)
    final nebulaPaint1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF663399).withOpacity(0.15),
          const Color(0xFF443366).withOpacity(0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(size.x * 0.75, size.y * 0.15),
        radius: size.x * 0.4,
      ));
    
    canvas.drawCircle(
      Offset(size.x * 0.75, size.y * 0.15),
      size.x * 0.4,
      nebulaPaint1,
    );
    
    // Distant cyan nebula (left side)
    final nebulaPaint2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF00E0FF).withOpacity(0.10),
          const Color(0xFF0088CC).withOpacity(0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(size.x * 0.15, size.y * 0.4),
        radius: size.x * 0.35,
      ));
    
    canvas.drawCircle(
      Offset(size.x * 0.15, size.y * 0.4),
      size.x * 0.35,
      nebulaPaint2,
    );
    
    // Add a distant planet silhouette (very subtle)
    final planetPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF4A4A5A).withOpacity(0.4),
          const Color(0xFF2A2A3A).withOpacity(0.2),
          Colors.transparent,
        ],
        stops: const [0.0, 0.7, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(size.x * 0.85, size.y * 0.6),
        radius: size.x * 0.12,
      ));
    
    canvas.drawCircle(
      Offset(size.x * 0.85, size.y * 0.6),
      size.x * 0.12,
      planetPaint,
    );
  }

  // NOTE: onTapDown method is not available in Flame 1.33.0
  // Tap-to-retry is handled in the Flutter UI layer (game_screen.dart)
  // by wrapping GameWidget with GestureDetector and calling game.resetMission()
}

// ==================== STAR DATA CLASS ====================

class _GameStar {
  double x;
  double y;
  final double brightness; // Base brightness 0-1
  final double size; // Radius in pixels
  final double twinkleSpeed; // How fast it twinkles
  final double twinklePhase; // Offset for variety
  
  _GameStar({
    required this.x,
    required this.y,
    required this.brightness,
    required this.size,
    required this.twinkleSpeed,
    required this.twinklePhase,
  });
}

class _ShootingStar {
  final double startX;
  final double startY;
  final double angle;
  final double speed;
  final double length;
  final double birthTime;
  final double lifetime = 1.5; // How long shooting star lasts
  bool isActive = true;
  
  _ShootingStar({
    required this.startX,
    required this.startY,
    required this.angle,
    required this.speed,
    required this.length,
    required this.birthTime,
  });
}

extension LanderGameCoach on LanderGame {
  void showCoachMessage(String text, {double durationSeconds = 2.5}) {
    if (coachMessage != text || _coachTimer <= 0) {
      coachMessage = text;
      _coachTimer = durationSeconds;
    }
  }
}
