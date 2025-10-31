import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker, TickerProviderStateMixin;

/// Subtle animated starfield that drifts slowly to feel "alive".
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({
    super.key,
    this.child,
    this.speed = 0.35, // was ~0.20–0.25; a touch faster feels better
  });

  final Widget? child;
  final double speed;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  double _tMs = 0.0; // elapsed time in milliseconds

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      setState(() {
        _tMs = elapsed.inMilliseconds.toDouble();
      });
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // tiny sine ease between 0.85x and 1.15x of the base speed
    final ease = 1.0 + 0.15 * math.sin(_tMs / 1400.0);
    final drift = widget.speed * ease;

    return CustomPaint(
      painter: _StarfieldPainter(drift: drift),
      child: widget.child,
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  _StarfieldPainter({required this.drift});

  final double drift;

  @override
  void paint(Canvas canvas, Size size) {
    // Draw gradient background
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [
        Color(0xFF0A0F1A),
        Color(0xFF111827),
        Color(0xFF0A0F1A),
      ],
      stops: const [0.0, 0.6, 1.0],
    );
    final paint = Paint()..shader = gradient.createShader(
      Rect.fromLTWH(0, 0, size.width, size.height),
    );
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) =>
      oldDelegate.drift != drift;
}
