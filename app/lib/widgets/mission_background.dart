import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Themed background for different mission types
class MissionBackground extends StatefulWidget {
  final BackgroundTheme theme;
  final bool animate;

  const MissionBackground({
    super.key,
    required this.theme,
    this.animate = true,
  });

  @override
  State<MissionBackground> createState() => _MissionBackgroundState();
}

class _MissionBackgroundState extends State<MissionBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_BackgroundElement> _elements = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();

    _generateElements();
  }

  void _generateElements() {
    final random = math.Random();
    final config = widget.theme.config;

    // Generate stars/particles
    for (int i = 0; i < config.particleCount; i++) {
      _elements.add(_BackgroundElement(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: random.nextDouble() * 3 + 1,
        speed: random.nextDouble() * 0.5 + 0.1,
        color: config.particleColor,
        brightness: random.nextDouble() * 0.5 + 0.5,
      ));
    }

    // Generate large features (planets, stations, etc.)
    for (final feature in config.features) {
      _elements.add(_BackgroundElement(
        x: feature.x,
        y: feature.y,
        size: feature.size,
        speed: 0.0,
        color: feature.color,
        isFeature: true,
        featureShape: feature.shape,
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _MissionBackgroundPainter(
            elements: _elements,
            theme: widget.theme,
            animation: widget.animate ? _controller.value : 0.0,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _MissionBackgroundPainter extends CustomPainter {
  final List<_BackgroundElement> elements;
  final BackgroundTheme theme;
  final double animation;

  _MissionBackgroundPainter({
    required this.elements,
    required this.theme,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background gradient
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: theme.config.gradientColors,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Draw elements
    for (final element in elements) {
      if (element.isFeature) {
        _drawFeature(canvas, size, element);
      } else {
        _drawParticle(canvas, size, element);
      }
    }

    // Atmospheric effects
    if (theme.config.hasAtmosphere) {
      _drawAtmosphere(canvas, size);
    }
  }

  void _drawParticle(Canvas canvas, Size size, _BackgroundElement element) {
    final x = (element.x + animation * element.speed) % 1.0;
    final y = element.y;

    final paint = Paint()
      ..color = element.color.withOpacity(element.brightness)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(x * size.width, y * size.height),
      element.size,
      paint,
    );

    // Add glow for brighter stars
    if (element.brightness > 0.7) {
      final glowPaint = Paint()
        ..color = element.color.withOpacity(0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        element.size * 2,
        glowPaint,
      );
    }
  }

  void _drawFeature(Canvas canvas, Size size, _BackgroundElement element) {
    final x = element.x * size.width;
    final y = element.y * size.height;
    final featureSize = element.size;

    final paint = Paint()
      ..color = element.color
      ..style = PaintingStyle.fill;

    switch (element.featureShape) {
      case FeatureShape.circle:
        // Draw planet/moon
        canvas.drawCircle(Offset(x, y), featureSize, paint);

        // Add shadow/gradient
        final shadowPaint = Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.4),
            ],
          ).createShader(Rect.fromCircle(center: Offset(x, y), radius: featureSize));
        canvas.drawCircle(Offset(x, y), featureSize, shadowPaint);
        break;

      case FeatureShape.ring:
        // Draw ring structure (like Saturn)
        final ringPaint = Paint()
          ..color = element.color.withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = featureSize * 0.2;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: featureSize * 2.5,
            height: featureSize * 0.8,
          ),
          ringPaint,
        );
        break;

      case FeatureShape.nebula:
        // Draw nebula cloud
        for (int i = 0; i < 5; i++) {
          final nebulaPaint = Paint()
            ..color = element.color.withOpacity(0.1 + i * 0.02)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 20 - i * 3);
          canvas.drawCircle(
            Offset(x + i * 10 - 20, y + i * 5 - 10),
            featureSize * (1.2 - i * 0.1),
            nebulaPaint,
          );
        }
        break;

      case FeatureShape.station:
        // Draw space station structure
        final stationPaint = Paint()
          ..color = element.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

        // Central hub
        canvas.drawCircle(Offset(x, y), featureSize * 0.3, stationPaint);

        // Solar panels
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x - featureSize * 0.7, y),
            width: featureSize * 0.4,
            height: featureSize * 0.2,
          ),
          stationPaint,
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x + featureSize * 0.7, y),
            width: featureSize * 0.4,
            height: featureSize * 0.2,
          ),
          stationPaint,
        );
        break;

      case FeatureShape.asteroid:
        // Draw irregular asteroid
        final path = Path();
        final sides = 8;
        for (int i = 0; i < sides; i++) {
          final angle = (i / sides) * 2 * math.pi;
          final variance = 0.7 + math.Random(i).nextDouble() * 0.6;
          final radius = featureSize * variance;
          final px = x + math.cos(angle) * radius;
          final py = y + math.sin(angle) * radius;

          if (i == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        path.close();
        canvas.drawPath(path, paint);

        // Add darker edge
        final edgePaint = Paint()
          ..color = Colors.black.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
        canvas.drawPath(path, edgePaint);
        break;
    }
  }

  void _drawAtmosphere(Canvas canvas, Size size) {
    // Draw atmospheric glow at bottom
    final atmospherePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.center,
        colors: [
          theme.config.atmosphereColor.withOpacity(0.3),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Offset.zero & size, atmospherePaint);
  }

  @override
  bool shouldRepaint(_MissionBackgroundPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

class _BackgroundElement {
  final double x;
  final double y;
  final double size;
  final double speed;
  final Color color;
  final double brightness;
  final bool isFeature;
  final FeatureShape featureShape;

  _BackgroundElement({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
    this.brightness = 1.0,
    this.isFeature = false,
    this.featureShape = FeatureShape.circle,
  });
}

enum FeatureShape {
  circle,
  ring,
  nebula,
  station,
  asteroid,
}

class BackgroundFeature {
  final double x;
  final double y;
  final double size;
  final Color color;
  final FeatureShape shape;

  const BackgroundFeature({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    this.shape = FeatureShape.circle,
  });
}

class BackgroundConfig {
  final List<Color> gradientColors;
  final int particleCount;
  final Color particleColor;
  final List<BackgroundFeature> features;
  final bool hasAtmosphere;
  final Color atmosphereColor;

  const BackgroundConfig({
    required this.gradientColors,
    this.particleCount = 100,
    this.particleColor = Colors.white,
    this.features = const [],
    this.hasAtmosphere = false,
    this.atmosphereColor = Colors.blue,
  });
}

/// Predefined background themes
enum BackgroundTheme {
  deepSpace,
  moonbase,
  marsColony,
  spaceStation,
  asteroidField,
  nebula,
  earth,
}

extension BackgroundThemeExtension on BackgroundTheme {
  BackgroundConfig get config {
    switch (this) {
      case BackgroundTheme.deepSpace:
        return const BackgroundConfig(
          gradientColors: [Color(0xFF000010), Color(0xFF000020)],
          particleCount: 150,
          particleColor: Colors.white,
        );

      case BackgroundTheme.moonbase:
        return BackgroundConfig(
          gradientColors: const [Color(0xFF1a1a2e), Color(0xFF2d2d44)],
          particleCount: 80,
          particleColor: Colors.white70,
          features: const [
            BackgroundFeature(
              x: 0.8,
              y: 0.2,
              size: 60,
              color: Color(0xFF4a69bd),
              shape: FeatureShape.circle, // Earth
            ),
          ],
          hasAtmosphere: true,
          atmosphereColor: const Color(0xFF808080),
        );

      case BackgroundTheme.marsColony:
        return const BackgroundConfig(
          gradientColors: [Color(0xFF2c1810), Color(0xFF5a3018)],
          particleCount: 60,
          particleColor: Color(0xFFffb347),
          hasAtmosphere: true,
          atmosphereColor: Color(0xFFcd5c5c),
        );

      case BackgroundTheme.spaceStation:
        return BackgroundConfig(
          gradientColors: const [Color(0xFF0a0a1a), Color(0xFF1a1a2e)],
          particleCount: 100,
          particleColor: Colors.cyanAccent,
          features: const [
            BackgroundFeature(
              x: 0.7,
              y: 0.3,
              size: 40,
              color: Color(0xFF00d9ff),
              shape: FeatureShape.station,
            ),
            BackgroundFeature(
              x: 0.3,
              y: 0.6,
              size: 50,
              color: Color(0xFF4a69bd),
              shape: FeatureShape.circle, // Nearby planet
            ),
          ],
        );

      case BackgroundTheme.asteroidField:
        return BackgroundConfig(
          gradientColors: const [Color(0xFF1a1a1a), Color(0xFF2d2d2d)],
          particleCount: 120,
          particleColor: Colors.white60,
          features: const [
            BackgroundFeature(
              x: 0.2,
              y: 0.3,
              size: 30,
              color: Color(0xFF696969),
              shape: FeatureShape.asteroid,
            ),
            BackgroundFeature(
              x: 0.8,
              y: 0.6,
              size: 25,
              color: Color(0xFF808080),
              shape: FeatureShape.asteroid,
            ),
            BackgroundFeature(
              x: 0.5,
              y: 0.8,
              size: 20,
              color: Color(0xFF696969),
              shape: FeatureShape.asteroid,
            ),
          ],
        );

      case BackgroundTheme.nebula:
        return BackgroundConfig(
          gradientColors: const [Color(0xFF1a0033), Color(0xFF330066)],
          particleCount: 200,
          particleColor: const Color(0xFFda70d6),
          features: const [
            BackgroundFeature(
              x: 0.3,
              y: 0.4,
              size: 150,
              color: Color(0xFFda70d6),
              shape: FeatureShape.nebula,
            ),
            BackgroundFeature(
              x: 0.7,
              y: 0.6,
              size: 120,
              color: Color(0xFF4169e1),
              shape: FeatureShape.nebula,
            ),
          ],
        );

      case BackgroundTheme.earth:
        return BackgroundConfig(
          gradientColors: const [Color(0xFF001a33), Color(0xFF003366)],
          particleCount: 100,
          particleColor: Colors.white,
          features: const [
            BackgroundFeature(
              x: 0.5,
              y: 0.3,
              size: 80,
              color: Color(0xFF4a69bd),
              shape: FeatureShape.circle, // Earth
            ),
          ],
          hasAtmosphere: true,
          atmosphereColor: Color(0xFF4169e1),
        );
    }
  }

  String get displayName {
    switch (this) {
      case BackgroundTheme.deepSpace:
        return 'Deep Space';
      case BackgroundTheme.moonbase:
        return 'Lunar Surface';
      case BackgroundTheme.marsColony:
        return 'Mars Colony';
      case BackgroundTheme.spaceStation:
        return 'Space Station';
      case BackgroundTheme.asteroidField:
        return 'Asteroid Field';
      case BackgroundTheme.nebula:
        return 'Nebula';
      case BackgroundTheme.earth:
        return 'Earth Orbit';
    }
  }
}
