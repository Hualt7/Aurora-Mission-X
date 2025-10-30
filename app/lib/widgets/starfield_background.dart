import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class StarfieldBackground extends StatefulWidget {
  const StarfieldBackground({
    super.key,
    this.starCount = 120,
    this.twinkle = true,
  });

  final int starCount;
  final bool twinkle;

  @override
  State<StarfieldBackground> createState() => _StarfieldBackgroundState();
}

class _StarfieldBackgroundState extends State<StarfieldBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Star> _stars;
  final _rand = math.Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _stars = List.generate(
      widget.starCount,
      (_) => _Star(
        dx: _rand.nextDouble(),
        dy: _rand.nextDouble(),
        r: _rand.nextDouble() * 1.2 + 0.2,
        twinklePhase: _rand.nextDouble() * math.pi * 2,
        driftX: (_rand.nextDouble() - 0.5) * 0.015,
        driftY: (_rand.nextDouble() * 0.02) + 0.01,
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return CustomPaint(
            painter: _StarfieldPainter(
              stars: _stars,
              t: _ctrl.value,
              twinkle: widget.twinkle,
            ),
          );
        },
      ),
    );
  }
}

class _Star {
  _Star({
    required this.dx,
    required this.dy,
    required this.r,
    required this.twinklePhase,
    required this.driftX,
    required this.driftY,
  });

  double dx;
  double dy;
  double r;
  double twinklePhase;
  double driftX;
  double driftY;
}

class _StarfieldPainter extends CustomPainter {
  _StarfieldPainter({
    required this.stars,
    required this.t,
    required this.twinkle,
  });

  final List<_Star> stars;
  final double t;
  final bool twinkle;
  final _rand = math.Random();

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0A0F1A);
    canvas.drawRect(Offset.zero & size, bg);

    final glowRect = Rect.fromLTWH(0, 0, size.width, size.height * 0.8);
    final glowPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(size.width * 0.5, size.height * 0.18),
        size.width * 0.6,
        [
          const Color(0xFF0E1B2B).withOpacity(0.85),
          const Color(0xFF0A0F1A).withOpacity(0.0),
        ],
        [0.0, 1.0],
      );
    canvas.drawRect(glowRect, glowPaint);

    final starPaint = Paint()..style = PaintingStyle.fill;
    for (final s in stars) {
      s.dx += s.driftX * 0.5;
      s.dy += s.driftY * 0.5;

      if (s.dx < 0) s.dx += 1;
      if (s.dx > 1) s.dx -= 1;
      if (s.dy > 1) s.dy -= 1;

      final x = s.dx * size.width;
      final y = s.dy * size.height;

      double alpha = 0.7;
      if (twinkle) {
        final tw = 0.5 + 0.5 * math.sin((t * math.pi * 2) + s.twinklePhase);
        alpha = 0.35 + tw * 0.55;
      }

      starPaint.color = Colors.white.withOpacity(alpha);
      canvas.drawCircle(Offset(x, y), s.r, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) => true;
}
