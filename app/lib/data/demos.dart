// lib/data/demos.dart
import 'package:flame/components.dart';
import 'dart:math' as math;

/// Keyframes drive a short demo landing. We interpolate between them.
class DemoKeyframe {
  final double t;            // seconds from start
  final Vector2 pos;         // world position (same units as your game)
  final Vector2 vel;         // velocity (optional, used for flame hinting)
  final double angle;        // radians
  final bool thrust;         // show flame during this segment?

  const DemoKeyframe({
    required this.t,
    required this.pos,
    required this.vel,
    required this.angle,
    required this.thrust,
  });
}

/// Stage 1: Basic straight landing
List<DemoKeyframe> _generateStage1Demo() {
  return [
    DemoKeyframe(t: 0.0,  pos: Vector2(200, 100), vel: Vector2(  0,  30), angle: 0.00, thrust: false),
    DemoKeyframe(t: 1.8,  pos: Vector2(200, 200), vel: Vector2(  0,  50), angle: 0.00, thrust: true ),
    DemoKeyframe(t: 3.5,  pos: Vector2(200, 320), vel: Vector2(  0,  35), angle: 0.00, thrust: false),
    DemoKeyframe(t: 5.0,  pos: Vector2(200, 420), vel: Vector2(  0,  25), angle: 0.00, thrust: true ),
    DemoKeyframe(t: 6.5,  pos: Vector2(200, 500), vel: Vector2(  0,  15), angle: 0.00, thrust: false),
    DemoKeyframe(t: 7.8,  pos: Vector2(200, 560), vel: Vector2(  0,   8), angle: 0.00, thrust: true ),
    DemoKeyframe(t: 9.0,  pos: Vector2(200, 590), vel: Vector2(  0,   2), angle: 0.00, thrust: false),
  ];
}

/// Stage 2: Show rotation control - tilt left, correct, tilt right, correct
List<DemoKeyframe> _generateStage2Demo() {
  return [
    DemoKeyframe(t: 0.0,  pos: Vector2(200, 100), vel: Vector2(  0,  30), angle: 0.00, thrust: false),
    DemoKeyframe(t: 1.5,  pos: Vector2(200, 180), vel: Vector2(  0,  45), angle: -0.35, thrust: false), // tilt left
    DemoKeyframe(t: 3.0,  pos: Vector2(200, 280), vel: Vector2(  0,  40), angle: 0.00, thrust: true),  // correct to upright
    DemoKeyframe(t: 4.5,  pos: Vector2(200, 380), vel: Vector2(  0,  35), angle: 0.30, thrust: false), // tilt right
    DemoKeyframe(t: 6.0,  pos: Vector2(200, 470), vel: Vector2(  0,  25), angle: 0.00, thrust: true),  // correct again
    DemoKeyframe(t: 7.5,  pos: Vector2(200, 540), vel: Vector2(  0,  12), angle: 0.00, thrust: true),
    DemoKeyframe(t: 9.0,  pos: Vector2(200, 590), vel: Vector2(  0,   2), angle: 0.00, thrust: false),
  ];
}

/// Stage 3: Same as Stage 1 (precision landing)
List<DemoKeyframe> _generateStage3Demo() {
  return _generateStage1Demo(); // Reuse Stage 1
}

/// Stage 4: Fuel-efficient landing - minimal thrust, longer coast periods
List<DemoKeyframe> _generateStage4Demo() {
  return [
    DemoKeyframe(t: 0.0,  pos: Vector2(200, 100), vel: Vector2(  0,  30), angle: 0.00, thrust: false),
    DemoKeyframe(t: 2.5,  pos: Vector2(200, 240), vel: Vector2(  0,  50), angle: 0.00, thrust: false), // long coast
    DemoKeyframe(t: 3.5,  pos: Vector2(200, 310), vel: Vector2(  0,  55), angle: 0.00, thrust: true),  // quick burst
    DemoKeyframe(t: 5.0,  pos: Vector2(200, 420), vel: Vector2(  0,  35), angle: 0.00, thrust: false), // coast again
    DemoKeyframe(t: 6.5,  pos: Vector2(200, 510), vel: Vector2(  0,  25), angle: 0.00, thrust: true),  // final burst
    DemoKeyframe(t: 8.0,  pos: Vector2(200, 570), vel: Vector2(  0,   8), angle: 0.00, thrust: true),
    DemoKeyframe(t: 9.5,  pos: Vector2(200, 590), vel: Vector2(  0,   2), angle: 0.00, thrust: false),
  ];
}

/// Stage 5: Hazard avoidance - show lateral dodging movement
List<DemoKeyframe> _generateStage5Demo() {
  return [
    DemoKeyframe(t: 0.0,  pos: Vector2(200, 100), vel: Vector2(  0,  30), angle: 0.00, thrust: false),
    DemoKeyframe(t: 1.5,  pos: Vector2(180, 180), vel: Vector2(-10,  40), angle: -0.15, thrust: true),  // dodge left
    DemoKeyframe(t: 3.0,  pos: Vector2(200, 280), vel: Vector2(  5,  35), angle: 0.10, thrust: false), // drift back
    DemoKeyframe(t: 4.5,  pos: Vector2(220, 360), vel: Vector2( 10,  30), angle: 0.15, thrust: true),  // dodge right
    DemoKeyframe(t: 6.0,  pos: Vector2(200, 460), vel: Vector2(  0,  25), angle: 0.00, thrust: false), // center again
    DemoKeyframe(t: 7.5,  pos: Vector2(200, 540), vel: Vector2(  0,  12), angle: 0.00, thrust: true),
    DemoKeyframe(t: 9.0,  pos: Vector2(200, 590), vel: Vector2(  0,   2), angle: 0.00, thrust: false),
  ];
}

/// Stage 6: Wind compensation - tilt against wind to stay centered
List<DemoKeyframe> _generateStage6Demo() {
  // Simulating fighting right-pushing wind (windX=40)
  return [
    DemoKeyframe(t: 0.0,  pos: Vector2(200, 100), vel: Vector2(  0,  30), angle: 0.00, thrust: false),
    DemoKeyframe(t: 1.5,  pos: Vector2(200, 180), vel: Vector2(  0,  40), angle: -0.25, thrust: true),  // tilt left to fight wind
    DemoKeyframe(t: 3.5,  pos: Vector2(200, 300), vel: Vector2(  0,  35), angle: -0.20, thrust: false), // maintain tilt
    DemoKeyframe(t: 5.0,  pos: Vector2(200, 410), vel: Vector2(  0,  28), angle: -0.15, thrust: true),  // keep compensating
    DemoKeyframe(t: 6.5,  pos: Vector2(200, 500), vel: Vector2(  0,  18), angle: -0.10, thrust: false),
    DemoKeyframe(t: 7.8,  pos: Vector2(200, 560), vel: Vector2(  0,   8), angle: 0.00, thrust: true),  // level out for landing
    DemoKeyframe(t: 9.0,  pos: Vector2(200, 590), vel: Vector2(  0,   2), angle: 0.00, thrust: false),
  ];
}

/// Stage 7: Night landing - slower, more careful approach with frequent corrections
List<DemoKeyframe> _generateStage7Demo() {
  return [
    DemoKeyframe(t: 0.0,  pos: Vector2(200, 100), vel: Vector2(  0,  25), angle: 0.00, thrust: false),
    DemoKeyframe(t: 2.0,  pos: Vector2(200, 180), vel: Vector2(  0,  35), angle: 0.00, thrust: true),  // gentle start
    DemoKeyframe(t: 3.5,  pos: Vector2(200, 260), vel: Vector2(  0,  30), angle: 0.00, thrust: false),
    DemoKeyframe(t: 5.0,  pos: Vector2(200, 350), vel: Vector2(  0,  25), angle: 0.00, thrust: true),  // careful descent
    DemoKeyframe(t: 6.5,  pos: Vector2(200, 440), vel: Vector2(  0,  20), angle: 0.00, thrust: false),
    DemoKeyframe(t: 8.0,  pos: Vector2(200, 520), vel: Vector2(  0,  12), angle: 0.00, thrust: true),  // very slow final
    DemoKeyframe(t: 9.5,  pos: Vector2(200, 570), vel: Vector2(  0,   5), angle: 0.00, thrust: true),  // extra careful
    DemoKeyframe(t: 11.0, pos: Vector2(200, 590), vel: Vector2(  0,   1), angle: 0.00, thrust: false), // ultra soft
  ];
}

/// Map of all stage demos
final Map<int, List<DemoKeyframe>> demoByStage = {
  1: _generateStage1Demo(),
  2: _generateStage2Demo(),
  3: _generateStage3Demo(),
  4: _generateStage4Demo(),
  5: _generateStage5Demo(),
  6: _generateStage6Demo(),
  7: _generateStage7Demo(),
};
