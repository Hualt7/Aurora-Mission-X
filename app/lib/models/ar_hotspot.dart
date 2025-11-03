import 'package:vector_math/vector_math_64.dart';

/// Represents an interactive hotspot in AR space
class ArHotspot {
  final String id;
  final String title;
  final String description;
  final Vector3 position;
  final HotspotType type;
  final bool isInteractive;
  final String? imageUrl;
  
  ArHotspot({
    required this.id,
    required this.title,
    required this.description,
    required this.position,
    required this.type,
    this.isInteractive = true,
    this.imageUrl,
  });
  
  /// Creates a copy of this hotspot with the given fields replaced
  ArHotspot copyWith({
    String? id,
    String? title,
    String? description,
    Vector3? position,
    HotspotType? type,
    bool? isInteractive,
    String? imageUrl,
  }) {
    return ArHotspot(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      position: position ?? this.position,
      type: type ?? this.type,
      isInteractive: isInteractive ?? this.isInteractive,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

/// Types of AR hotspots
enum HotspotType {
  landingZone,
  hazard,
  waypoint,
  objective,
  info,
}

/// Extension to get color and icon for each hotspot type
extension HotspotTypeExtension on HotspotType {
  String get displayName {
    switch (this) {
      case HotspotType.landingZone:
        return 'Landing Zone';
      case HotspotType.hazard:
        return 'Hazard';
      case HotspotType.waypoint:
        return 'Waypoint';
      case HotspotType.objective:
        return 'Objective';
      case HotspotType.info:
        return 'Information';
    }
  }
  
  int get colorValue {
    switch (this) {
      case HotspotType.landingZone:
        return 0xFF00FF00; // Green
      case HotspotType.hazard:
        return 0xFFFF0000; // Red
      case HotspotType.waypoint:
        return 0xFF00FFFF; // Cyan
      case HotspotType.objective:
        return 0xFFFFD700; // Gold
      case HotspotType.info:
        return 0xFF4169E1; // Royal Blue
    }
  }
}

