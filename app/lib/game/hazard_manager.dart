import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// One falling hazard (like a rock / debris)
class Hazard extends PositionComponent {
  Hazard({
    required Vector2 startPos,
    required this.velocity,
  }) {
    position = startPos.clone();
    size = Vector2(24, 24);

    _fillPaint = Paint()
      ..color = const Color(0xFF4A4A4A); // dark rock body
    _strokePaint = Paint()
      ..color = const Color(0xFF9E9E9E) // highlight edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
  }

  /// Current velocity (px/sec) of this hazard.
  Vector2 velocity;

  late final Paint _fillPaint;
  late final Paint _strokePaint;

  @override
  void update(double dt) {
    // basic fall
    position += velocity * dt;
  }

  @override
  void render(Canvas canvas) {
    // draw a rounded-ish rock
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));

    // body
    canvas.drawRRect(rrect, _fillPaint);
    // edge light
    canvas.drawRRect(rrect, _strokePaint);
  }

  bool checkCollisionWithLander(Rect landerRect) {
    final hazardRect = Rect.fromLTWH(
      position.x,
      position.y,
      size.x,
      size.y,
    );

    return hazardRect.overlaps(landerRect);
  }
}

/// Spawns and tracks hazards during missions where hazardsEnabled = true.
class HazardManager extends Component {
  HazardManager({
    required this.gameRefSize,
    required this.groundY,
  });

  final Vector2 gameRefSize;
  final double groundY;

  final List<Hazard> _hazards = [];
  double _spawnTimer = 0.0;
  final double _spawnInterval = 1.5; // seconds between spawns
  final math.Random _rand = math.Random();

  /// Called manually from LanderGame.update(dt)
  void step(double dt) {
    if (!shouldRenderHazards) return;

    // Move spawn timer forward
    _spawnTimer += dt;
    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _spawnHazard();
    }

    // update and cleanup each hazard
    for (final h in _hazards) {
      h.update(dt);
    }

    // Remove hazards that fell below ground
    _hazards.removeWhere((h) => h.position.y > groundY + 50);
  }

  /// Spawn a new falling rock somewhere near top
  void _spawnHazard() {
    final spawnX = _rand.nextDouble() * (gameRefSize.x - 40) + 20;
    final spawnY = -40 + _rand.nextDouble() * 20; // slightly offscreen

    // Give it some downward speed and slight horizontal drift
    final vx = (_rand.nextDouble() * 60 - 30); // -30..30
    final vy = 120 + _rand.nextDouble() * 40;  // 120..160

    final hazard = Hazard(
      startPos: Vector2(spawnX, spawnY),
      velocity: Vector2(vx, vy),
    );

    _hazards.add(hazard);
  }

  /// Return true if any hazard hits the lander
  bool checkLanderCollision(Rect landerRect) {
    for (final h in _hazards) {
      if (h.checkCollisionWithLander(landerRect)) {
        return true;
      }
    }
    return false;
  }

  /// Clear all hazards (used on reset)
  void reset() {
    _hazards.clear();
    _spawnTimer = 0.0;
  }

  /// We draw hazards from the game render().
  bool get shouldRenderHazards => true;

  /// Render all active hazards
  void renderAll(Canvas canvas) {
    for (final h in _hazards) {
      canvas.save();
      canvas.translate(h.position.x, h.position.y);
      h.render(canvas);
      canvas.restore();
    }
  }
}

