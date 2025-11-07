import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

/// Astronaut component for rescue missions
class RescueAstronaut extends PositionComponent {
  RescueAstronaut({
    required Vector2 position,
    required this.onRescue,
  }) : super(
          position: position,
          size: Vector2.all(35),
          anchor: Anchor.center,
        );

  final void Function(RescueAstronaut) onRescue;

  bool _rescued = false;
  double _elapsedTime = 0;
  double _rescueAnimation = 0;

  // Floating animation
  double _floatOffset = 0;
  final double _floatAmplitude = 8;
  final double _floatSpeed = 1.5;

  // Waving animation
  double _waveAngle = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsedTime += dt;

    if (_rescued) {
      // Animate rescue
      _rescueAnimation += dt * 2;
      if (_rescueAnimation >= 1.0) {
        removeFromParent();
      }
      return;
    }

    // Floating animation
    _floatOffset = math.sin(_elapsedTime * _floatSpeed) * _floatAmplitude;

    // Waving animation
    _waveAngle = math.sin(_elapsedTime * 3) * 0.3;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (_rescued) {
      _renderRescueEffect(canvas);
      return;
    }

    final center = size / 2;

    // Draw SOS signal (pulsing)
    final sosOpacity = 0.5 + math.sin(_elapsedTime * 4) * 0.5;
    final sosPaint = Paint()
      ..color = Colors.red.withOpacity(sosOpacity);

    canvas.drawCircle(
      Offset(center.x, center.y + _floatOffset - 20),
      15,
      sosPaint,
    );

    // Draw astronaut body (simplified)
    final bodyPaint = Paint()..color = Colors.white;

    // Helmet
    canvas.drawCircle(
      Offset(center.x, center.y + _floatOffset),
      12,
      bodyPaint,
    );

    // Visor
    final visorPaint = Paint()..color = const Color(0xFF00E0FF).withOpacity(0.6);
    canvas.drawCircle(
      Offset(center.x, center.y + _floatOffset),
      8,
      visorPaint,
    );

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.x, center.y + _floatOffset + 15),
          width: 16,
          height: 20,
        ),
        const Radius.circular(4),
      ),
      bodyPaint,
    );

    // Waving arm
    canvas.save();
    canvas.translate(center.x + 8, center.y + _floatOffset + 8);
    canvas.rotate(_waveAngle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 12, 4),
        const Radius.circular(2),
      ),
      bodyPaint,
    );
    canvas.restore();

    // Draw "SOS" text
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'SOS',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.red.withOpacity(sosOpacity),
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.x - textPainter.width / 2,
        center.y + _floatOffset - 25,
      ),
    );
  }

  void _renderRescueEffect(Canvas canvas) {
    final center = size / 2;
    final progress = _rescueAnimation;

    // Expanding circle
    final expandPaint = Paint()
      ..color = Colors.green.withOpacity(1 - progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * (1 - progress);

    canvas.drawCircle(
      Offset(center.x, center.y),
      size.x / 2 * (1 + progress * 3),
      expandPaint,
    );

    // Fading astronaut
    final opacity = 1 - progress;
    final bodyPaint = Paint()..color = Colors.white.withOpacity(opacity);

    canvas.drawCircle(
      Offset(center.x, center.y),
      12,
      bodyPaint,
    );
  }

  /// Trigger rescue animation
  void rescue() {
    if (_rescued) return;
    _rescued = true;
    onRescue(this);
    _spawnRescueParticles();
  }

  void _spawnRescueParticles() {
    // Create particle effect on rescue
    final particleComponent = ParticleSystemComponent(
      particle: Particle.generate(
        count: 30,
        lifespan: 1.0,
        generator: (i) {
          final angle = (i / 30) * math.pi * 2;
          final speed = 50 + math.Random().nextDouble() * 150;
          return AcceleratedParticle(
            acceleration: Vector2(0, -50),
            speed: Vector2(
              math.cos(angle) * speed,
              math.sin(angle) * speed,
            ),
            position: position.clone(),
            child: CircleParticle(
              radius: 2 + math.Random().nextDouble() * 4,
              paint: Paint()..color = Colors.green,
            ),
          );
        },
      ),
      position: position.clone(),
    );

    parent?.add(particleComponent);
  }

  /// Check collision with another component
  bool checkCollision(PositionComponent other) {
    if (_rescued) return false;

    final distance = position.distanceTo(other.position);
    final collisionRadius = (size.x / 2) + (other.size.x / 2);
    return distance < collisionRadius;
  }
}

/// Manager for rescue missions
class RescueManager extends Component {
  RescueManager({
    required this.astronautPositions,
    required this.onRescue,
    required this.onAllRescued,
  });

  final List<Vector2> astronautPositions;
  final void Function(int index) onRescue;
  final void Function() onAllRescued;

  final List<RescueAstronaut> _astronauts = [];
  int _rescuedCount = 0;

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // Create astronauts at specified positions
    for (int i = 0; i < astronautPositions.length; i++) {
      final astronaut = RescueAstronaut(
        position: astronautPositions[i],
        onRescue: (a) => _handleRescue(i),
      );
      parent?.add(astronaut);
      _astronauts.add(astronaut);
    }
  }

  void _handleRescue(int index) {
    _rescuedCount++;
    onRescue(index);

    if (_rescuedCount >= astronautPositions.length) {
      onAllRescued();
    }
  }

  /// Check collisions with a component
  void checkCollisions(PositionComponent other) {
    for (final astronaut in _astronauts) {
      if (astronaut.checkCollision(other)) {
        astronaut.rescue();
      }
    }
  }

  int get totalAstronauts => astronautPositions.length;
  int get rescuedCount => _rescuedCount;
  bool get allRescued => _rescuedCount >= astronautPositions.length;
}
