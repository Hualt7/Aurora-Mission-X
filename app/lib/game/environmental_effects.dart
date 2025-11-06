import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'dart:math';
import 'dart:ui';

/// Dust cloud particle effect that spawns on landing
class DustCloud extends PositionComponent {
  DustCloud({
    required Vector2 position,
    required double intensity, // 0.0 to 1.0
  }) : _intensity = intensity {
    this.position = position;
    priority = -1; // Render below lander
  }

  final double _intensity;
  final _rand = Random();
  bool _spawned = false;

  @override
  void update(double dt) {
    super.update(dt);
    if (!_spawned) {
      _spawnDustBurst();
      _spawned = true;
    }
  }

  void _spawnDustBurst() {
    // Number of particles based on intensity
    final particleCount = (15 + _intensity * 25).toInt();

    for (int i = 0; i < particleCount; i++) {
      final angle = _rand.nextDouble() * pi * 2;
      final speed = 40.0 + _rand.nextDouble() * 60.0 * _intensity;
      final direction = Vector2(cos(angle), sin(angle) - 0.3); // Slight upward bias

      final life = 0.4 + _rand.nextDouble() * 0.3;
      final size = 2.0 + _rand.nextDouble() * 3.0 * _intensity;

      final particle = AcceleratedParticle(
        acceleration: Vector2(0, -30), // Float upward slightly
        speed: direction * speed,
        lifespan: life,
        position: Vector2(
          (_rand.nextDouble() - 0.5) * 20,
          (_rand.nextDouble() - 0.5) * 5,
        ),
        child: ComputedParticle(
          renderer: (canvas, particle) {
            final t = particle.progress;
            final r = size * (1.0 + 2.0 * t); // Expand
            final opacity = (1 - t) * (0.3 + _intensity * 0.2);

            // Dust color - grayish brown
            final paint = Paint()
              ..color = const Color(0xFF8B7355).withOpacity(opacity);
            canvas.drawCircle(Offset.zero, r, paint);
          },
        ),
      );

      add(ParticleSystemComponent(particle: particle));
    }

    // Auto-remove after all particles die
    Future.delayed(const Duration(milliseconds: 800), () {
      removeFromParent();
    });
  }
}

/// Meteor shower ambient effect
class MeteorShower extends Component {
  MeteorShower({
    required this.gameSize,
    this.spawnInterval = 3.0, // seconds between meteors
  }) : _timer = 0;

  final Vector2 gameSize;
  final double spawnInterval;
  double _timer;
  final _rand = Random();

  @override
  void update(double dt) {
    super.update(dt);
    _timer += dt;

    if (_timer >= spawnInterval) {
      _timer = 0;
      _spawnMeteor();
    }
  }

  void _spawnMeteor() {
    // Random starting position at top of screen
    final startX = _rand.nextDouble() * gameSize.x;
    final startY = -20.0;

    // Diagonal downward trajectory
    final angle = pi / 3 + _rand.nextDouble() * pi / 6; // 60-90 degrees
    final speed = 200.0 + _rand.nextDouble() * 150.0;
    final direction = Vector2(cos(angle), sin(angle));

    final life = 1.5 + _rand.nextDouble() * 1.0;
    final tailLength = 30.0 + _rand.nextDouble() * 20.0;

    final meteor = _MeteorParticle(
      position: Vector2(startX, startY),
      direction: direction,
      speed: speed,
      life: life,
      tailLength: tailLength,
    );

    add(meteor);
  }
}

/// Individual meteor particle component
class _MeteorParticle extends PositionComponent {
  _MeteorParticle({
    required Vector2 position,
    required this.direction,
    required this.speed,
    required this.life,
    required this.tailLength,
  }) {
    this.position = position;
    priority = -10; // Render in background
  }

  final Vector2 direction;
  final double speed;
  final double life;
  final double tailLength;
  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;

    // Move meteor
    position += direction * speed * dt;

    // Remove when lifespan expires
    if (_age >= life) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (_age >= life) return;

    // Fade in and out
    final fadeIn = (_age / 0.2).clamp(0.0, 1.0);
    final fadeOut = ((life - _age) / 0.3).clamp(0.0, 1.0);
    final alpha = (fadeIn * fadeOut * 180).toInt().clamp(0, 255);

    // Draw meteor tail with gradient
    final tailEnd = position - direction * tailLength;
    final paint = Paint()
      ..shader = Gradient.linear(
        Offset(position.x, position.y),
        Offset(tailEnd.x, tailEnd.y),
        [
          Color.fromARGB(alpha, 255, 200, 100), // Orange-yellow head
          Color.fromARGB((alpha * 0.5).toInt(), 255, 100, 50), // Red-orange middle
          Color.fromARGB(0, 255, 100, 50), // Fade to transparent
        ],
      )
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(position.x, position.y),
      Offset(tailEnd.x, tailEnd.y),
      paint,
    );

    // Draw bright meteor head
    final headPaint = Paint()
      ..color = Color.fromARGB((alpha * 1.2).toInt().clamp(0, 255), 255, 255, 200);
    canvas.drawCircle(Offset(position.x, position.y), 2.5, headPaint);
  }
}
