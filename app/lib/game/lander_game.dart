import 'dart:ui';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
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

  // === Control state ===
  bool leftPressed = false;
  bool rightPressed = false;
  bool thrustPressed = false;

  @override
  Future<void> onLoad() async {
    lander = RectangleComponent(
      position: Vector2(size.x / 2 - 20, 100),
      size: Vector2(40, 40),
      paint: Paint()..color = Colors.white,
    );

    landingPad = RectangleComponent(
      position: Vector2(size.x / 2 - 40, size.y - 60),
      size: Vector2(80, 10),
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
    } else {
      lander.paint.color = Colors.white;
    }

    // Drag / friction
    velocity.x *= horizontalFriction;
    angularVelocity *= 0.95;

    // Movement
    lander.position += velocity * dt;

    // Ground collision - check if lander bottom touches or goes below pad top
    final landerBottom = lander.position.y + lander.size.y;
    final padTop = landingPad.position.y;
    
    if (landerBottom >= padTop) {
      // Clamp lander position so it sits on the pad, not inside it
      lander.position.y = padTop - lander.size.y;
      
      // Stop vertical velocity
      velocity.y = 0;
      
      // Check for landing success
      final impactSpeed = velocity.y.abs();
      final withinPad = lander.position.x + lander.size.x / 2 >
              landingPad.position.x &&
          lander.position.x + lander.size.x / 2 <
              landingPad.position.x + landingPad.size.x;

      if (impactSpeed < 50 && withinPad) {
        gameResult = "🎯 PERFECT LANDING +10 PTS";
        score += 10;
      } else if (impactSpeed < 50) {
        gameResult = "LANDED SAFE ✅";
      } else {
        gameResult = "CRASHED ❌";
        lander.paint.color = Colors.redAccent;
      }

      gameEnded = true;
      resultText.text = gameResult;
      velocity = Vector2.zero();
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
    super.render(canvas);
  }

  void _updateHUD() {
    final padTop = landingPad.position.y;
    final altitude = (padTop - lander.position.y).clamp(0, double.infinity);
    final verticalSpeed = velocity.y;

    hudText.text =
        'ALT:  ${altitude.toStringAsFixed(1)}\n'
        'VSPD: ${verticalSpeed.toStringAsFixed(1)}\n'
        'FUEL: ${fuel.toStringAsFixed(0)}%\n'
        'SCORE: $score';
  }
}
