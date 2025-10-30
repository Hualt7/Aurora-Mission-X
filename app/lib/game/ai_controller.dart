import 'package:flame/components.dart';
import 'dart:math' as math;

/// Simple controller to drive an AI lander using heuristic rules.
/// This controller only tracks physics/state; it does not render anything.
class LanderAIController {
  // Public state exposed to the game
  Vector2 velocity = Vector2.zero();
  double rotationAngle = 0.0; // radians
  double angularVelocity = 0.0; // radians/sec
  double fuel = 100.0; // percent
  bool hasLanded = false;
  bool hasCrashed = false;

  // Tunable parameters (kept simple on purpose)
  final double thrustForce = 260.0; // px/s^2 (slightly less than player)
  final double lateralNudge = 60.0; // px/s^2
  final double rotationAdjustSpeed = 1.5; // radians/sec toward 0
  final double maxRotationSpeed = 1.2; // radians/sec
  final double fuelConsumption = 18.0; // % per second when thrusting

  /// Step the AI logic and update physics state.
  /// gravity is acceleration in +Y (px/s^2).
  void updateAI({
    required double dt,
    required Vector2 landerPos,
    required Vector2 padPos,
    required double gravity,
  }) {
    if (hasLanded || hasCrashed) return;

    // 1) Rotate toward facing straight up (angle -> 0)
    if (rotationAngle < 0) {
      angularVelocity += rotationAdjustSpeed * dt;
    } else if (rotationAngle > 0) {
      angularVelocity -= rotationAdjustSpeed * dt;
    }
    angularVelocity = angularVelocity.clamp(
      -maxRotationSpeed,
      maxRotationSpeed,
    );
    rotationAngle += angularVelocity * dt;

    // 2) Horizontal nudge toward pad center
    final padCenterX = padPos.x + 40.0; // pad width is 80 in game
    if (landerPos.x + 20.0 < padCenterX) {
      // AI is left of the pad center: nudge right
      velocity.x += lateralNudge * dt;
    } else if (landerPos.x + 20.0 > padCenterX) {
      // AI is right: nudge left
      velocity.x -= lateralNudge * dt;
    }

    // 3) Gravity always applies
    velocity.y += gravity * dt;

    // 4) Upward thrust pulses if falling too fast
    bool thrusting = false;
    if (velocity.y > 120 && fuel > 0) {
      // Thrust straight up (use current rotation but we bias for near-0)
      final thrustX = -thrustForce * math.sin(rotationAngle);
      final thrustY = -thrustForce * math.cos(rotationAngle);
      velocity.x += thrustX * dt;
      velocity.y += thrustY * dt;
      fuel = (fuel - fuelConsumption * dt).clamp(0, 100);
      thrusting = true;
    }

    // 5) Mild horizontal damping for stability
    final frictionStrength = 3.0;
    velocity.x -= velocity.x * frictionStrength * dt;

    // When out of fuel, no more thrusting; just fall with gravity.
    // Flags (hasLanded/hasCrashed) are managed by the game based on collisions.
    // We keep them here so the game can stop updating the AI.
    // 'thrusting' is not exposed; it's purely internal for fuel consumption.
  }
}
