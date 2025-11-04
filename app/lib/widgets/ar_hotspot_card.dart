import 'package:flutter/material.dart';
import '../models/ar_hotspot.dart';

/// Widget that displays information about a selected AR hotspot
class ArHotspotCard extends StatelessWidget {
  final ArHotspot hotspot;
  final VoidCallback onClose;
  final VoidCallback? onNavigate;
  
  const ArHotspotCard({
    super.key,
    required this.hotspot,
    required this.onClose,
    this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxCardHeight = (screenHeight * 0.35).clamp(200.0, 280.0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      constraints: BoxConstraints(maxHeight: maxCardHeight),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(hotspot.type.colorValue).withOpacity(0.6),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(hotspot.type.colorValue).withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Header with type badge and close button
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Type badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Color(hotspot.type.colorValue).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Color(hotspot.type.colorValue),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    hotspot.type.displayName.toUpperCase(),
                    style: TextStyle(
                      color: Color(hotspot.type.colorValue),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Spacer(),
                // Close button
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: onClose,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              hotspot.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Orbitron',
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              hotspot.description,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Position info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.pin_drop,
                    color: Colors.cyanAccent,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Position: (${hotspot.position.x.toStringAsFixed(1)}, '
                    '${hotspot.position.y.toStringAsFixed(1)}, '
                    '${hotspot.position.z.toStringAsFixed(1)})',
                    style: const TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 12,
                      fontFamily: 'Orbitron',
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Action button (if interactive)
          if (hotspot.isInteractive && onNavigate != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onNavigate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(hotspot.type.colorValue).withOpacity(0.3),
                    foregroundColor: Color(hotspot.type.colorValue),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: Color(hotspot.type.colorValue),
                        width: 1,
                      ),
                    ),
                  ),
                  child: const Text(
                    'NAVIGATE TO HOTSPOT',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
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

