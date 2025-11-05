import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/ar_hotspot.dart';
import '../services/sfx_service.dart';

/// AR control sheet that displays at the bottom of the screen
class ArControlSheet extends StatelessWidget {
  final bool planesDetected;
  final int hotspotCount;
  final List<ArHotspot> nearbyHotspots;
  final bool isScanning;
  final VoidCallback onToggleScanning;
  final VoidCallback? onResetPlanes;
  final Function(ArHotspot)? onHotspotSelected;
  final Map<String, double>? hotspotDistances;

  const ArControlSheet({
    super.key,
    required this.planesDetected,
    required this.hotspotCount,
    required this.nearbyHotspots,
    required this.isScanning,
    required this.onToggleScanning,
    this.onResetPlanes,
    this.onHotspotSelected,
    this.hotspotDistances,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset = media.viewPadding.bottom;
    final maxSheetHeight = math.min(220.0, media.size.height * 0.30);
    return Container(
      constraints: BoxConstraints(
        maxHeight: maxSheetHeight,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(
          color: Colors.cyanAccent.withOpacity(0.3),
          width: 1,
        ),
      ),
      padding: EdgeInsets.only(bottom: bottomInset > 0 ? bottomInset * 0.6 : 10),
      clipBehavior: Clip.hardEdge,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Status indicators
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _StatusIndicator(
                    icon: Icons.radar,
                    label: 'Plane Detection',
                    isActive: planesDetected,
                    activeColor: Colors.greenAccent,
                  ),
                  const SizedBox(width: 12),
                  _StatusIndicator(
                    icon: Icons.location_pin,
                    label: '$hotspotCount Hotspots',
                    isActive: hotspotCount > 0,
                    activeColor: Colors.cyanAccent,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Control buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _ControlButton(
                      icon: isScanning ? Icons.pause : Icons.play_arrow,
                      label: isScanning ? 'Pause' : 'Start',
                      onPressed: onToggleScanning,
                      color: isScanning ? Colors.orangeAccent : Colors.greenAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ControlButton(
                      icon: Icons.refresh,
                      label: 'Reset',
                      onPressed: onResetPlanes,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Nearby hotspots list
            if (nearbyHotspots.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'NEARBY HOTSPOTS',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: nearbyHotspots.length,
                  itemBuilder: (context, index) {
                    final hotspot = nearbyHotspots[index];
                    final distance = hotspotDistances?[hotspot.id];
                    return _HotspotChip(
                      hotspot: hotspot,
                      distance: distance,
                      onTap: () => onHotspotSelected?.call(hotspot),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
            ],
            
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  
  const _StatusIndicator({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: isActive 
              ? activeColor.withOpacity(0.1) 
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? activeColor : Colors.white24,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? activeColor : Colors.white38,
              size: 16,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isActive ? activeColor : Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed == null ? null : () {
        SFXService().lightHaptic();
        onPressed!();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.2),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _HotspotChip extends StatelessWidget {
  final ArHotspot hotspot;
  final VoidCallback onTap;
  final double? distance;

  const _HotspotChip({
    required this.hotspot,
    required this.onTap,
    this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        SFXService().lightHaptic();
        onTap();
      },
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        constraints: const BoxConstraints(maxHeight: 60),
        decoration: BoxDecoration(
          color: Color(hotspot.type.colorValue).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Color(hotspot.type.colorValue),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: FittedBox(
          alignment: Alignment.topLeft,
          fit: BoxFit.scaleDown,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Color(hotspot.type.colorValue).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getIconForType(hotspot.type),
                    color: Color(hotspot.type.colorValue),
                    size: 12,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  fit: FlexFit.loose,
                  child: Text(
                    hotspot.type.displayName,
                    style: TextStyle(
                      color: Color(hotspot.type.colorValue),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              hotspot.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (distance != null) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    Icons.straighten,
                    color: Colors.white60,
                    size: 9,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${distance!.toStringAsFixed(1)}m',
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        ),
      ),
    );
  }
  
  IconData _getIconForType(HotspotType type) {
    switch (type) {
      case HotspotType.landingZone:
        return Icons.flight_land;
      case HotspotType.hazard:
        return Icons.warning;
      case HotspotType.waypoint:
        return Icons.place;
      case HotspotType.objective:
        return Icons.star;
      case HotspotType.info:
        return Icons.info;
    }
  }
}

