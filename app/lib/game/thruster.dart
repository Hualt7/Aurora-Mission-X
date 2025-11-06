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

  // Dynamic thrust intensity (0.0 to 1.0)
  double thrustIntensity = 1.0;

  /// Call to toggle the thruster on/off.
  void setActive(bool v) => active = v;

  /// Set thrust intensity (0.0 = minimal, 1.0 = maximum)
  void setIntensity(double intensity) {
    thrustIntensity = intensity.clamp(0.0, 1.0);
  }

  /// Check if thruster is currently active
  bool get isActive => active;

  @override
  void update(double dt) {
    super.update(dt);
    if (!active) return;
    _timer += dt;

    // Adjust spawn rate based on intensity (higher intensity = more particles)
    final adjustedSpawnEvery = spawnEvery / (0.5 + thrustIntensity * 0.5);

    while (_timer >= adjustedSpawnEvery) {
      _timer -= adjustedSpawnEvery;
      _emitOne();
    }
  }

  void _emitOne() {
    // Emit relative to this component's local coords (we're a child of the lander).
    final dir = Vector2(0, 1); // emit downward in local space
    // Add a small angle jitter cone
    final ang = (_rand.nextDouble() - 0.5) * spread * 2;
    final rotated = dir..rotate(ang);

    // Scale particle properties based on thrust intensity
    final intensityScale = 0.6 + thrustIntensity * 0.4; // 0.6 to 1.0 range
    final speed = baseSpeed * intensityScale * (0.85 + _rand.nextDouble() * 0.3);
    final life = (0.20 + _rand.nextDouble() * 0.12) * (0.8 + thrustIntensity * 0.2);
    final size = baseSize * intensityScale * (0.85 + _rand.nextDouble() * 0.4);
    final startOpacity = 0.7 + thrustIntensity * 0.15; // Brighter at higher intensity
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

          // Color varies with intensity: more cyan at low, more orange at high
          final cyanAmount = 1.0 - thrustIntensity * 0.3;
          final orangeAmount = thrustIntensity;

          final paint = Paint()
            ..color = Color.lerp(
              const Color(0xFF00E0FF), // Cyan
              const Color(0xFFFF8C00), // Orange
              orangeAmount * 0.4,
            )!.withOpacity(startOpacity * (1 - t) + endOpacity * t);
          canvas.drawCircle(Offset.zero, r, paint);

          // warm core - brighter and larger at higher intensity
          final coreOpacity = (1 - t) * (0.5 + thrustIntensity * 0.3);
          final core = Paint()
            ..color = const Color(0xFFFFE08A).withOpacity(coreOpacity);
          canvas.drawCircle(Offset.zero, r * (0.3 + thrustIntensity * 0.2), core);
        },
      ),
    );

    add(ParticleSystemComponent(particle: puff));
  }
}

