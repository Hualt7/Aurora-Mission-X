import 'package:flame/components.dart';
import 'dart:math' as math;

class LanderAIController {
  Vector2 velocity = Vector2.zero();
  double rotationAngle = 0.0;
  double angularVelocity = 0.0;
  double fuel = 100.0;
  bool hasLanded = false;
  bool hasCrashed = false;

  final double maxTilt = 0.35; // ~20°
  final double vxMax = 120.0;
  final double vyMax = 140.0;

  final double kx = 0.8, kvx = 1.2; // lateral control
  final double ky = 1.2, kvy = 2.0; // vertical control
  final double kAng = 2.5, kdAng = 1.2;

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
