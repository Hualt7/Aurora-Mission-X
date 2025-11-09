import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';

/// Wind Particle System Component
/// Renders visible wind particles that move horizontally to show wind direction and strength
class WindParticles extends Component {
  final Random _random = Random();
  final List<WindParticle> _particles = [];

  double windStrength = 0.0; // -1.0 to 1.0 (negative = left, positive = right)

  // Configuration
  static const int maxParticles = 80;
  static const double spawnInterval = 0.08; // seconds between spawns
  double _spawnTimer = 0.0;

  // Visual area
  double screenWidth = 800;
  double screenHeight = 600;

  WindParticles();

  @override
  void update(double dt) {
    super.update(dt);

    // Only show particles if there's wind
    if (windStrength.abs() < 0.05) {
      _particles.clear();
      return;
    }

    // Spawn new particles
    _spawnTimer += dt;
    if (_spawnTimer >= spawnInterval && _particles.length < maxParticles) {
      _spawnTimer = 0.0;
      _spawnParticle();
    }

    // Update existing particles
    for (final particle in List.from(_particles)) {
      particle.update(dt, windStrength);

      // Remove if off-screen or faded
      if (particle.isExpired(screenWidth, screenHeight)) {
        _particles.remove(particle);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    for (final particle in _particles) {
      particle.render(canvas);
    }
  }

  void _spawnParticle() {
    // Spawn from left or right edge based on wind direction
    final spawnFromLeft = windStrength > 0;

    final x = spawnFromLeft
        ? -20.0
        : screenWidth + 20.0;

    final y = _random.nextDouble() * screenHeight;

    _particles.add(WindParticle(
      position: Vector2(x, y),
      length: 15.0 + _random.nextDouble() * 25.0,
      thickness: 1.0 + _random.nextDouble() * 1.5,
      opacity: 0.3 + _random.nextDouble() * 0.4,
      speedVariation: 0.8 + _random.nextDouble() * 0.4,
    ));
  }

  /// Update screen dimensions
  void updateScreenSize(double width, double height) {
    screenWidth = width;
    screenHeight = height;
  }
}

/// Individual wind particle (streak/line)
class WindParticle {
  Vector2 position;
  final double length;
  final double thickness;
  final double opacity;
  final double speedVariation;

  double lifetime = 0.0;
  static const double maxLifetime = 4.0;

  WindParticle({
    required this.position,
    required this.length,
    required this.thickness,
    required this.opacity,
    required this.speedVariation,
  });

  void update(double dt, double windStrength) {
    lifetime += dt;

    // Move horizontally based on wind strength
    final baseSpeed = 120.0; // pixels per second
    final speed = baseSpeed * windStrength.abs() * speedVariation;
    final direction = windStrength > 0 ? 1.0 : -1.0;

    position.x += speed * direction * dt;

    // Slight vertical drift for realism
    position.y += (speedVariation - 1.0) * 15.0 * dt;
  }

  void render(Canvas canvas) {
    final fadeIn = (lifetime / 0.3).clamp(0.0, 1.0);
    final fadeOut = ((maxLifetime - lifetime) / 0.5).clamp(0.0, 1.0);
    final alpha = (opacity * fadeIn * fadeOut * 255).toInt();

    if (alpha <= 0) return;

    final paint = Paint()
      ..color = Color.fromARGB(alpha, 200, 220, 255)
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Draw horizontal streak
    canvas.drawLine(
      Offset(position.x, position.y),
      Offset(position.x + length * (position.x < 0 ? 1 : -1), position.y),
      paint,
    );
  }

  bool isExpired(double screenWidth, double screenHeight) {
    if (lifetime >= maxLifetime) return true;
    if (position.x < -100 || position.x > screenWidth + 100) return true;
    if (position.y < -50 || position.y > screenHeight + 50) return true;
    return false;
  }
}
