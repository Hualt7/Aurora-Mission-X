import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medal.dart';

/// AI-Driven Adaptive Difficulty Service
/// Analyzes player performance and dynamically adjusts game difficulty
/// to provide optimal challenge and engagement
class AdaptiveDifficultyService {
  AdaptiveDifficultyService._(); // Private constructor for singleton

  static final AdaptiveDifficultyService instance =
      AdaptiveDifficultyService._();

  static const String _storageKey = 'adaptive_difficulty_data';

  // Player performance metrics
  PlayerPerformanceProfile _profile = PlayerPerformanceProfile();

  // Difficulty settings
  DifficultyAdjustments _currentAdjustments = DifficultyAdjustments.balanced();

  /// Load saved performance data
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);

      if (jsonString != null) {
        final json = jsonDecode(jsonString);
        _profile = PlayerPerformanceProfile.fromJson(json);
        _analyzeAndAdjust();
      }
    } catch (e) {
      print('Error loading adaptive difficulty data: $e');
    }
  }

  /// Save performance data
  Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(_profile.toJson());
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      print('Error saving adaptive difficulty data: $e');
    }
  }

  /// Record a mission attempt
  void recordAttempt({
    required int stageId,
    required bool succeeded,
    required double completionTime,
    required double fuelRemaining,
    required double landingSpeed,
    required Medal medalEarned,
  }) {
    _profile.totalAttempts++;

    if (succeeded) {
      _profile.successfulLandings++;
    } else {
      _profile.crashes++;
    }

    // Update stage-specific stats
    final stageStats = _profile.stageStats.putIfAbsent(
      stageId,
      () => StagePerformanceStats(stageId: stageId),
    );

    stageStats.attempts++;
    if (succeeded) {
      stageStats.successes++;
      stageStats.totalCompletionTime += completionTime;
      stageStats.bestTime = stageStats.bestTime == 0
          ? completionTime
          : (completionTime < stageStats.bestTime
              ? completionTime
              : stageStats.bestTime);

      // Track medal distribution
      switch (medalEarned) {
        case Medal.platinum:
          stageStats.platinumCount++;
          break;
        case Medal.gold:
          stageStats.goldCount++;
          break;
        case Medal.silver:
          stageStats.silverCount++;
          break;
        case Medal.bronze:
          stageStats.bronzeCount++;
          break;
        case Medal.none:
          break;
      }
    }

    stageStats.averageFuelRemaining =
        (stageStats.averageFuelRemaining * (stageStats.attempts - 1) +
                fuelRemaining) /
            stageStats.attempts;

    // Update skill level estimate
    _updateSkillLevel();

    // Analyze and adjust difficulty
    _analyzeAndAdjust();

    // Save progress
    save();
  }

  /// Update estimated player skill level (0.0 = beginner, 1.0 = expert)
  void _updateSkillLevel() {
    if (_profile.totalAttempts == 0) {
      _profile.estimatedSkillLevel = 0.5; // Neutral
      return;
    }

    // Calculate success rate
    final successRate = _profile.successfulLandings / _profile.totalAttempts;

    // Calculate average medal quality (0.0 = none, 1.0 = all platinum)
    int totalMedals = 0;
    int weightedMedalScore = 0;

    for (final stats in _profile.stageStats.values) {
      totalMedals += stats.platinumCount +
          stats.goldCount +
          stats.silverCount +
          stats.bronzeCount;
      weightedMedalScore += stats.platinumCount * 4 +
          stats.goldCount * 3 +
          stats.silverCount * 2 +
          stats.bronzeCount * 1;
    }

    final medalQuality =
        totalMedals > 0 ? weightedMedalScore / (totalMedals * 4) : 0.0;

    // Calculate consistency (lower crash rate = higher consistency)
    final consistency = _profile.totalAttempts > 0
        ? 1.0 - (_profile.crashes / _profile.totalAttempts)
        : 0.5;

    // Weighted skill calculation
    final skill = (successRate * 0.4) + (medalQuality * 0.4) + (consistency * 0.2);

    _profile.estimatedSkillLevel = skill.clamp(0.0, 1.0);

    print(
        '📊 Skill Level Updated: ${(_profile.estimatedSkillLevel * 100).toStringAsFixed(1)}%');
  }

  /// Analyze performance and adjust difficulty
  void _analyzeAndAdjust() {
    final skill = _profile.estimatedSkillLevel;

    // Adjust based on skill level
    if (skill < 0.3) {
      // Beginner - Make easier
      _currentAdjustments = DifficultyAdjustments(
        gravityMultiplier: 1.2, // Slightly more gravity for easier control
        fuelMultiplier: 1.5, // More fuel
        windMultiplier: 0.5, // Less wind
        targetSizeMultiplier: 1.3, // Bigger landing pad
        safeSpeedMultiplier: 1.2, // More forgiving landing speed
        systemFailureChance: 0.0, // No failures for beginners
        difficultyLabel: 'BEGINNER-FRIENDLY',
      );
    } else if (skill < 0.5) {
      // Intermediate - Balanced
      _currentAdjustments = DifficultyAdjustments.balanced();
    } else if (skill < 0.75) {
      // Advanced - Slightly harder
      _currentAdjustments = DifficultyAdjustments(
        gravityMultiplier: 0.9,
        fuelMultiplier: 0.9,
        windMultiplier: 1.2,
        targetSizeMultiplier: 0.9,
        safeSpeedMultiplier: 0.9,
        systemFailureChance: 0.15,
        difficultyLabel: 'ADVANCED',
      );
    } else {
      // Expert - Maximum challenge
      _currentAdjustments = DifficultyAdjustments(
        gravityMultiplier: 0.8,
        fuelMultiplier: 0.75,
        windMultiplier: 1.5,
        targetSizeMultiplier: 0.75,
        safeSpeedMultiplier: 0.8,
        systemFailureChance: 0.25,
        difficultyLabel: 'EXPERT',
      );
    }

    print('🎯 Difficulty Adjusted: ${_currentAdjustments.difficultyLabel}');
  }

  /// Get current difficulty adjustments
  DifficultyAdjustments get adjustments => _currentAdjustments;

  /// Get player performance profile
  PlayerPerformanceProfile get profile => _profile;

  /// Get skill level as percentage (0-100)
  int get skillLevelPercentage => (_profile.estimatedSkillLevel * 100).round();

  /// Get performance summary
  String getPerformanceSummary() {
    if (_profile.totalAttempts == 0) {
      return 'No missions attempted yet. Start training to track your progress!';
    }

    final successRate =
        (_profile.successfulLandings / _profile.totalAttempts * 100)
            .toStringAsFixed(1);

    return '''
Total Missions: ${_profile.totalAttempts}
Successful Landings: ${_profile.successfulLandings}
Success Rate: $successRate%
Estimated Skill: ${skillLevelPercentage}%
Current Difficulty: ${_currentAdjustments.difficultyLabel}
''';
  }

  /// Get personalized recommendations
  List<String> getRecommendations() {
    final recommendations = <String>[];
    final skill = _profile.estimatedSkillLevel;

    if (skill < 0.3) {
      recommendations.add('Focus on basic descent control and soft landings');
      recommendations.add('Practice Stage 1-2 until you achieve consistent Bronze medals');
      recommendations.add('Use the Practice Mode to experiment with controls');
    } else if (skill < 0.5) {
      recommendations.add('Work on fuel efficiency to improve medal rankings');
      recommendations.add('Try the Landing Site Selection challenge');
      recommendations.add('Practice dealing with wind in Stage 5');
    } else if (skill < 0.75) {
      recommendations.add('Challenge yourself with System Failure scenarios');
      recommendations.add('Aim for Gold/Platinum medals on completed stages');
      recommendations.add('Try the AI Battle mode to test your skills');
    } else {
      recommendations.add('Master all stages with Platinum medals');
      recommendations.add('Compete on the Leaderboard for top times');
      recommendations.add('Train others using your experience!');
    }

    return recommendations;
  }

  /// Reset all data (for testing)
  Future<void> reset() async {
    _profile = PlayerPerformanceProfile();
    _currentAdjustments = DifficultyAdjustments.balanced();
    await save();
  }
}

/// Player performance profile
class PlayerPerformanceProfile {
  int totalAttempts = 0;
  int successfulLandings = 0;
  int crashes = 0;
  double estimatedSkillLevel = 0.5; // 0.0-1.0
  Map<int, StagePerformanceStats> stageStats = {};

  PlayerPerformanceProfile();

  factory PlayerPerformanceProfile.fromJson(Map<String, dynamic> json) {
    final profile = PlayerPerformanceProfile();
    profile.totalAttempts = json['totalAttempts'] ?? 0;
    profile.successfulLandings = json['successfulLandings'] ?? 0;
    profile.crashes = json['crashes'] ?? 0;
    profile.estimatedSkillLevel = json['estimatedSkillLevel'] ?? 0.5;

    if (json['stageStats'] != null) {
      final Map<String, dynamic> stageStatsJson = json['stageStats'];
      profile.stageStats = stageStatsJson.map(
        (key, value) =>
            MapEntry(int.parse(key), StagePerformanceStats.fromJson(value)),
      );
    }

    return profile;
  }

  Map<String, dynamic> toJson() {
    return {
      'totalAttempts': totalAttempts,
      'successfulLandings': successfulLandings,
      'crashes': crashes,
      'estimatedSkillLevel': estimatedSkillLevel,
      'stageStats':
          stageStats.map((key, value) => MapEntry(key.toString(), value.toJson())),
    };
  }
}

/// Performance statistics for a specific stage
class StagePerformanceStats {
  final int stageId;
  int attempts = 0;
  int successes = 0;
  double bestTime = 0.0;
  double totalCompletionTime = 0.0;
  double averageFuelRemaining = 0.0;
  int platinumCount = 0;
  int goldCount = 0;
  int silverCount = 0;
  int bronzeCount = 0;

  StagePerformanceStats({required this.stageId});

  factory StagePerformanceStats.fromJson(Map<String, dynamic> json) {
    final stats = StagePerformanceStats(stageId: json['stageId']);
    stats.attempts = json['attempts'] ?? 0;
    stats.successes = json['successes'] ?? 0;
    stats.bestTime = json['bestTime'] ?? 0.0;
    stats.totalCompletionTime = json['totalCompletionTime'] ?? 0.0;
    stats.averageFuelRemaining = json['averageFuelRemaining'] ?? 0.0;
    stats.platinumCount = json['platinumCount'] ?? 0;
    stats.goldCount = json['goldCount'] ?? 0;
    stats.silverCount = json['silverCount'] ?? 0;
    stats.bronzeCount = json['bronzeCount'] ?? 0;
    return stats;
  }

  Map<String, dynamic> toJson() {
    return {
      'stageId': stageId,
      'attempts': attempts,
      'successes': successes,
      'bestTime': bestTime,
      'totalCompletionTime': totalCompletionTime,
      'averageFuelRemaining': averageFuelRemaining,
      'platinumCount': platinumCount,
      'goldCount': goldCount,
      'silverCount': silverCount,
      'bronzeCount': bronzeCount,
    };
  }
}

/// Difficulty adjustment parameters
class DifficultyAdjustments {
  final double gravityMultiplier;
  final double fuelMultiplier;
  final double windMultiplier;
  final double targetSizeMultiplier;
  final double safeSpeedMultiplier;
  final double systemFailureChance;
  final String difficultyLabel;

  DifficultyAdjustments({
    required this.gravityMultiplier,
    required this.fuelMultiplier,
    required this.windMultiplier,
    required this.targetSizeMultiplier,
    required this.safeSpeedMultiplier,
    required this.systemFailureChance,
    required this.difficultyLabel,
  });

  factory DifficultyAdjustments.balanced() {
    return DifficultyAdjustments(
      gravityMultiplier: 1.0,
      fuelMultiplier: 1.0,
      windMultiplier: 1.0,
      targetSizeMultiplier: 1.0,
      safeSpeedMultiplier: 1.0,
      systemFailureChance: 0.10,
      difficultyLabel: 'BALANCED',
    );
  }
}
