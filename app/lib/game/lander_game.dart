import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../models/mission_config.dart';
import 'hazard_manager.dart';

// NOTE: Flame 1.33.0 doesn't support TapDetector mixin
// Tap-to-retry will be handled in the Flutter UI layer (game_screen.dart)
class LanderGame extends FlameGame {
  LanderGame({
    required this.mission,
    this.onMissionEnd,
    this.onMissionReset,
  });

  final MissionConfig mission;
  final void Function()? onMissionEnd;
  final void Function()? onMissionReset;

  late RectangleComponent lander;
  late RectangleComponent landingPad;
  late TextComponent hudText;
  HazardManager? hazardManager;
  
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
  
  // WIND state
  double currentWindX = 0.0;        // actual wind applied right now
  double _windTargetX = 0.0;        // where the wind is trying to go
  double _windTimer = 0.0;          // time accumulator for gust logic
  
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

  // loading state
  bool isLoaded = false;
  
  // HUD display smoothing
  double _displayAltitude = 0;
  double _displayVSpeed = 0;

  // Helper getter for night mode readability
  bool get isNight => mission.nightMode == true;

  @override
  Future<void> onLoad() async {
    // Create lander
    lander = RectangleComponent(
      position: Vector2(size.x / 2 - 20, 100),
      size: Vector2(40, 40),
      paint: Paint()..color = const Color(0xFFFFFFFF),
    );
    add(lander);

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
      position: Vector2(
        size.x / 2 - landingPadWidth / 2,
        padY,
      ),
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

    // Initialize fuel from mission config
    fuel = mission.startingFuel;

    // Initialize wind from mission config
    currentWindX = mission.windX;
    _windTargetX = mission.windX;
    _windTimer = 0.0;

    // Initialize hazard manager if hazards are enabled
    if (mission.hazardsEnabled) {
      hazardManager = HazardManager(
        gameRefSize: size,
        groundY: groundY,
      );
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

    // Don't update before loaded
    if (!isLoaded) return;

    // Don't update if game ended
    if (gameEnded) return;

    // Track elapsed time
    elapsedTime += dt;

    // Apply rotation input
    if (leftPressed) angularVelocity -= rotationForce * dt;
    if (rightPressed) angularVelocity += rotationForce * dt;
    angularVelocity = angularVelocity.clamp(-maxRotationSpeed, maxRotationSpeed);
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
      currentWindX = ui.lerpDouble(currentWindX, _windTargetX, dt * windResponse)!;

      // apply wind as horizontal acceleration
      // feels like "the air is pushing me sideways"
      velocity.x += currentWindX * dt;
    }

    // Apply thrust
    if (thrustPressed && fuel > 0) {
      final thrustX = -thrustForce * math.sin(rotationAngle);
      final thrustY = -thrustForce * math.cos(rotationAngle);
      velocity.x += thrustX * dt;
      velocity.y += thrustY * dt;
      fuel = (fuel - fuelConsumption * dt).clamp(0, 100);

      // visual color when thrusting
      if (isNight) {
        // warm engine glow in the dark
        lander.paint.color = const Color(0xFFFFC15A); // soft amber
        lander.paint.maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.outer, 12);
      } else {
        lander.paint.color = Colors.orangeAccent;
        lander.paint.maskFilter = null;
      }
    } else {
      // idle color
      if (isNight) {
        // muted cyan so you can still see the craft at night
        lander.paint.color = const Color(0xFF00E0FF);
        lander.paint.maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.outer, 12);
      } else {
        lander.paint.color = Colors.white;
        lander.paint.maskFilter = null;
      }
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
          advice: "Avoid incoming debris. Stay mobile and don't hover under rocks.",
          awardScore: false,
          landedOnPad: false,
        );
        return; // stop running landing logic this frame
      }
    }

    // Landing collision calculations
    final double groundY = size.y - uiControlHeight - groundHeight;
    final double landerBottom = lander.position.y + lander.size.y;

    // pad collision surface (the top of the pad)
    final double padTopY = landingPad.position.y;
    final double padLeft = landingPad.position.x;
    final double padRight = landingPad.position.x + landingPad.size.x;
    final double landerCenterX = lander.position.x + lander.size.x / 2;

    final bool horizontallyOnPad =
        landerCenterX >= padLeft && landerCenterX <= padRight;

    // PAD LANDING CHECK
    if (!gameEnded &&
        horizontallyOnPad &&
        landerBottom >= padTopY &&
        landerBottom <= padTopY + 10) { // small tolerance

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
          advice: "Slow down earlier. Keep vertical speed under $safeLandingSpeed.",
          awardScore: false,
          landedOnPad: false,
        );
      }
      return;
    }

    // Update HUD
    _updateHUD();
  }

  @override
  void render(Canvas canvas) {
    // 1. draw background / ground / components
    final bgPaint = Paint()..color = const Color(0xFF000010);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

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
      Rect.fromLTWH(
        0,
        groundY,
        size.x,
        groundHeight,
      ),
      groundPaint,
    );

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
    // physics
    velocity = Vector2.zero();
    angularVelocity = 0;
    rotationAngle = 0;
    lander.angle = 0;

    // respawn position
    lander.position = Vector2(size.x / 2 - 20, 100);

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

    // clear end state
    gameEnded = false;
    missionFinished = false;
    landingResult = null;
    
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

    // Freeze motion
    velocity = Vector2.zero();
    angularVelocity = 0;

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
