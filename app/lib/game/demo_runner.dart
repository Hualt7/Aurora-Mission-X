// lib/game/demo_runner.dart
import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import '../data/demos.dart';

typedef PosSetter = void Function(Vector2 p);
typedef AngleSetter = void Function(double a);
typedef FlameSetter = void Function(bool show);

class DemoRunner extends Component {
  DemoRunner({
    required this.stage,
    required this.setPosition,
    required this.setAngle,
    required this.setFlameVisible,
    this.onFinished,
  });

  final int stage;
  final PosSetter setPosition;
  final AngleSetter setAngle;
  final FlameSetter setFlameVisible;
  final VoidCallback? onFinished;
  
  // Callback to check if fuel is available before showing flame
  bool Function()? checkFuelAvailable;

  late final List<DemoKeyframe> _kf = List.of(demoByStage[stage] ?? const []);
  double _t = 0.0;
  bool _done = false;
  bool _noDemo = false;

  @override
  void update(double dt) {
    // If no demo available for this stage, finish immediately
    if (_kf.length < 2) {
      if (!_noDemo) {
        _noDemo = true;
        onFinished?.call();
      }
      return;
    }
    
    if (_done) return;
    _t += dt;

    // Find current segment
    int i = 0;
    while (i < _kf.length - 1 && _t > _kf[i + 1].t) i++;
    if (i >= _kf.length - 1) {
      // snap to last and finish
      setPosition(_kf.last.pos);
      setAngle(_kf.last.angle);
      setFlameVisible(false);
      _done = true;
      onFinished?.call();
      return;
    }

    final a = _kf[i];
    final b = _kf[i + 1];
    final segDur = (b.t - a.t).clamp(0.001, 999.0);
    final u = ((_t - a.t) / segDur).clamp(0.0, 1.0);

    setPosition(a.pos + (b.pos - a.pos) * u);
    setAngle(a.angle + (b.angle - a.angle) * u);
    
    // Flame hinting: show flame if either keyframe asks for it AND fuel is available
    final shouldShowFlame = (a.thrust || b.thrust);
    final hasFuel = checkFuelAvailable?.call() ?? true;
    setFlameVisible(shouldShowFlame && hasFuel);
  }

  void reset() {
    _t = 0.0;
    _done = false;
  }
}

