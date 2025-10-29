import 'dart:ui' as ui;
import 'dart:ui' show Color;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class LandingPadComponent extends RectangleComponent {
  LandingPadComponent({
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
        );

  @override
  void render(Canvas canvas) {
    // Draw the pad with gradient glow
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final paint = Paint();
    
    // Outer glow
    paint
      ..color = const Color(0xFF00E0FF).withOpacity(0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      paint,
    );
    
    // Inner fill
    paint
      ..style = PaintingStyle.fill
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(0, size.y),
        [
          const Color(0xFF00E0FF).withOpacity(0.3),
          const Color(0xFF003B47),
        ],
      );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      paint,
    );
    
    // Center indicator line
    final linePaint = Paint()
      ..color = const Color(0xFF00E0FF).withOpacity(0.6)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(size.x / 2, 0),
      Offset(size.x / 2, size.y),
      linePaint,
    );
  }
}
