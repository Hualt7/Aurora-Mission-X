import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart'; // <-- gives us Color, Paint, etc.

class LanderGame extends FlameGame {
  late RectangleComponent lander;

  // basic physics state
  Vector2 velocity = Vector2(0, 0);
  final double gravity = 200; // downward accel in "pixels/s^2"

  @override
  Future<void> onLoad() async {
    // Create a simple white square as placeholder lander.
    lander = RectangleComponent(
      position: Vector2(size.x / 2 - 20, 100), // start near top middle
      size: Vector2(40, 40),
      paint: Paint()..color = const Color(0xFFFFFFFF),
    );

    add(lander);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Apply gravity
    velocity.y += gravity * dt;

    // Move the lander using its velocity
    lander.position += velocity * dt;

    // simple flat "ground"
    final groundY = size.y - 60;
    if (lander.position.y > groundY) {
      lander.position.y = groundY;
      velocity.y = 0;
    }
  }

  @override
  void render(Canvas canvas) {
    // draw a solid deep-space background first
    final bgPaint = Paint()..color = const Color(0xFF000010);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      bgPaint,
    );

    // OPTIONAL: add a fake glow at the top so it's not just black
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

    // render components (lander box etc.)
    super.render(canvas);
  }
}
