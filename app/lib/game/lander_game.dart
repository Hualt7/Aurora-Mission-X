import 'dart:ui' as ui;
import 'dart:async';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import '../models/mission_config.dart';
import '../services/settings_store.dart';
import 'hazard_manager.dart';
import 'ai_controller.dart';

// Feature flags
const bool useSpriteLander = false; // flip to true on Day 8 when PNGs are ready
const bool showSpriteGhost = false; // keep off while useSpriteLander is false
const bool showDemoVisuals = false; // keep off in gameplay

// NOTE: Flame 1.33.0 doesn't support TapDetector mixin
// Tap-to-retry will be handled in the Flutter UI layer (game_screen.dart)
class LanderGame extends FlameGame {
  LanderGame({
    required this.mission,
    this.onMissionEnd,
    this.onMissionReset,
    this.aiChallengeMode = false,
  });

  final MissionConfig mission;
  final void Function()? onMissionEnd;
  final void Function()? onMissionReset;
  final bool aiChallengeMode;

  // Flutter UI change notifier (for non-Listenable updates from Flame)
  void Function()? onStateChanged;

  late PositionComponent lander;
  RectangleComponent? aiLander;
  late RectangleComponent landingPad;
  late TextComponent hudText;
  HazardManager? hazardManager;
  LanderAIController? aiController;
  bool aiFinished = false;
  bool aiLandedSafe = false;
  bool aiCrashed = false;

  // --- Sprite visuals for player ---
  SpriteComponent? _landerSprite;
  SpriteAnimationComponent? _flameAnim;

  // --- Ghost (PD) state ---
  bool _ghostEnabled = showSpriteGhost && useSpriteLander;
  Vector2 _gPos = Vector2.zero();
  Vector2 _gVel = Vector2.zero();
  double _gAngle = 0;
  double _gAngVel = 0;
  double _gFuel = 100;

  SpriteComponent? _ghostSprite;
  SpriteAnimationComponent? _ghostFlame;

  PdAutopilot? _pd;

  final double landingPadWidth = 80;
  final double landingPadHeight = 20;
  final double safeLandingSpeed = 140; // was 50, too strict for gravity=200

  final double uiControlHeight = 120.0; // height of the bottom control bar
  final double groundHeight = 60.0; // rock ground strip

  // layout constants (computed in onLoad)
  double groundY = 0;
  double padY = 0;

  // physics state
  Vector2 velocity = Vector2(0, 0);
  double rotationAngle = 0; // radians
  double angularVelocity = 0;
  final double thrustForce = 300;
  final double rotationForce = 2.0;
  final double maxRotationSpeed = 1.5;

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
  double currentWindX = 0.0; // actual wind applied right now
  double _windTargetX = 0.0; // where the wind is trying to go
  double _windTimer = 0.0; // time accumulator for gust logic

  // landing result tracking
  String? landingResult; // "LANDED SAFE", "CRASHED", "LANDED OFF TARGET"
  String? resultTitleOverride; // For special cases like "HIT HAZARD ❌"
  double impactSpeed = 0;
  double lastImpactSpeed = 0.0;

  // store last result info for overlay
  String lastImpactSpeedText = "";
  String lastFuelRemainingText = "";
  String lastAdviceText = "";

  // Private fields for final result data
  String _finalSubtitle = '';
  String _finalAdvice = '';
  double _finalImpactSpeed = 0.0;
  double _finalFuelAtEnd = 0.0;

  // input state
  bool leftPressed = false;
  bool rightPressed = false;
  bool thrustPressed = false;

  // Helper to reset all controls
  void resetControls() {
    leftPressed = false;
    rightPressed = false;
    thrustPressed = false;
  }

  // loading state
  bool isLoaded = false;

  // HUD display smoothing
  double _displayAltitude = 0;
  double _displayVSpeed = 0;

  // AURORA live coach
  String coachMessage = '';
  double _coachTimer = 0.0;

  // Helper getter for night mode readability
  bool get isNight => mission.nightMode == true;

  // Audio/haptics state
  bool _engineLooping = false;
  double _impactCooldown = 0; // seconds to avoid spam
  double _engineFadeTimer = 0; // for safe stop

  // Parallax stars
  final List<Offset> _starsNear = [];
  final List<Offset> _starsFar = [];
  double _starScroll = 0;
  final int _starCountNear = 45;
  final int _starCountFar = 70;

  // Timer for pulsing effects
  double timer = 0;

  // Landing pad pulse (size + brightness)
  double _padPulseT = 0.0;
  late Vector2 _padBaseSize; // (landingPadWidth, landingPadHeight)
  late Vector2 _padBasePos;  // top-left of the pad (kept fixed on Y)

  @override
  Future<void> onLoad() async {
    // Preload audio (fast first play)
    await FlameAudio.audioCache.loadAll([
      'engine.mp3',
      'touchdown.mp3',
      'crash.mp3',
    ]);

    // --- lander visual ---
    if (useSpriteLander) {
      final landerSprite = await Sprite.load('assets/images/lander.png');
      lander = SpriteComponent(
        sprite: landerSprite,
        position: Vector2(size.x / 2 - 20, 100),
        size: Vector2(40, 40),
        anchor: Anchor.topLeft,
      );
    } else {
      lander = RectangleComponent(
        position: Vector2(size.x / 2 - 20, 100),
        size: Vector2(40, 40),
        paint: Paint()..color = const Color(0xFFFFFFFF),
        anchor: Anchor.topLeft,
      );
    }
    add(lander);

    // ----- AI lander (cyan box for AI ghost) -----
    if (aiChallengeMode) {
      aiLander = RectangleComponent(
        position: Vector2(size.x / 2 - 80, 90),
        size: Vector2(40, 40),
        paint: Paint()..color = const Color(0xFF00E0FF),
      );
      add(aiLander!);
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
    padY = groundY - landingPadHeight;

    // Create landing pad
    landingPad = RectangleComponent(
      position: Vector2(size.x / 2 - landingPadWidth / 2, padY),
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
            Color(0xFF00E0FF), // bright cyan core
            Color(0x5500E0FF), // softer cyan halo
            Color(0x0000E0FF), // fade to transparent
          ],
          // stops
          [0.0, 0.4, 1.0],
        );
    }

    add(landingPad);

    // Save base size/pos for pulse animation
    _padBaseSize = Vector2(landingPadWidth, landingPadHeight);
    _padBasePos  = Vector2(
      size.x / 2 - landingPadWidth / 2,
      padY,
    );

    // If there's any old big blue halo code around the pad, remove it.
    // We'll pulse the pad rectangle itself.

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
      hazardManager = HazardManager(gameRefSize: size, groundY: groundY);
    }

    // 1) PD autopilot (reads pad info + wind)
    _pd = PdAutopilot(
      getPadCenterX: () => landingPad.position.x + landingPad.size.x / 2,
      getPadTopY: () => landingPad.position.y,
      getWindX: () => currentWindX,
    );

    // 2) Player sprites (guarded)
    if (useSpriteLander) {
      final landerImage = await images.load('assets/images/lander.png');
      _landerSprite = SpriteComponent(
        sprite: Sprite(landerImage),
        size: lander.size.clone(),
        anchor: Anchor.topLeft, // we keep same anchor as rectangle
        position: lander.position.clone(),
      )..priority = lander.priority + 1;

      // Flame anim: assume a horizontal sheet with 8 frames
      final flameImage = await images.load('assets/images/flame_sheet.png');
      final flameSheet = SpriteSheet(image: flameImage, srcSize: Vector2(16, 32));
      _flameAnim = SpriteAnimationComponent(
        animation: flameSheet.createAnimation(row: 0, stepTime: 0.05, from: 0, to: 8),
        size: Vector2(16, 32),
        anchor: Anchor.bottomCenter,
        position: Vector2(lander.position.x + lander.size.x / 2, lander.position.y + lander.size.y),
      )
        ..opacity = 0.0
        ..playing = false
        ..priority = _landerSprite!.priority + 1;

      add(_landerSprite!);
      add(_flameAnim!);
    }

    // 3) Ghost sprites (guarded - only when sprites enabled AND ghost flag on)
    if (useSpriteLander && showSpriteGhost) {
      // start ghost above player start
      _gPos = Vector2(size.x / 2 - 20, 40);
      _gVel = Vector2.zero();
      _gAngle = 0;
      _gAngVel = 0;
      _gFuel = 100;

      if (useSpriteLander) {
        final landerImage = await images.load('assets/images/lander.png');
        _ghostSprite = SpriteComponent(
          sprite: Sprite(landerImage),
          size: lander.size.clone(),
          anchor: Anchor.topLeft,
          position: _gPos.clone(),
        )
          ..priority = lander.priority // same layer
          ..opacity = 0.55
          ..paint.color = const Color(0xFF00E0FF).withOpacity(0.65); // cyan tint

        final flameImage = await images.load('assets/images/flame_sheet.png');
        final flameSheet = SpriteSheet(image: flameImage, srcSize: Vector2(16, 32));
        _ghostFlame = SpriteAnimationComponent(
          animation: flameSheet.createAnimation(row: 0, stepTime: 0.05, from: 0, to: 8),
          size: Vector2(16, 32),
          anchor: Anchor.bottomCenter,
          position: Vector2(_gPos.x + lander.size.x / 2, _gPos.y + lander.size.y),
        )
          ..opacity = 0.0
          ..playing = false
          ..priority = (_ghostSprite!.priority + 1);

        add(_ghostSprite!);
        add(_ghostFlame!);
      }
    }

    // Seed stars with stable positions
    final rnd = math.Random(42);
    for (int i = 0; i < _starCountFar; i++) {
      _starsFar.add(Offset(
        rnd.nextDouble() * size.x,
        rnd.nextDouble() * size.y,
      ));
    }
    for (int i = 0; i < _starCountNear; i++) {
      _starsNear.add(Offset(
        rnd.nextDouble() * size.x,
        rnd.nextDouble() * size.y,
      ));
    }

    // Mark as loaded
    isLoaded = true;
    
    // Ensure clean start
    resetControls();
  }

  // Audio/haptics helper methods
  void _startEngineSound() {
    if (!SettingsStore.enableSfx) return;
    if (_engineLooping) return;
    FlameAudio.loop('engine.mp3', volume: 0.30);
    _engineLooping = true;
  }

  void _stopEngineSound() {
    if (!_engineLooping) return;
    // Stop the bgm channel (which is used by loop)
    FlameAudio.bgm.stop();
    _engineLooping = false;
  }

  Future<void> _haptics(int ms) async {
    if (!SettingsStore.enableHaptics) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(duration: ms);
      }
    } catch (_) {/* ignore on unsupported devices */}
  }

  @override
  void update(double dt) {
    // Prevent giant jumps if a frame lags. Limit to ~1/30s per tick.
    if (dt > 1 / 30) {
      dt = 1 / 30;
    }

    super.update(dt);

    // Defensive guard: ensure controls can't apply while ended or loading
    if (!isLoaded || gameEnded) {
      thrustPressed = false;
      leftPressed = false;
      rightPressed = false;
      return;
    }

    // Tick down coach message timer
    if (_coachTimer > 0) {
      _coachTimer -= dt;
      if (_coachTimer <= 0) {
        coachMessage = '';
        _coachTimer = 0;
      }
    }

    // Decay impact cooldown
    if (_impactCooldown > 0) _impactCooldown -= dt;

    // Subtle parallax scroll
    _starScroll += dt * 8; // px per second

    // Track elapsed time
    elapsedTime += dt;
    timer += dt;

    // Apply rotation input
    if (leftPressed) angularVelocity -= rotationForce * dt;
    if (rightPressed) angularVelocity += rotationForce * dt;
    angularVelocity = angularVelocity.clamp(
      -maxRotationSpeed,
      maxRotationSpeed,
    );
    rotationAngle += angularVelocity * dt;
    lander.angle = rotationAngle;

    // Apply gravity from mission config
    velocity.y += mission.gravity * dt;

    // --- WIND / DRIFT SIMULATION ---
    if (mission.windX != 0 && !gameEnded) {
      // advance timer
      _windTimer += dt;

      // every ~2 seconds, pick a new wind target around mission.windX
      if (_windTimer > 2.0) {
        _windTimer = 0.0;
        // pick a new gust target within +/- 20% of mission.windX
        final base = mission.windX;
        final variation = (base.abs() * 0.2); // 20% wiggle
        final randSign = (math.Random().nextBool() ? 1.0 : -1.0);
        final offset = math.Random().nextDouble() * variation * randSign;
        _windTargetX = base + offset;
      }

      // smoothly move currentWindX toward _windTargetX
      // (like lerp each frame)
      const windResponse = 1.5; // how fast it follows target
      currentWindX = ui.lerpDouble(
        currentWindX,
        _windTargetX,
        dt * windResponse,
      )!;

      // apply wind as horizontal acceleration
      // feels like "the air is pushing me sideways"
      velocity.x += currentWindX * dt;
    }

    // Apply thrust
    if (thrustPressed && fuel > 0) {
      _engineFadeTimer = 0;
      _startEngineSound();
      
      final thrustX = -thrustForce * math.sin(rotationAngle);
      final thrustY = -thrustForce * math.cos(rotationAngle);
      velocity.x += thrustX * dt;
      velocity.y += thrustY * dt;
      fuel = (fuel - fuelConsumption * dt).clamp(0, 100);
      
      // When thrusting:
      // OLD: we had disabled tint; restore it for white-box mode
      if (!useSpriteLander) {
        if (lander is RectangleComponent) {
          (lander as RectangleComponent).paint.color = Colors.orangeAccent;
        }
      }
      
      // Flame 1.33+ friendly control
      final shouldFlamePlay = true;
      _flameAnim?.playing = shouldFlamePlay;
      _flameAnim?.opacity = shouldFlamePlay ? 1.0 : 0.0;
    } else {
      _engineFadeTimer += dt;
      if (_engineFadeTimer > 0.12) _stopEngineSound();
      
      if (!useSpriteLander) {
        if (lander is RectangleComponent) {
          (lander as RectangleComponent).paint.color = Colors.white;
        }
      }
      
      // Flame 1.33+ friendly control
      final shouldFlamePlay = false;
      _flameAnim?.playing = shouldFlamePlay;
      _flameAnim?.opacity = shouldFlamePlay ? 1.0 : 0.0;
    }

    // Apply horizontal friction (dt-scaled for consistent feel across frame rates)
    final frictionStrength = 3.0; // higher = more damping
    velocity.x -= velocity.x * frictionStrength * dt;
    angularVelocity *= 0.95; // keep angular damping as-is for now

    // Update position
    lander.position += velocity * dt;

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
        lastImpactSpeed = velocity.length; // total speed on hit
        _finalizeResult(
          title: "HIT HAZARD ❌",
          subtitle: "Collision detected",
          advice:
              "Avoid incoming debris. Stay mobile and don't hover under rocks.",
          awardScore: false,
          landedOnPad: false,
        );
        return; // stop running landing logic this frame
      }
    }

    // --- LANDING PAD PULSE (size + slight brightness) ---
    _padPulseT += dt;

    // 0.8 Hz pulse, ~6% scale change (subtle)
    const double freqHz = 0.8;
    const double amp = 0.06;
    final double s = 1.0 + amp * math.sin(2 * math.pi * freqHz * _padPulseT);

    // Keep the TOP of the pad fixed (so your padTopY math doesn't change),
    // keep horizontal center aligned.
    final double baseW = _padBaseSize.x;
    final double baseH = _padBaseSize.y;
    final double newW  = baseW * s;
    final double newH  = baseH * s;

    final double centerX = _padBasePos.x + baseW / 2;
    landingPad.position.x = centerX - newW / 2;
    landingPad.position.y = _padBasePos.y; // top Y stays fixed
    landingPad.size.setValues(newW, newH);

    // Gentle brightness pulsation (alpha shift)
    final double alphaPulse = 0.85 + 0.15 * (0.5 + 0.5 * math.sin(2 * math.pi * freqHz * _padPulseT));
    // Rebuild the pad's paint with the same gradient, a touch brighter
    // (If you use a solid color, just tweak color.withOpacity(alphaPulse).)
    if (isNight) {
      landingPad.paint = Paint()
        ..shader = ui.Gradient.radial(
          // center of glow
          ui.Offset(landingPad.size.x / 2, landingPad.size.y / 2),
          // radius of glow
          _padBaseSize.x * 1.2 * s, // scale radius with pulse
          // colors inner→outer
          [
            const Color(0xFF00E0FF).withOpacity(alphaPulse),
            const Color(0x5500E0FF).withOpacity(alphaPulse * 0.5),
            const Color(0x0000E0FF),
          ],
          // stops
          [0.0, 0.4, 1.0],
        );
    } else {
      landingPad.paint = Paint()
        ..shader = ui.Gradient.linear(
          const ui.Offset(0, 0),
          ui.Offset(0, landingPad.size.y),
          [
            const Color(0xFF00E0FF).withOpacity(alphaPulse),
            const Color(0xFF003B47).withOpacity(alphaPulse * 0.9),
          ],
        );
    }

    // Landing collision calculations
    final double groundY = size.y - uiControlHeight - groundHeight;
    final double landerBottom = lander.position.y + lander.size.y;

    // pad collision surface (the top of the pad)
    // You likely already have this, but verify these lines still read from
    // landingPad after the pulse update above:
    final double padTopY = landingPad.position.y;
    final double padLeft = landingPad.position.x;
    final double padRight = landingPad.position.x + landingPad.size.x;
    final double landerCenterX = lander.position.x + lander.size.x / 2;

    final bool horizontallyOnPad =
        landerCenterX >= padLeft && landerCenterX <= padRight;

    // -------------------- COACHING TRIGGERS (pre-result logic) --------------------
    // Altitude above ground
    final double altitude = (groundY - lander.position.y).clamp(
      0,
      double.infinity,
    );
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

    // PAD LANDING CHECK
    if (!gameEnded &&
        horizontallyOnPad &&
        landerBottom >= padTopY &&
        landerBottom <= padTopY + 10) {
      // small tolerance

      // snap to sit exactly on top of the pad
      lander.position.y = padTopY - lander.size.y;

      final impactSpeedValue = velocity.y.abs();
      lastImpactSpeed = impactSpeedValue;

      if (impactSpeedValue < safeLandingSpeed) {
        // safe ON PAD
        _finalizeResult(
          title: "LANDED SAFE ✅",
          subtitle: "Landing successful",
          advice: "Excellent control. Pad touchdown confirmed.",
          awardScore: true,
          landedOnPad: true,
        );
      } else {
        // too fast ON PAD, still a crash
        _finalizeResult(
          title: "CRASHED ❌",
          subtitle: "Hard impact",
          advice: "Reduce vertical speed before touchdown.",
          awardScore: false,
          landedOnPad: true,
        );
      }
      return;
    }

    // GROUND LANDING CHECK
    if (!gameEnded && landerBottom >= groundY) {
      // snap to ground
      lander.position.y = groundY - lander.size.y;

      final impactSpeedValue = velocity.y.abs();
      lastImpactSpeed = impactSpeedValue;

      if (impactSpeedValue < safeLandingSpeed) {
        // safe OFF PAD
        _finalizeResult(
          title: "LANDED OFF TARGET 🟡",
          subtitle: "Safe but off-pad",
          advice: "Good recovery. Try to reach the cyan pad for full score.",
          awardScore: true,
          landedOnPad: false,
        );
      } else {
        // too fast OFF PAD
        _finalizeResult(
          title: "CRASHED ❌",
          subtitle: "Hard impact",
          advice:
              "Slow down earlier. Keep vertical speed under $safeLandingSpeed.",
          awardScore: false,
          landedOnPad: false,
        );
      }
      return;
    }

    // Update HUD
    _updateHUD();

    // -------------------- AI CHALLENGE MODE --------------------
    if (aiChallengeMode &&
        aiLander != null &&
        aiController != null &&
        !aiFinished) {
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

      // Collisions with hazards for AI
      if (mission.hazardsEnabled &&
          hazardManager != null &&
          !controller.hasCrashed &&
          !controller.hasLanded) {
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

    // --- sync player sprite visuals ---
    if (useSpriteLander) {
      if (_landerSprite != null) {
        _landerSprite!
          ..position = lander.position
          ..angle = lander.angle;
      }
      if (_flameAnim != null) {
        _flameAnim!
          ..position = Vector2(
            lander.position.x + lander.size.x / 2,
            lander.position.y + lander.size.y,
          )
          ..angle = lander.angle;
      }
    }

    // --- ghost autopilot (coach) ---
    if (_ghostEnabled && !gameEnded) {
      // drive the PD to get inputs
      final inp = _pd!.step(pos: _gPos, vel: _gVel, angle: _gAngle);

      // spin intent -> angular accel
      final rotationForce = 2.0;
      final maxRotationSpeed = 1.5;
      _gAngVel += (inp.spin * rotationForce) * dt;
      _gAngVel = _gAngVel.clamp(-maxRotationSpeed, maxRotationSpeed);

      // apply rotation
      _gAngle += _gAngVel * dt;

      // gravity
      final g = mission.gravity;
      _gVel.y += g * dt;

      // thrust if demanded and fuel available
      final thrustForce = 300.0;
      final fuelConsumption = 20.0;
      if (inp.thrust && _gFuel > 0) {
        final tx = -thrustForce * math.sin(_gAngle);
        final ty = -thrustForce * math.cos(_gAngle);
        _gVel.x += tx * dt;
        _gVel.y += ty * dt;

        _gFuel -= fuelConsumption * dt;
        if (_gFuel < 0) _gFuel = 0;

        // Flame 1.33+ friendly control
        final shouldGhostFlamePlay = true;
        _ghostFlame?.playing = shouldGhostFlamePlay;
        _ghostFlame?.opacity = shouldGhostFlamePlay ? 0.6 : 0.0;
      } else {
        // Flame 1.33+ friendly control
        final shouldGhostFlamePlay = false;
        _ghostFlame?.playing = shouldGhostFlamePlay;
        _ghostFlame?.opacity = shouldGhostFlamePlay ? 0.6 : 0.0;
      }

      // wind (same as player)
      _gVel.x += currentWindX * dt;

      // horizontal friction + angular damping
      _gVel.x *= 0.95;
      _gAngVel *= 0.95;

      // integrate position
      _gPos += _gVel * dt;

      // clamp to ground (don't show crash overlay—just stop ghost softly)
      final groundY = size.y - uiControlHeight - groundHeight;
      if (_gPos.y + lander.size.y >= groundY) {
        _gPos.y = groundY - lander.size.y;
        _gVel = Vector2.zero();
        _gAngVel = 0;
      }

      // sync ghost visuals (only when sprites enabled AND ghost flag on)
      if (useSpriteLander && showSpriteGhost) {
        if (_ghostSprite != null) {
          _ghostSprite!
            ..position = _gPos
            ..angle = _gAngle;
        }
        if (_ghostFlame != null) {
          _ghostFlame!
            ..position = Vector2(_gPos.x + lander.size.x / 2, _gPos.y + lander.size.y)
            ..angle = _gAngle;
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
    // 1. draw background / ground / components
    final bgPaint = Paint()..color = const Color(0xFF000010);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    // --- Starfield ---
    final starPaintFar = Paint()..color = Colors.white.withOpacity(0.35);
    final starPaintNear = Paint()..color = Colors.white.withOpacity(0.75);

    // Far layer (moves slower)
    for (final s in _starsFar) {
      final y = (s.dy + _starScroll * 0.3) % size.y;
      canvas.drawCircle(Offset(s.dx, y), 0.7, starPaintFar);
    }

    // Near layer (moves a bit faster)
    for (final s in _starsNear) {
      final y = (s.dy + _starScroll * 0.6) % size.y;
      canvas.drawCircle(Offset(s.dx, y), 1.0, starPaintNear);
    }

    // subtle glow at top
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1A1F2A).withOpacity(0.5),
          const Color(0xFF000010).withOpacity(0.0),
        ],
        stops: const [0.0, 0.8],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y * 0.6));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y * 0.6), glowPaint);

    // ground strip
    final groundPaint = Paint()..color = const Color(0xFF2B2B33);
    canvas.drawRect(
      Rect.fromLTWH(0, groundY, size.x, groundHeight),
      groundPaint,
    );

    // --- Landing pad tight glow (breathing) ---
    if (landingPad.isMounted) {
      final pulse = (math.sin(_padPulseT * (2 * math.pi) / 1.6) * 0.5 + 0.5); // 0..1
      final haloOpacity = ui.lerpDouble(0.18, 0.35, pulse)!;    // subtle → medium
      final haloBlurPx  = ui.lerpDouble(3.0, 7.0, pulse)!;      // 3..7 px blur
      final haloExpand  = 6.0;                                // ~6px outward

      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          landingPad.position.x - haloExpand / 2,
          landingPad.position.y - haloExpand / 2,
          landingPad.size.x + haloExpand,
          landingPad.size.y + haloExpand,
        ),
        const Radius.circular(4),
      );

      final haloPaint = Paint()
        ..color = const Color(0xFF00E0FF).withOpacity(haloOpacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, haloBlurPx);

      // tight cyan halo, no giant circle
      canvas.drawRRect(r, haloPaint);

      // Optional: pad surface itself to breathe a little
      final padFill = Paint()
        ..color = const Color(0xFF00E0FF).withOpacity(0.06 + 0.04 * pulse);
      canvas.drawRect(
        Rect.fromLTWH(landingPad.position.x, landingPad.position.y,
            landingPad.size.x, landingPad.size.y),
        padFill,
      );
    }

    // --- Night HUD backing panel ---
    if (mission.nightMode) {
      final panelPaint = Paint()..color = const Color(0xFF000000).withOpacity(0.35);
      // Place behind your HUD top-left region (adjust width/height if needed)
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(8, 8, 160, 76), // enough for ALT/VSPD/FUEL/SCORE
          const Radius.circular(8),
        ),
        panelPaint,
      );
    }

    // draw landingPad, lander, hazards, etc.
    super.render(canvas);

    // Draw hazards after everything else
    hazardManager?.renderAll(canvas);

    // Draw wind streaks for wind missions
    if (mission.windX != 0) {
      final streakPaint = Paint()
        ..color = const Color(0xFF00E0FF).withOpacity(0.08)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;

      // draw like 5 translucent diagonal streaks that scroll over time
      final t = elapsedTime;

      for (int i = 0; i < 5; i++) {
        final yBase = (i * 40.0 + (t * 30.0)) % (groundY - 40.0);
        canvas.drawLine(
          Offset(0, yBase),
          Offset(size.x * 0.6, yBase - 10),
          streakPaint,
        );
      }
    }

    // 2. NIGHT OVERLAY
    if (isNight) {
      // 2a. faint global dark layer (less aggressive than before)
      canvas.saveLayer(Rect.fromLTWH(0, 0, size.x, size.y), Paint());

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
        ..shader =
            RadialGradient(
              colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
              stops: const [0.0, 1.0],
            ).createShader(
              Rect.fromCircle(center: landerCenter, radius: spotlightRadius),
            )
        ..blendMode = BlendMode.dstOut;

      canvas.drawCircle(landerCenter, spotlightRadius, spotlightPaint);

      canvas.restore();

      // 2c. faint horizon line so player knows where the floor is
      final horizonPaint = Paint()
        ..color = const Color(0xFF00E0FF).withOpacity(0.15);
      canvas.drawRect(Rect.fromLTWH(0, groundY - 2, size.x, 2), horizonPaint);
    }
  }

  void _updateHUD() {
    final rawAltitude = (groundY - lander.position.y).clamp(0, double.infinity);
    final rawVSpeed = velocity.y;

    // Smooth the displayed values a bit
    const smoothing = 10.0; // higher = smoother/slower
    _displayAltitude += (rawAltitude - _displayAltitude) / smoothing;
    _displayVSpeed += (rawVSpeed - _displayVSpeed) / smoothing;

    final nightNote = mission.nightMode ? '\nVIS LOW' : '';

    hudText.text =
        'ALT   ${_displayAltitude.toStringAsFixed(1)}\n'
        'VSPD  ${_displayVSpeed.toStringAsFixed(1)}\n'
        'FUEL  ${fuel.toStringAsFixed(0)}%\n'
        'SCORE $score'
        '$nightNote';
  }

  void resetMission() {
    // Stop any engine sound from previous run
    _stopEngineSound();
    _impactCooldown = 0;
    _engineFadeTimer = 0;

    // physics
    velocity = Vector2.zero();
    angularVelocity = 0;
    rotationAngle = 0;
    lander.angle = 0;

    // respawn position
    lander.position = Vector2(size.x / 2 - 20, 100);

    // refuel from mission config
    fuel = mission.startingFuel;

    // reset player flame (Flame 1.33+ friendly)
    _flameAnim?.playing = false;
    _flameAnim?.opacity = 0.0;

    // reset HUD display smoothing
    _displayAltitude = 0;
    _displayVSpeed = 0;

    // reset wind state
    currentWindX = mission.windX;
    _windTargetX = mission.windX;
    _windTimer = 0.0;
    elapsedTime = 0.0;
    timer = 0.0;
    _padPulseT = 0.0;
    _starScroll = 0.0;

    // reset hazards if present
    hazardManager?.reset();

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

    // reset ghost too
    if (_ghostEnabled) {
      _gPos = Vector2(size.x / 2 - 20, 40);
      _gVel = Vector2.zero();
      _gAngle = 0;
      _gAngVel = 0;
      _gFuel = mission.startingFuel;
      // Flame 1.33+ friendly control
      _ghostFlame?.playing = false;
      _ghostFlame?.opacity = 0.0;
      if (useSpriteLander && showSpriteGhost && _ghostSprite != null) {
        _ghostSprite!
          ..position = _gPos
          ..angle = 0;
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

    // Also clear any stuck input on retry
    resetControls();

    // tell Flutter UI
    onMissionReset?.call();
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
    }

    // Lock game
    gameEnded = true;
    missionFinished = true;
    playerFinished = true;
    // Map player outcome flags for AI battle
    final titleNow = title;
    playerLandedSafe =
        (titleNow == "LANDED SAFE ✅" || titleNow == "LANDED OFF TARGET 🟡");
    playerCrashed = (titleNow == "CRASHED ❌" || titleNow == "HIT HAZARD ❌");

    // Freeze motion
    velocity = Vector2.zero();
    angularVelocity = 0;

    // Store result fields for the overlay getters
    resultTitleOverride = title;
    _finalSubtitle = subtitle;
    _finalAdvice = advice;
    _finalImpactSpeed =
        lastImpactSpeed; // make sure lastImpactSpeed is set before calling this
    _finalFuelAtEnd = fuel;

    // Build summary text for compatibility with existing getters
    lastImpactSpeedText = "${_finalImpactSpeed.toStringAsFixed(1)} m/s";
    lastFuelRemainingText = "${_finalFuelAtEnd.toStringAsFixed(0)}%";
    lastAdviceText = advice;

    // Audio/haptics on impact
    if (title == 'LANDED SAFE ✅' || title == 'LANDED OFF TARGET 🟡') {
      // Safe touchdown
      if (_impactCooldown <= 0) {
        if (SettingsStore.enableSfx) FlameAudio.play('touchdown.mp3', volume: 0.6);
        // Soft haptics once per mission end
        if (title == 'LANDED SAFE ✅') {
          unawaited(_haptics(40));
        } else {
          unawaited(_haptics(60));
        }
        _impactCooldown = 0.5;
      }
    } else if (title == 'CRASHED ❌' || title == 'HIT HAZARD ❌') {
      // Crash
      if (_impactCooldown <= 0) {
        if (SettingsStore.enableSfx) FlameAudio.play('crash.mp3', volume: 0.7);
        unawaited(_haptics(140));
        _impactCooldown = 0.7;
      }
    }
    
    // Always stop engine sound on mission end
    _stopEngineSound();

    onMissionEnd?.call();
    _evaluateBattle();

    // Final AURORA debrief message
    if (title == 'LANDED SAFE ✅' || title == 'LANDED OFF TARGET 🟡') {
      showCoachMessage(
        'AURORA: TOUCHDOWN CONFIRMED. WELL DONE.',
        durationSeconds: 4.0,
      );
    } else if (title == 'CRASHED ❌' || title == 'HIT HAZARD ❌') {
      showCoachMessage(
        'AURORA: IMPACT FAILURE. YOU MUST SLOW BEFORE CONTACT.',
        durationSeconds: 4.0,
      );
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

  // NOTE: onTapDown method is not available in Flame 1.33.0
  // Tap-to-retry is handled in the Flutter UI layer (game_screen.dart)
  // by wrapping GameWidget with GestureDetector and calling game.resetMission()
}

extension LanderGameCoach on LanderGame {
  void showCoachMessage(String text, {double durationSeconds = 2.5}) {
    if (coachMessage != text || _coachTimer <= 0) {
      coachMessage = text;
      _coachTimer = durationSeconds;
    }
  }
}
