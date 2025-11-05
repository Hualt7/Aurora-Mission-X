import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:vector_math/vector_math_64.dart' as vector;
import '../models/ar_hotspot.dart';

/// Widget that displays directional arrows for off-screen hotspots
class ArDirectionalIndicators extends StatelessWidget {
  final List<ArHotspot> hotspots;
  final Function(ArHotspot)? onHotspotTap;

  const ArDirectionalIndicators({
    super.key,
    required this.hotspots,
    this.onHotspotTap,
  });

  @override
  Widget build(BuildContext context) {
    if (hotspots.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        final centerX = screenWidth / 2;
        final centerY = screenHeight / 2;

        return Stack(
          children: hotspots.map((hotspot) {
            // Calculate angle to hotspot from center
            // Using x and z coordinates (horizontal plane)
            final dx = hotspot.position.x;
            final dz = -hotspot.position.z; // Negative because z-axis points towards camera

            // Calculate angle in radians (0 = up, clockwise)
            final angle = math.atan2(dx, dz);

            // Calculate position on screen edge
            final edgeMargin = 40.0;
            final arrowDistance = math.min(
              screenWidth / 2 - edgeMargin,
              screenHeight / 2 - edgeMargin,
            );

            // Position the arrow at the screen edge
            final arrowX = centerX + math.sin(angle) * arrowDistance;
            final arrowY = centerY - math.cos(angle) * arrowDistance;

            // Calculate distance
            final distance = hotspot.position.length;

            return Positioned(
              left: arrowX - 20, // Center the arrow (arrow width / 2)
              top: arrowY - 20,  // Center the arrow (arrow height / 2)
              child: _DirectionalArrow(
                hotspot: hotspot,
                angle: angle,
                distance: distance,
                onTap: () => onHotspotTap?.call(hotspot),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _DirectionalArrow extends StatelessWidget {
  final ArHotspot hotspot;
  final double angle;
  final double distance;
  final VoidCallback? onTap;

  const _DirectionalArrow({
    required this.hotspot,
    required this.angle,
    required this.distance,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(hotspot.type.colorValue);

    return GestureDetector(
      onTap: onTap,
      child: Transform.rotate(
        angle: angle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Arrow icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                shape: BoxShape.circle,
                border: Border.all(
                  color: color,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_upward,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            // Distance label (rotated back to be readable)
            Transform.rotate(
              angle: -angle, // Rotate back to horizontal
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: color.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Text(
                  '${distance.toStringAsFixed(1)}m',
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Orbitron',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
