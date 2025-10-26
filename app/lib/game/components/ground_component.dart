import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class GroundComponent extends RectangleComponent {
  GroundComponent({
    required double gameWidth,
    required double groundY,
  }) : super(
          position: Vector2(0, groundY),
          size: Vector2(gameWidth, 60),
          paint: Paint()..color = const Color(0xFF2B2B33), // rocky surface
        );

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Add some texture/detail to the ground
    final paint = Paint()..color = const Color(0xFF1A1A22).withOpacity(0.5);
    for (int i = 0; i < size.x.toInt(); i += 20) {
      canvas.drawLine(
        Offset(i.toDouble(), size.y),
        Offset((i + 10).toDouble(), size.y - 5),
        paint,
      );
    }
  }
}
