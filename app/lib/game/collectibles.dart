import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
import '../models/power_up.dart';

/// Collectible power-up component
class Collectible extends PositionComponent {
  Collectible({
    required this.powerUpType,
    required Vector2 position,
    required this.onCollect,
  }) : super(
          position: position,
          size: Vector2.all(40),
          anchor: Anchor.center,
        ) {
    config = PowerUpConfig.getConfig(powerUpType);
  }

  final PowerUpType powerUpType;
  final void Function(Collectible) onCollect;

  late PowerUpConfig config;
  double _elapsedTime = 0;
  bool _collected = false;
  double _collectAnimation = 0;

  // Floating animation
  double _floatOffset = 0;
  final double _floatAmplitude = 10;
  final double _floatSpeed = 2;

  // Rotation animation
  double _rotationAngle = 0;
  final double _rotationSpeed = 1;

  // Pulsing glow
  double _glowIntensity = 0.5;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsedTime += dt;

    if (_collected) {
      // Animate collection
      _collectAnimation += dt * 3;
      if (_collectAnimation >= 1.0) {
        removeFromParent();
      }
      return;
    }

    // Floating animation
    _floatOffset = math.sin(_elapsedTime * _floatSpeed) * _floatAmplitude;

    // Rotation animation
    _rotationAngle = _elapsedTime * _rotationSpeed;

    // Pulsing glow
    _glowIntensity = 0.5 + math.sin(_elapsedTime * 3) * 0.3;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (_collected) {
      _renderCollectionEffect(canvas);
      return;
    }

    final center = size / 2;
    final radius = size.x / 2;

    // Draw glow
    final glowPaint = Paint()
      ..color = _getColorForType().withOpacity(_glowIntensity * 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    canvas.drawCircle(
      Offset(center.x, center.y + _floatOffset),
      radius * 1.5,
      glowPaint,
    );

    // Draw outer ring (rotating)
    canvas.save();
    canvas.translate(center.x, center.y + _floatOffset);
    canvas.rotate(_rotationAngle);
    canvas.translate(-center.x, -center.y);

    final ringPaint = Paint()
      ..color = _getColorForType()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(
      Offset(center.x, center.y),
      radius * 0.9,
      ringPaint,
    );

    canvas.restore();

    // Draw inner circle
    final circlePaint = Paint()
      ..color = _getColorForType().withOpacity(0.3);

    canvas.drawCircle(
      Offset(center.x, center.y + _floatOffset),
      radius * 0.7,
      circlePaint,
    );

    // Draw emoji
    final textPainter = TextPainter(
      text: TextSpan(
        text: config.emoji,
        style: const TextStyle(
          fontSize: 24,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.x - textPainter.width / 2,
        center.y + _floatOffset - textPainter.height / 2,
      ),
    );
  }

  void _renderCollectionEffect(Canvas canvas) {
    final center = size / 2;
    final progress = _collectAnimation;

    // Expanding circle
    final expandPaint = Paint()
      ..color = _getColorForType().withOpacity(1 - progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * (1 - progress);

    canvas.drawCircle(
      Offset(center.x, center.y),
      size.x / 2 * (1 + progress * 2),
      expandPaint,
    );

    // Shrinking emoji
    final scale = 1 + progress * 2;
    final opacity = 1 - progress;

    final textPainter = TextPainter(
      text: TextSpan(
        text: config.emoji,
        style: TextStyle(
          fontSize: 24 * scale,
          color: Colors.white.withOpacity(opacity),
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.x - textPainter.width / 2,
        center.y - textPainter.height / 2,
      ),
    );
  }

  Color _getColorForType() {
    switch (powerUpType) {
      case PowerUpType.fuelCanister:
        return const Color(0xFF00FF88); // Green
      case PowerUpType.shield:
        return const Color(0xFF00B8FF); // Blue
      case PowerUpType.scoreMultiplier:
        return const Color(0xFFFFD700); // Gold
      case PowerUpType.slowMotion:
        return const Color(0xFFFF00FF); // Magenta
    }
  }

  /// Trigger collection animation
  void collect() {
    if (_collected) return;
    _collected = true;
    onCollect(this);
    _spawnCollectionParticles();
  }

  void _spawnCollectionParticles() {
    // Create particle effect on collection
    final particleComponent = ParticleSystemComponent(
      particle: Particle.generate(
        count: 20,
        lifespan: 0.8,
        generator: (i) {
          final angle = (i / 20) * math.pi * 2;
          final speed = 50 + math.Random().nextDouble() * 100;
          return AcceleratedParticle(
            acceleration: Vector2(0, 100),
            speed: Vector2(
              math.cos(angle) * speed,
              math.sin(angle) * speed,
            ),
            position: position.clone(),
            child: CircleParticle(
              radius: 2 + math.Random().nextDouble() * 3,
              paint: Paint()..color = _getColorForType(),
            ),
          );
        },
      ),
      position: position.clone(),
    );

    parent?.add(particleComponent);
  }

  /// Check collision with another component
  /// Fixed collision detection: properly considers the actual position and size
  bool checkCollision(PositionComponent other) {
    if (_collected) return false;

    // Calculate center points for both objects
    final thisCenter = position + (size / 2);
    final otherCenter = other.position + (other.size / 2);

    // Use center-to-center distance for circular collision
    final distance = thisCenter.distanceTo(otherCenter);

    // Collision radius is the sum of half-sizes (treating as circles)
    // Slightly reduced for better gameplay feel (0.8 factor)
    final collisionRadius = (size.x / 2 + other.size.x / 2) * 0.8;

    return distance < collisionRadius;
  }
}

/// Manager for spawning and managing collectibles
class CollectibleManager extends Component {
  CollectibleManager({
    required this.gameSize,
    required this.onCollect,
    this.spawnInterval = 15.0, // Spawn every 15 seconds
    this.maxCollectibles = 3,
  });

  final Vector2 gameSize;
  final void Function(PowerUpType) onCollect;
  final double spawnInterval;
  final int maxCollectibles;

  double _timeSinceLastSpawn = 0;
  final List<Collectible> _activeCollectibles = [];
  final math.Random _random = math.Random();

  @override
  void update(double dt) {
    super.update(dt);

    _timeSinceLastSpawn += dt;

    // Spawn new collectible if needed
    if (_timeSinceLastSpawn >= spawnInterval &&
        _activeCollectibles.length < maxCollectibles) {
      _spawnRandomCollectible();
      _timeSinceLastSpawn = 0;
    }

    // Clean up collected items
    _activeCollectibles.removeWhere((c) => c.isRemoving);
  }

  void _spawnRandomCollectible() {
    // Random position in upper half of screen
    final x = 50 + _random.nextDouble() * (gameSize.x - 100);
    final y = 50 + _random.nextDouble() * (gameSize.y * 0.4);

    // Random power-up type
    final types = PowerUpType.values;
    final type = types[_random.nextInt(types.length)];

    final collectible = Collectible(
      powerUpType: type,
      position: Vector2(x, y),
      onCollect: _handleCollect,
    );

    parent?.add(collectible);
    _activeCollectibles.add(collectible);
  }

  void _handleCollect(Collectible collectible) {
    onCollect(collectible.powerUpType);
    _activeCollectibles.remove(collectible);
  }

  /// Check collisions with a component
  void checkCollisions(PositionComponent other) {
    for (final collectible in _activeCollectibles) {
      if (collectible.checkCollision(other)) {
        collectible.collect();
      }
    }
  }

  /// Clear all collectibles
  void clearAll() {
    for (final collectible in _activeCollectibles) {
      collectible.removeFromParent();
    }
    _activeCollectibles.clear();
  }
}

/// Visual flash effect overlay component for power-up collection
class CollectionFlashOverlay extends Component {
  CollectionFlashOverlay({
    required this.color,
    required this.gameSize,
    this.duration = 0.3,
  });

  final Color color;
  final Vector2 gameSize;
  final double duration;

  double _elapsed = 0;
  double _opacity = 0.4;

  @override
  void update(double dt) {
    super.update(dt);

    _elapsed += dt;

    // Fade out
    _opacity = 0.4 * (1 - (_elapsed / duration));

    if (_elapsed >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw fullscreen flash
    final paint = Paint()
      ..color = color.withOpacity(_opacity)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, gameSize.x, gameSize.y),
      paint,
    );
  }
}
