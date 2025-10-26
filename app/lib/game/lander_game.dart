import 'dart:ui';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class LanderGame extends FlameGame {
  late RectangleComponent lander;
  late RectangleComponent landingPad;
  late TextComponent hudText;
  late TextComponent resultText;

  // === Physics tuning ===
  Vector2 velocity = Vector2.zero();
  double rotationAngle = 0;
  double angularVelocity = 0;

  final double gravity = 160;
  final double thrustForce = 360;
  final double rotationForce = 4.0;
  final double maxRotationSpeed = 2.5;
  final double horizontalFriction = 0.95;

  // === Game state ===
  double fuel = 100.0;
  final double fuelConsumption = 20.0;
  bool gameEnded = false;
  String gameResult = "";
  int score = 0;
  bool usedThrust = false;
  
  // === Flash overlay ===
  Color? flashColor;
  double flashTimer = 0.0;

  // === Control state ===
  bool leftPressed = false;
  bool rightPressed = false;
  bool thrustPressed = false;
  bool engineActive = false;
  AudioPlayer? enginePlayer;

  @override
  Future<void> onLoad() async {
    // Preload audio files
    // await FlameAudio.audioCache.loadAll([
    //   'engine.mp3',
    //   'success.mp3',
    //   'crash.mp3',
    // ]);

    lander = RectangleComponent(
      position: Vector2(size.x / 2 - 20, 100),
      size: Vector2(40, 40),
      paint: Paint()..color = Colors.white,
    );

    landingPad = RectangleComponent(
      position: Vector2(size.x / 2 - 40, size.y - 180),
      size: Vector2(80, 14),
      paint: Paint()..color = Colors.greenAccent,
    );

    hudText = TextComponent(
      text: '',
      position: Vector2(10, 10),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontFamily: 'monospace',
        ),
      ),
    );

    resultText = TextComponent(
      text: '',
      anchor: Anchor.center,
      position: Vector2(size.x / 2, size.y / 2),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.yellow,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    addAll([lander, landingPad, hudText, resultText]);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameEnded) return;

    // Rotation control
    if (leftPressed) angularVelocity -= rotationForce * dt;
    if (rightPressed) angularVelocity += rotationForce * dt;
    angularVelocity =
        angularVelocity.clamp(-maxRotationSpeed, maxRotationSpeed);
    rotationAngle += angularVelocity * dt;
    lander.angle = rotationAngle;

    // Gravity
    velocity.y += gravity * dt;

    // Thrust
    if (thrustPressed && fuel > 0) {
      final thrustX = -thrustForce * math.sin(rotationAngle);
      final thrustY = -thrustForce * math.cos(rotationAngle);
      velocity.x += thrustX * dt;
      velocity.y += thrustY * dt;
      fuel = (fuel - fuelConsumption * dt).clamp(0, 100);
      lander.paint.color = Colors.orangeAccent; // engine glow
      usedThrust = true;
    } else {
      lander.paint.color = Colors.white;
    }

    // TEMP ENGINE AUDIO STUB:
    if (thrustPressed && !engineActive) {
      engineActive = true;
    }
    if (!thrustPressed && engineActive) {
      engineActive = false;
    }

    // Drag / friction
    velocity.x *= horizontalFriction;
    angularVelocity *= 0.95;

    // Flash timer update
    if (flashTimer > 0) {
      flashTimer -= dt;
      if (flashTimer <= 0) {
        flashColor = null;
      }
    }

    // Movement
    lander.position += velocity * dt;

    // --- GROUND / PAD COLLISION CHECK ---
    final double groundY = size.y - 60;
    final double padTop = landingPad.position.y;
    final double padLeft = landingPad.position.x;
    final double padRight = landingPad.position.x + landingPad.size.x;
    final double landerBottom = lander.position.y + lander.size.y;
    final double landerCenterX = lander.position.x + (lander.size.x / 2);
    final bool onPadHorizontally = landerCenterX >= padLeft && landerCenterX <= padRight;

    if (!gameEnded && landerBottom >= padTop) {
      // Calculate impact speed BEFORE modifying anything
      final double impactSpeed = velocity.y.abs();

      // Determine if actually touching the pad vs ground
      final bool actuallyOnPad = onPadHorizontally && landerBottom <= padTop + 20;

      // Tuning thresholds
      const double perfectSpeedLimit = 50; // must be under this for PERFECT
      const double safeSpeedLimit = 80;    // must be under this for SAFE

      // Decide result
      if (impactSpeed <= perfectSpeedLimit && actuallyOnPad && usedThrust) {
        gameResult = "🎯 PERFECT LANDING +10 PTS";
        score += 10;
      } else if (impactSpeed <= safeSpeedLimit) {
        gameResult = "LANDED SAFE ✅";
      } else {
        gameResult = "CRASHED ❌";
      }

      // Flash color feedback based on result
      if (gameResult.startsWith("🎯") || gameResult.startsWith("LANDED")) {
        flashColor = Colors.greenAccent.withOpacity(0.3);
      } else {
        flashColor = Colors.redAccent.withOpacity(0.4);
      }
      flashTimer = 0.5;

      // Stop movement now that we've "landed"
      gameEnded = true;
      velocity = Vector2.zero();
      angularVelocity = 0;

      // Snap the lander to the correct position
      if (onPadHorizontally) {
        lander.position.y = padTop - lander.size.y; // sit on pad
      } else if (landerBottom >= groundY) {
        lander.position.y = groundY - lander.size.y; // sit on ground
      }

      // Show the result on screen
      resultText.text = gameResult;

      // Stop engine sound when landing
      if (engineActive) {
        engineActive = false;
      }
    }

    _updateHUD();
  }

  @override
  void render(Canvas canvas) {
    // Background gradient
    final bg = Paint()
      ..shader = RadialGradient(
        colors: const [Color(0xFF1A1A40), Color(0xFF000010)],
        radius: 1.2,
        center: Alignment.topCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bg);
    
    // Flash overlay
    if (flashColor != null) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = flashColor!,
      );
    }
    
    super.render(canvas);
  }

  void _updateHUD() {
    final groundY = size.y - 60;
    final altitude = (groundY - lander.position.y).clamp(0, double.infinity);
    final verticalSpeed = velocity.y;

    hudText.text =
        'ALT:  ${altitude.toStringAsFixed(1)}\n'
        'VSPD: ${verticalSpeed.toStringAsFixed(1)}\n'
        'FUEL: ${fuel.toStringAsFixed(0)}%\n'
        'SCORE: $score';
  }
}
