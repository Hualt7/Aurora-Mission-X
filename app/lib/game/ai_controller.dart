import 'package:flame/components.dart';
import 'dart:math' as math;

class LanderAIController {
  Vector2 velocity = Vector2.zero();
  double rotationAngle = 0.0;
  double angularVelocity = 0.0;
  double fuel = 100.0;
  bool hasLanded = false;
  bool hasCrashed = false;

  // Tuned PD parameters for better control
  final double maxTilt = 0.35; // ~20°
  final double vxMax = 120.0;
  final double vyMax = 140.0;

  // Lateral control - improved response and damping
  final double kx = 1.2, kvx = 1.6; // position gain, velocity damping
  // Vertical control - smoother descent
  final double ky = 1.5, kvy = 2.4; // position gain, velocity damping
  // Angular control - more stable rotation
  final double kAng = 3.0, kdAng = 1.5; // angle gain, angular velocity damping

  void updateAI({
    required double dt,
    required Vector2 landerPos,
    required Vector2 padPos,
    required double gravity,
  }) {
    if (hasLanded || hasCrashed) return;

    final target = Vector2(padPos.x + 40, padPos.y - 8); // pad center-top
    final center = landerPos + Vector2(20, 20); // center of 40×40 rect

    final dx = (target.x - center.x);
    final desiredVx = (kx * dx - kvx * velocity.x).clamp(-vxMax, vxMax);

    final dy = (target.y - center.y);
    final desiredVy = (ky * dy - kvy * velocity.y).clamp(-vyMax, vyMax);

    velocity.y += gravity * dt;

    final ax = (desiredVx - velocity.x) * 2.0;
    final ay = (desiredVy - velocity.y) * 2.2;
    velocity.x += ax * dt;
    velocity.y += ay * dt;

    final desiredAngle = (dx * 0.0025).clamp(-maxTilt, maxTilt);
    final rotCmd =
        kAng * (desiredAngle - rotationAngle) - kdAng * angularVelocity;
    angularVelocity += rotCmd * dt;
    rotationAngle += angularVelocity * dt;
  }
}

class PdInputs {
  bool thrust = false;
  double spin = 0.0; // negative: left, positive: right (radians/sec^2-ish)
}

class PdAutopilot {
  PdAutopilot({
    required this.getPadCenterX,
    required this.getPadTopY,
    required this.getWindX,
  });

  final double Function() getPadCenterX;
  final double Function() getPadTopY;
  final double Function() getWindX;

  // Tuned PD parameters for wind compensation and smoother landing
  final double targetVspd = -25; // aim a gentler descent near touchdown (was -30)
  final double kV = 0.018;       // vertical PD to set thrust (increased for better response)
  final double kX = 0.008;       // horizontal position correction -> rotation target (increased for wind)
  final double kA = 2.2;         // angle PD to achieve rotation target (more aggressive)

  PdInputs step({
    required Vector2 pos,
    required Vector2 vel,
    required double angle, // radians
  }) {
    final inputs = PdInputs();

    // --- Horizontal alignment: target the pad center
    final dx = getPadCenterX() - (pos.x + 20); // lander 40px wide
    final desiredAngle = (-dx * kX) - (getWindX() * 0.01);
    // clamp desired tilt to ~ +/- 15 degrees
    final maxTilt = 15 * math.pi / 180.0;
    final clampedAngle = desiredAngle.clamp(-maxTilt, maxTilt);

    // spin direction to reach desired angle
    final angleErr = clampedAngle - angle;
    inputs.spin = (angleErr * kA).clamp(-1.0, 1.0); // use as "spin intent"

    // --- Vertical: try to keep a slight negative VSPD above pad, then brake
    final vErr = targetVspd - vel.y;
    // more thrust when above pad; hard brake close to pad
    final isNearPad = (pos.y + 40) > (getPadTopY() - 120);
    final thrustDemand = (vErr * (isNearPad ? kV * 1.8 : kV));

    inputs.thrust = thrustDemand > 0.12; // simple threshold to fire main engine

    return inputs;
  }
}
