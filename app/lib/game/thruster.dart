import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'dart:math';
import 'dart:ui';

/// A tiny particle emitter that attaches to a lander and spawns
/// exhaust puffs while `active == true`. No image assets needed.
class Thruster extends PositionComponent {
  Thruster({
    this.spawnEvery = 0.035, // ~28 puffs/sec
    this.maxJitter = 3.0,
    this.baseSpeed = 220.0,
    this.spread = 0.22, // radians
    this.baseSize = 3.0,
  }) : _timer = 0;

  bool active = false;
  double spawnEvery;
  double _timer;
  final double maxJitter;
  final double baseSpeed;
  final double spread;
  final double baseSize;
  final _rand = Random();

  /// Call to toggle the thruster on/off.
  void setActive(bool v) => active = v;
  
  /// Check if thruster is currently active
  bool get isActive => active;

  @override
  void update(double dt) {
    super.update(dt);
    if (!active) return;
    _timer += dt;
    while (_timer >= spawnEvery) {
      _timer -= spawnEvery;
      _emitOne();
    }
  }

  void _emitOne() {
    // Emit relative to this component's local coords (we're a child of the lander).
    final dir = Vector2(0, 1); // emit downward in local space
    // Add a small angle jitter cone
    final ang = (_rand.nextDouble() - 0.5) * spread * 2;
    final rotated = dir..rotate(ang);

    final speed = baseSpeed * (0.85 + _rand.nextDouble() * 0.3);
    final life = 0.20 + _rand.nextDouble() * 0.12;
    final size = baseSize * (0.85 + _rand.nextDouble() * 0.4);
    final startOpacity = 0.85;
    final endOpacity = 0.0;

    final puff = AcceleratedParticle(
      acceleration: rotated * -40, // curve a bit
      speed: rotated * speed,
      lifespan: life,
      // Start near the nozzle with a small random jitter
      position: Vector2(
        (_rand.nextDouble() - 0.5) * maxJitter,
        (_rand.nextDouble() - 0.5) * maxJitter,
      ),
      child: ComputedParticle(
        renderer: (canvas, particle) {
          final t = particle.progress; // 0..1
          final r = size * (1.0 + 1.5 * t); // grow a bit
          final paint = Paint()
            ..color = const Color(0xFF00E0FF)
                .withOpacity(startOpacity * (1 - t) + endOpacity * t);
          canvas.drawCircle(Offset.zero, r, paint);

          // warm core
          final core = Paint()
            ..color = const Color(0xFFFFE08A).withOpacity((1 - t) * 0.7);
          canvas.drawCircle(Offset.zero, r * 0.4, core);
        },
      ),
    );

    add(ParticleSystemComponent(particle: puff));
  }
}

