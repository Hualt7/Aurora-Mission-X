import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

// NOTE: Flame 1.33.0 doesn't support TapDetector mixin
// Tap-to-retry will be handled in the Flutter UI layer (game_screen.dart)
class LanderGame extends FlameGame {
  LanderGame({this.onMissionEnd, this.onMissionReset});

  final void Function()? onMissionEnd;
  final void Function()? onMissionReset;

  late RectangleComponent lander;
  late RectangleComponent landingPad;
  late TextComponent hudText;
  late TextComponent resultText;
  late TextComponent restartHintText;
  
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
  final double gravity = 200;
  final double thrustForce = 300;
  final double rotationForce = 2.0;
  final double maxRotationSpeed = 1.5;

  // game state
  double fuel = 100.0;
  final double fuelConsumption = 20.0;
  bool gameEnded = false;
  int score = 0;
  bool missionFinished = false;

  // input state
  bool leftPressed = false;
  bool rightPressed = false;
  bool thrustPressed = false;

  // loading state
  bool isLoaded = false;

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

    // result in center
    resultText = TextComponent(
      text: '',
      anchor: Anchor.center,
      position: Vector2(size.x / 2, size.y / 2 - 30),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(resultText);

    // hint below result
    restartHintText = TextComponent(
      text: '',
      anchor: Anchor.topCenter,
      position: Vector2(size.x / 2, size.y / 2 + 5),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 14,
        ),
      ),
    );
    add(restartHintText);

    // Initialize text to empty strings
    resultText.text = '';
    restartHintText.text = '';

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
    add(landingPad);

    // Mark as loaded
    isLoaded = true;
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Don't update before loaded
    if (!isLoaded) return;

    // Don't update if game ended
    if (gameEnded) return;

    // Apply rotation input
    if (leftPressed) angularVelocity -= rotationForce * dt;
    if (rightPressed) angularVelocity += rotationForce * dt;
    angularVelocity = angularVelocity.clamp(-maxRotationSpeed, maxRotationSpeed);
    rotationAngle += angularVelocity * dt;
    lander.angle = rotationAngle;

    // Apply gravity
    velocity.y += gravity * dt;

    // Apply thrust
    if (thrustPressed && fuel > 0) {
      final thrustX = -thrustForce * math.sin(rotationAngle);
      final thrustY = -thrustForce * math.cos(rotationAngle);
      velocity.x += thrustX * dt;
      velocity.y += thrustY * dt;
      fuel = (fuel - fuelConsumption * dt).clamp(0, 100);
      lander.paint.color = Colors.orangeAccent;
    } else {
      lander.paint.color = Colors.white;
    }

    // Apply horizontal friction
    velocity.x *= 0.95;
    angularVelocity *= 0.95;

    // Update position
    lander.position += velocity * dt;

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

      final impactSpeed = velocity.y.abs();

      if (impactSpeed < safeLandingSpeed) {
        resultText.text = "LANDED SAFE ✅";
        score += 10;
      } else {
        resultText.text = "CRASHED ❌";
      }

      // restartHintText.text = "Tap to retry";
      gameEnded = true;
      missionFinished = true;
      onMissionEnd?.call();

      // stop motion
      velocity = Vector2.zero();
      angularVelocity = 0;
    }

    // GROUND LANDING CHECK
    if (!gameEnded && landerBottom >= groundY) {
      // snap to ground
      lander.position.y = groundY - lander.size.y;

      final impactSpeed = velocity.y.abs();

      if (impactSpeed < safeLandingSpeed) {
        // soft touchdown but NOT on pad
        resultText.text = "LANDED OFF TARGET 🟡";
        score += 4;
      } else {
        // slammed too fast
        resultText.text = "CRASHED ❌";
      }

      // restartHintText.text = "Tap to retry";
      gameEnded = true;
      missionFinished = true;
      onMissionEnd?.call();

      // freeze motion after deciding
      velocity = Vector2.zero();
      angularVelocity = 0;
    }

    // Update HUD
    _updateHUD();
  }

  @override
  void render(Canvas canvas) {
    // Draw dark background
    final bgPaint = Paint()..color = const Color(0xFF000010);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    // Draw soft radial gradient glow at top
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1A1F2A).withOpacity(0.5),
          const Color(0xFF000010).withOpacity(0.0),
        ],
        stops: const [0.0, 0.8],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y * 0.6));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y * 0.6), glowPaint);

    // Draw ground strip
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

    // Render all components
    super.render(canvas);
  }

  void _updateHUD() {
    final altitude = (groundY - lander.position.y).clamp(0, double.infinity);
    final verticalSpeed = velocity.y;

    hudText.text =
        'ALT   ${altitude.toStringAsFixed(1)}\n'
        'VSPD  ${verticalSpeed.toStringAsFixed(1)}\n'
        'FUEL  ${fuel.toStringAsFixed(0)}%\n'
        'SCORE $score';
  }

  void resetMission() {
    // physics
    velocity = Vector2.zero();
    angularVelocity = 0;
    rotationAngle = 0;
    lander.angle = 0;

    // respawn position
    lander.position = Vector2(size.x / 2 - 20, 100);

    // refuel
    fuel = 100.0;

    // clear end state
    gameEnded = false;
    missionFinished = false;

    // clear UI messages
    resultText.text = "";
    restartHintText.text = "";

    // tell Flutter UI
    onMissionReset?.call();
  }

  // NOTE: onTapDown method is not available in Flame 1.33.0
  // Tap-to-retry is handled in the Flutter UI layer (game_screen.dart)
  // by wrapping GameWidget with GestureDetector and calling game.resetMission()
}
