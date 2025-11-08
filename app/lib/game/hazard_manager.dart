import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// One falling hazard (like a rock / debris)
class Hazard extends PositionComponent {
  Hazard({
    required Vector2 startPos,
    required this.velocity,
    Sprite? rockSprite,
  }) {
    position = startPos.clone();
    size = Vector2(24, 24);

    _rockSprite = rockSprite;
    _useSprite = rockSprite != null;

    // Fallback paint for rectangle rendering
    _fillPaint = Paint()
      ..color = const Color(0xFF4A4A4A); // dark rock body
    _strokePaint = Paint()
      ..color = const Color(0xFF9E9E9E) // highlight edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Random rotation drift
    _rotationSpeed = (math.Random().nextDouble() - 0.5) * 0.5; // -0.25 to 0.25 rad/s
    _rotation = math.Random().nextDouble() * 2 * math.pi; // random initial rotation
  }

  /// Current velocity (px/sec) of this hazard.
  Vector2 velocity;

  Sprite? _rockSprite;
  bool _useSprite = false;
  double _rotation = 0.0;
  double _rotationSpeed = 0.0;

  late final Paint _fillPaint;
  late final Paint _strokePaint;

  @override
  void update(double dt) {
    // basic fall
    position += velocity * dt;
    // Apply rotation drift
    _rotation += _rotationSpeed * dt;
    if (_useSprite) {
      angle = _rotation;
    }
  }

  @override
  void render(Canvas canvas) {
    if (_useSprite && _rockSprite != null) {
      // Use sprite rendering with rotation
      canvas.save();
      canvas.translate(size.x / 2, size.y / 2);
      canvas.rotate(_rotation);
      canvas.translate(-size.x / 2, -size.y / 2);
      _rockSprite!.render(
        canvas,
        position: Vector2.zero(),
        size: size,
        anchor: Anchor.center,
      );
      canvas.restore();
    } else {
      // Fallback: draw a rounded-ish rock
      final rect = Rect.fromLTWH(0, 0, size.x, size.y);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));

      // body
      canvas.drawRRect(rrect, _fillPaint);
      // edge light
      canvas.drawRRect(rrect, _strokePaint);
    }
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
    Sprite? rockSprite,
  }) : _rockSprite = rockSprite;

  final Vector2 gameRefSize;
  final double groundY;

  final Sprite? _rockSprite;

  final List<Hazard> _hazards = [];
  double _spawnTimer = 0.0;
  double _spawnInterval = 1.8; // seconds between spawns (tuned from 1.5 for better gameplay)
  final math.Random _rand = math.Random();

  /// Enable/disable hazard spawning and collision (e.g., for demo mode)
  bool enabled = true;

  /// Demo mode increases spawn rate for visual impact
  bool _demoMode = false;
  bool get demoMode => _demoMode;
  set demoMode(bool value) {
    _demoMode = value;
    _spawnInterval = value ? 0.6 : 1.8; // Much faster spawning in demo (updated base interval)
  }

  /// Called manually from LanderGame.update(dt)
  void step(double dt) {
    // ALWAYS update existing hazards (even if spawning is disabled)
    // This fixes the flashing bug - hazards keep moving even when spawning is disabled
    for (final h in _hazards) {
      h.update(dt);
    }

    // Only spawn new hazards if enabled
    if (enabled) {
      // Move spawn timer forward
      _spawnTimer += dt;
      if (_spawnTimer >= _spawnInterval) {
        _spawnTimer -= _spawnInterval; // Maintain timing accuracy instead of resetting to 0
        _spawnHazard();
      }
    }

    // Remove hazards that fell below ground
    _hazards.removeWhere((h) => h.position.y > groundY + 50);
  }

  /// Spawn a new falling rock somewhere near top
  void _spawnHazard() {
    final spawnX = _rand.nextDouble() * (gameRefSize.x - 40) + 20;
    final spawnY = -40 + _rand.nextDouble() * 20; // slightly offscreen

    // Tuned horizontal and vertical speeds for better gameplay
    final vx = (_rand.nextDouble() * 50 - 25); // -25..25 (reduced from -30..30)
    final vy = 100 + _rand.nextDouble() * 50;  // 100..150 (slower than 120..160)

    final hazard = Hazard(
      startPos: Vector2(spawnX, spawnY),
      velocity: Vector2(vx, vy),
      rockSprite: _rockSprite, // Pass sprite if loaded, null otherwise
    );

    _hazards.add(hazard);
  }

  /// Return true if any hazard hits the lander
  bool checkLanderCollision(Rect landerRect) {
    // Only check collision if hazards are enabled (prevents invisible collisions)
    if (!enabled) return false;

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
  /// Note: Always renders hazards regardless of enabled flag to prevent flashing/disappearing
  void renderAll(Canvas canvas) {
    // Render all hazards that exist, even if spawning/collision is disabled
    // This is the key fix - always render what exists
    for (final h in _hazards) {
      canvas.save();
      canvas.translate(h.position.x, h.position.y);
      h.render(canvas);
      canvas.restore();
    }
  }
}
