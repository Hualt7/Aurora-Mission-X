import 'package:cloud_firestore/cloud_firestore.dart';
import 'mission_config.dart';

/// Custom mission created by a user
class CustomMission {
  final String id;
  final String creatorId;
  final String creatorName;
  final String title;
  final String description;
  final MissionConfig config;
  final DateTime createdAt;
  final int playCount;
  final int likeCount;
  final List<String> tags;
  final bool isPublic;

  CustomMission({
    required this.id,
    required this.creatorId,
    required this.creatorName,
    required this.title,
    required this.description,
    required this.config,
    required this.createdAt,
    this.playCount = 0,
    this.likeCount = 0,
    this.tags = const [],
    this.isPublic = true,
  });

  factory CustomMission.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final configData = data['config'] as Map<String, dynamic>;

    return CustomMission(
      id: doc.id,
      creatorId: data['creatorId'] ?? '',
      creatorName: data['creatorName'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      config: MissionConfig(
        stage: configData['stage'] ?? 99,
        title: configData['title'] ?? '',
        objective: configData['objective'] ?? '',
        gravity: configData['gravity']?.toDouble() ?? 200.0,
        startingFuel: configData['startingFuel']?.toDouble() ?? 100.0,
        windX: configData['windX']?.toDouble() ?? 0.0,
        nightMode: configData['nightMode'] ?? false,
        hazardsEnabled: configData['hazardsEnabled'] ?? false,
        maxLandingSpeed: configData['maxLandingSpeed']?.toDouble() ?? 140.0,
        maxTimeSeconds: configData['maxTimeSeconds']?.toDouble() ?? 30.0,
        startX: configData['startX']?.toDouble(),
        startY: configData['startY']?.toDouble(),
        landingPadX: configData['landingPadX']?.toDouble(),
        landingPadY: configData['landingPadY']?.toDouble(),
        movingPad: configData['movingPad'] ?? false,
        movingPadSpeed: configData['movingPadSpeed']?.toDouble() ?? 50.0,
        movingPadRange: configData['movingPadRange']?.toDouble() ?? 100.0,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      playCount: data['playCount'] ?? 0,
      likeCount: data['likeCount'] ?? 0,
      tags: List<String>.from(data['tags'] ?? []),
      isPublic: data['isPublic'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'creatorId': creatorId,
      'creatorName': creatorName,
      'title': title,
      'description': description,
      'config': {
        'stage': config.stage,
        'title': config.title,
        'objective': config.objective,
        'gravity': config.gravity,
        'startingFuel': config.startingFuel,
        'windX': config.windX,
        'nightMode': config.nightMode,
        'hazardsEnabled': config.hazardsEnabled,
        'maxLandingSpeed': config.maxLandingSpeed,
        'maxTimeSeconds': config.maxTimeSeconds,
        'startX': config.startX,
        'startY': config.startY,
        'landingPadX': config.landingPadX,
        'landingPadY': config.landingPadY,
        'movingPad': config.movingPad,
        'movingPadSpeed': config.movingPadSpeed,
        'movingPadRange': config.movingPadRange,
      },
      'createdAt': Timestamp.fromDate(createdAt),
      'playCount': playCount,
      'likeCount': likeCount,
      'tags': tags,
      'isPublic': isPublic,
    };
  }
}
