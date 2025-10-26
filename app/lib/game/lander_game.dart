import 'dart:ui';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class LanderGame extends FlameGame {
  late RectangleComponent lander;
  late TextComponent hudText;
  late TextComponent resultText;

  // ------------------
  // Physics state
  // ------------------
  Vector2 velocity = Vector2(0, 0); // current linear velocity (x,y)
  double rotationAngle = 0;         // current rotation in radians
  double angularVelocity = 0;       // spin speed in radians/sec

  final double gravity = 200;       // downward accel (pixels/s^2)
  final double thrustForce = 300;   // thrust strength
  final double rotationForce = 2.0; // how fast we start spinning when you hold left/right
  final double maxRotationSpeed = 1.5; // clamp spin so it's controllable

  // ------------------
  // Game state
  // ------------------
  double fuel = 100.0;              // fuel percentage
  final double fuelConsumption = 20.0; // fuel/sec when thrusting
  bool gameEnded = false;
  String gameResult = "";

  // ------------------
  // Input state
  // These get set by the overlay buttons in main.dart
  // ------------------
  bool leftPressed = false;
  bool rightPressed = false;
  bool thrustPressed = false;

  @override
  Future<void> onLoad() async {
    // Lander body (placeholder: white square)
    lander = RectangleComponent(
      position: Vector2(size.x / 2 - 20, 100), // start near top-middle
      size: Vector2(40, 40),
      paint: Paint()..color = const Color(0xFFFFFFFF),
    );

    // HUD text in top-left (altitude, speed, fuel)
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

    // Landing result text in the middle ("LANDED SAFE" / "CRASHED")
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

    add(lander);
    add(hudText);
    add(resultText);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Once we land, freeze everything
    if (gameEnded) return;

    // ------------------
    // 1. ROTATION CONTROL
    // ------------------
    if (leftPressed) {
      angularVelocity -= rotationForce * dt;
    }
    if (rightPressed) {
      angularVelocity += rotationForce * dt;
    }

    // don't let the ship spin like crazy
    angularVelocity = angularVelocity.clamp(-maxRotationSpeed, maxRotationSpeed);

    // apply spin to current angle
    rotationAngle += angularVelocity * dt;
    lander.angle = rotationAngle;

    // ------------------
    // 2. GRAVITY
    // ------------------
    velocity.y += gravity * dt;

    // ------------------
    // 3. THRUST (main engine)
    // ------------------
    if (thrustPressed && fuel > 0) {
      // thrust is opposite of lander's "down" direction
      final thrustX = -thrustForce * math.sin(rotationAngle);
      final thrustY = -thrustForce * math.cos(rotationAngle);

      velocity.x += thrustX * dt;
      velocity.y += thrustY * dt;

      // burn fuel
      fuel -= fuelConsumption * dt;
      if (fuel < 0) fuel = 0;
    }

    // ------------------
    // 4. ANGULAR DRAG
    // ------------------
    // makes rotation calm down slowly when not pressing
    angularVelocity *= 0.95;

    // ------------------
    // 5. APPLY VELOCITY TO POSITION
    // ------------------
    lander.position += velocity * dt;

    // Keep the lander inside screen horizontally so it can't fly off-screen
    if (lander.position.x < 0) {
      lander.position.x = 0;
      velocity.x = 0;
    }
    if (lander.position.x > size.x - lander.size.x) {
      lander.position.x = size.x - lander.size.x;
      velocity.x = 0;
    }

    // ------------------
    // 6. GROUND COLLISION
    // ------------------
    final groundY = size.y - 60; // fake ground level
    if (lander.position.y > groundY) {
      // lock to ground
      lander.position.y = groundY;

      // check how hard we hit
      final impactSpeed = velocity.y.abs();
      if (impactSpeed < 50) {
        gameResult = "LANDED SAFE ✅";
      } else {
        gameResult = "CRASHED ❌";
      }

      // show result, stop movement
      gameEnded = true;
      resultText.text = gameResult;
      velocity = Vector2.zero();
    }

    // ------------------
    // 7. HUD UPDATE
    // ------------------
    _updateHUD();
  }

  @override
  void render(Canvas canvas) {
    // Dark space background
    final bgPaint = Paint()..color = const Color(0xFF000010);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      bgPaint,
    );

    // Subtle glow at the top to make it less flat-black
    final gradientPaint = Paint()
      ..shader = RadialGradient(
        colors: const [
          Color(0xFF1A1A40),
          Color(0xFF000010),
        ],
        radius: 1.2,
        center: Alignment.topCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      gradientPaint,
    );

    // Draw everything else (lander, HUD text, result text)
    super.render(canvas);
  }

  void _updateHUD() {
    final groundY = size.y - 60;
    final altitude =
        (groundY - lander.position.y).clamp(0, double.infinity); // pixels to "ground"
    final verticalSpeed = velocity.y; // + = going down, - = going up

    hudText.text =
        'ALT:  ${altitude.toStringAsFixed(1)}\n'
        'VSPD: ${verticalSpeed.toStringAsFixed(1)}\n'
        'FUEL: ${fuel.toStringAsFixed(0)}%';
  }
}

