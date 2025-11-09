import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:math' as math;

/// Planetary Background Widget
/// Renders procedural planet surfaces (Mars, Moon, etc.) for different stages
class PlanetaryBackground extends StatelessWidget {
  final int stageId;

  const PlanetaryBackground({
    super.key,
    required this.stageId,
  });

  @override
  Widget build(BuildContext context) {
    // Only show planetary backgrounds for stages 7-14
    if (stageId < 7) {
      return const SizedBox.shrink();
    }

    return CustomPaint(
      painter: _getPlanetPainter(stageId),
      size: Size.infinite,
    );
  }

  CustomPainter _getPlanetPainter(int stage) {
    switch (stage) {
      case 7:
      case 8:
        return MarsSurfacePainter(); // Mars-like red desert
      case 9:
      case 10:
        return MoonSurfacePainter(); // Moon-like gray craters
      case 11:
      case 12:
        return JupiterMoonPainter(); // Icy moon (like Europa)
      case 13:
      case 14:
        return JustitiaSurfacePainter(); // Justitia's red organic surface
      default:
        return MarsSurfacePainter();
    }
  }
}

/// Mars Surface Painter - Red desert with dust
class MarsSurfacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Gradient from rust red to darker red
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF3D1308), // Dark space red
        const Color(0xFF8B4513), // Rust brown
        const Color(0xFFCD5C5C), // Indian red
        const Color(0xFFB22222), // Firebrick red
      ],
      stops: const [0.0, 0.3, 0.7, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Offset.zero & size, paint);

    // Add some textured noise for Mars dust
    _drawMarsianDust(canvas, size);
  }

  void _drawMarsianDust(Canvas canvas, Size size) {
    final random = math.Random(42); // Seed for consistency
    final paint = Paint()
      ..color = const Color(0xFFD2691E).withOpacity(0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    for (int i = 0; i < 50; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = 20.0 + random.nextDouble() * 60;

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Moon Surface Painter - Gray cratered surface
class MoonSurfacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Gradient from dark gray to lighter gray
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF0D0D0D), // Near black (space)
        const Color(0xFF2F2F2F), // Dark gray
        const Color(0xFF4A4A4A), // Medium gray
        const Color(0xFF696969), // Dim gray
      ],
      stops: const [0.0, 0.3, 0.7, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Offset.zero & size, paint);

    // Draw craters
    _drawCraters(canvas, size);
  }

  void _drawCraters(Canvas canvas, Size size) {
    final random = math.Random(123);

    for (int i = 0; i < 30; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = 15.0 + random.nextDouble() * 80;

      // Crater rim (lighter)
      final rimPaint = Paint()
        ..color = const Color(0xFF808080).withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      canvas.drawCircle(Offset(x, y), radius, rimPaint);

      // Crater depression (darker)
      final depthGradient = RadialGradient(
        colors: [
          const Color(0xFF1A1A1A).withOpacity(0.6),
          const Color(0xFF3A3A3A).withOpacity(0.3),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      );

      final depthPaint = Paint()
        ..shader = depthGradient.createShader(
          Rect.fromCircle(center: Offset(x, y), radius: radius),
        );

      canvas.drawCircle(Offset(x, y), radius, depthPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Jupiter Moon Painter - Icy surface with cracks
class JupiterMoonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Gradient from dark blue to icy white-blue
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF0A1628), // Dark space blue
        const Color(0xFF1E3A5F), // Deep ocean blue
        const Color(0xFF4682B4), // Steel blue
        const Color(0xFF87CEEB), // Sky blue (ice)
      ],
      stops: const [0.0, 0.3, 0.7, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Offset.zero & size, paint);

    // Draw ice cracks
    _drawIceCracks(canvas, size);
  }

  void _drawIceCracks(Canvas canvas, Size size) {
    final random = math.Random(456);
    final paint = Paint()
      ..color = const Color(0xFF00BFFF).withOpacity(0.4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 20; i++) {
      final path = Path();
      double x = random.nextDouble() * size.width;
      double y = random.nextDouble() * size.height;

      path.moveTo(x, y);

      // Create jagged crack line
      for (int j = 0; j < 5; j++) {
        x += (random.nextDouble() - 0.5) * 100;
        y += random.nextDouble() * 100;
        path.lineTo(x, y);
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Justitia Surface Painter - Dark red organic-rich surface
class JustitiaSurfacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Gradient from dark red-black to deep red (very dark surface)
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF0D0208), // Nearly black
        const Color(0xFF3D0814), // Very dark red
        const Color(0xFF6A0C1B), // Deep crimson
        const Color(0xFF8B0000), // Dark red
      ],
      stops: const [0.0, 0.3, 0.7, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Offset.zero & size, paint);

    // Add organic compound patches (darker spots)
    _drawOrganicPatches(canvas, size);
  }

  void _drawOrganicPatches(Canvas canvas, Size size) {
    final random = math.Random(789);

    // Reduced from 40 to 15 patches and removed heavy blur for performance
    for (int i = 0; i < 15; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = 30.0 + random.nextDouble() * 80;

      final patchGradient = RadialGradient(
        colors: [
          const Color(0xFF2D0410).withOpacity(0.5), // Reduced opacity
          const Color(0xFF4A0614).withOpacity(0.3),
          Colors.transparent,
        ],
        stops: const [0.0, 0.6, 1.0],
      );

      final patchPaint = Paint()
        ..shader = patchGradient.createShader(
          Rect.fromCircle(center: Offset(x, y), radius: radius),
        );
        // Removed heavy blur filter for performance

      canvas.drawCircle(Offset(x, y), radius, patchPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Horizon Line Component - Adds planetary horizon
class PlanetaryHorizon extends StatelessWidget {
  final int stageId;

  const PlanetaryHorizon({
    super.key,
    required this.stageId,
  });

  @override
  Widget build(BuildContext context) {
    if (stageId < 7) return const SizedBox.shrink();

    Color horizonColor;
    switch (stageId) {
      case 7:
      case 8:
        horizonColor = const Color(0xFFCD5C5C); // Mars red
        break;
      case 9:
      case 10:
        horizonColor = const Color(0xFF696969); // Moon gray
        break;
      case 11:
      case 12:
        horizonColor = const Color(0xFF87CEEB); // Ice blue
        break;
      case 13:
      case 14:
        horizonColor = const Color(0xFF8B0000); // Justitia dark red
        break;
      default:
        horizonColor = const Color(0xFF808080);
    }

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 2,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.transparent,
              horizonColor.withOpacity(0.6),
              horizonColor,
              horizonColor.withOpacity(0.6),
              Colors.transparent,
            ],
            stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
          ),
          boxShadow: [
            BoxShadow(
              color: horizonColor.withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
      ),
    );
  }
}
