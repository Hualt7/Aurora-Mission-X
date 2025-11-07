import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/daily_challenge.dart';

/// Manages daily and weekly challenges with rotation
class ChallengeManager {
  static const String _kActiveChallenges = 'active_challenges';
  static const String _kChallengeProgress = 'challenge_progress';
  static const String _kLastDailyRotation = 'last_daily_rotation';
  static const String _kLastWeeklyRotation = 'last_weekly_rotation';

  static final Map<String, Challenge> _activeChallenges = {};
  static final Map<String, ChallengeProgress> _progressCache = {};
  static bool _isLoaded = false;

  /// Load challenges and progress from storage
  static Future<void> load() async {
    if (_isLoaded) return;

    final prefs = await SharedPreferences.getInstance();

    // Load active challenges
    final challengesJson = prefs.getString(_kActiveChallenges);
    if (challengesJson != null && challengesJson.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(challengesJson);
        for (final item in list) {
          final challenge = Challenge.fromJson(item as Map<String, dynamic>);
          _activeChallenges[challenge.id] = challenge;
        }
      } catch (e) {
        print('⚠️ Error loading challenges: $e');
      }
    }

    // Load progress
    final progressJson = prefs.getString(_kChallengeProgress);
    if (progressJson != null && progressJson.isNotEmpty) {
      try {
        final Map<String, dynamic> data = jsonDecode(progressJson);
        data.forEach((key, value) {
          _progressCache[key] = ChallengeProgress.fromJson(value as Map<String, dynamic>);
        });
      } catch (e) {
        print('⚠️ Error loading progress: $e');
      }
    }

    // Check if rotation is needed
    await _checkAndRotateChallenges(prefs);

    _isLoaded = true;
    print('📅 ChallengeManager loaded: ${_activeChallenges.length} active challenges');
  }

  /// Check if challenges need rotation and generate new ones
  static Future<void> _checkAndRotateChallenges(SharedPreferences prefs) async {
    final now = DateTime.now();
    final lastDaily = prefs.getInt(_kLastDailyRotation);
    final lastWeekly = prefs.getInt(_kLastWeeklyRotation);

    // Check daily rotation (24 hours)
    if (lastDaily == null || _shouldRotateDaily(lastDaily, now)) {
      await _generateDailyChallenge(now);
      await prefs.setInt(_kLastDailyRotation, now.millisecondsSinceEpoch);
      print('🔄 Generated new daily challenge');
    }

    // Check weekly rotation (7 days)
    if (lastWeekly == null || _shouldRotateWeekly(lastWeekly, now)) {
      await _generateWeeklyChallenge(now);
      await prefs.setInt(_kLastWeeklyRotation, now.millisecondsSinceEpoch);
      print('🔄 Generated new weekly challenge');
    }
  }

  static bool _shouldRotateDaily(int lastRotationMs, DateTime now) {
    final lastRotation = DateTime.fromMillisecondsSinceEpoch(lastRotationMs);
    return now.difference(lastRotation).inHours >= 24;
  }

  static bool _shouldRotateWeekly(int lastRotationMs, DateTime now) {
    final lastRotation = DateTime.fromMillisecondsSinceEpoch(lastRotationMs);
    return now.difference(lastRotation).inDays >= 7;
  }

  /// Generate a new daily challenge
  static Future<void> _generateDailyChallenge(DateTime now) async {
    // Remove expired daily challenges
    _activeChallenges.removeWhere((key, challenge) =>
      challenge.type == ChallengeType.daily && challenge.isExpired
    );

    final random = Random(now.day + now.month * 100 + now.year * 10000);
    final objectives = [
      (ChallengeObjective.landXTimes, 3, 'Land successfully 3 times', 100),
      (ChallengeObjective.scoreXPoints, 5000, 'Score 5,000 points', 150),
      (ChallengeObjective.collectXPowerUps, 5, 'Collect 5 power-ups', 100),
      (ChallengeObjective.completeInXSeconds, 10, 'Complete a stage in <10s', 200),
      (ChallengeObjective.saveXFuel, 80, 'Land with 80%+ fuel', 150),
      (ChallengeObjective.perfectLandings, 2, 'Get 2 perfect landings', 200),
      (ChallengeObjective.useShield, 2, 'Use shield 2 times', 100),
    ];

    final selected = objectives[random.nextInt(objectives.length)];
    final challengeId = 'daily_${now.year}_${now.month}_${now.day}';

    final challenge = Challenge(
      id: challengeId,
      type: ChallengeType.daily,
      title: 'Daily Challenge',
      description: selected.$3,
      objective: selected.$1,
      targetCount: selected.$2,
      rewardPoints: selected.$4,
      icon: Challenge._getIconForObjective(selected.$1),
      color: Challenge._getColorForType(ChallengeType.daily),
      startTime: DateTime(now.year, now.month, now.day),
      endTime: DateTime(now.year, now.month, now.day, 23, 59, 59),
    );

    _activeChallenges[challengeId] = challenge;
    _progressCache[challengeId] = ChallengeProgress(
      challengeId: challengeId,
      currentCount: 0,
      completed: false,
      rewardClaimed: false,
    );

    await _save();
  }

  /// Generate a new weekly challenge
  static Future<void> _generateWeeklyChallenge(DateTime now) async {
    // Remove expired weekly challenges
    _activeChallenges.removeWhere((key, challenge) =>
      challenge.type == ChallengeType.weekly && challenge.isExpired
    );

    // Get week number
    final weekNumber = _getWeekNumber(now);
    final random = Random(weekNumber + now.year * 1000);

    final objectives = [
      (ChallengeObjective.landXTimes, 15, 'Land successfully 15 times', 500),
      (ChallengeObjective.scoreXPoints, 25000, 'Score 25,000 points', 750),
      (ChallengeObjective.collectXPowerUps, 25, 'Collect 25 power-ups', 600),
      (ChallengeObjective.perfectLandings, 10, 'Get 10 perfect landings', 800),
      (ChallengeObjective.rescueAstronauts, 10, 'Rescue 10 astronauts', 700),
      (ChallengeObjective.touchCheckpoints, 20, 'Touch 20 checkpoints', 600),
      (ChallengeObjective.winTimeTrials, 5, 'Win 5 time trials', 900),
    ];

    final selected = objectives[random.nextInt(objectives.length)];
    final challengeId = 'weekly_${now.year}_W$weekNumber';

    // Calculate week start (Monday) and end (Sunday)
    final weekStart = _getWeekStart(now);
    final weekEnd = weekStart.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    final challenge = Challenge(
      id: challengeId,
      type: ChallengeType.weekly,
      title: 'Weekly Challenge',
      description: selected.$3,
      objective: selected.$1,
      targetCount: selected.$2,
      rewardPoints: selected.$4,
      icon: Challenge._getIconForObjective(selected.$1),
      color: Challenge._getColorForType(ChallengeType.weekly),
      startTime: weekStart,
      endTime: weekEnd,
    );

    _activeChallenges[challengeId] = challenge;
    _progressCache[challengeId] = ChallengeProgress(
      challengeId: challengeId,
      currentCount: 0,
      completed: false,
      rewardClaimed: false,
    );

    await _save();
  }

  static int _getWeekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysSinceFirstDay = date.difference(firstDayOfYear).inDays;
    return (daysSinceFirstDay / 7).ceil() + 1;
  }

  static DateTime _getWeekStart(DateTime date) {
    final weekday = date.weekday;
    return DateTime(date.year, date.month, date.day).subtract(Duration(days: weekday - 1));
  }

  /// Save challenges and progress to storage
  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();

    // Save challenges (convert to JSON list)
    final challengesList = _activeChallenges.values.map((c) => c.toJson()).toList();
    await prefs.setString(_kActiveChallenges, jsonEncode(challengesList));

    // Save progress
    final progressMap = <String, dynamic>{};
    _progressCache.forEach((key, value) {
      progressMap[key] = value.toJson();
    });
    await prefs.setString(_kChallengeProgress, jsonEncode(progressMap));
  }

  /// Get all active challenges
  static List<Challenge> getActiveChallenges() {
    if (!_isLoaded) {
      throw StateError('ChallengeManager not loaded. Call load() first.');
    }
    return _activeChallenges.values.where((c) => c.isActive).toList();
  }

  /// Get daily challenge
  static Challenge? getDailyChallenge() {
    return _activeChallenges.values
        .where((c) => c.type == ChallengeType.daily && c.isActive)
        .firstOrNull;
  }

  /// Get weekly challenge
  static Challenge? getWeeklyChallenge() {
    return _activeChallenges.values
        .where((c) => c.type == ChallengeType.weekly && c.isActive)
        .firstOrNull;
  }

  /// Get progress for a challenge
  static ChallengeProgress? getProgress(String challengeId) {
    return _progressCache[challengeId];
  }

  /// Increment challenge progress
  static Future<bool> incrementProgress(
    ChallengeObjective objective,
    {int amount = 1}
  ) async {
    if (!_isLoaded) await load();

    bool anyCompleted = false;

    // Find all active challenges matching this objective
    for (final challenge in _activeChallenges.values) {
      if (challenge.objective == objective && challenge.isActive) {
        final progress = _progressCache[challenge.id];
        if (progress != null && !progress.completed) {
          final newCount = progress.currentCount + amount;
          final nowCompleted = newCount >= challenge.targetCount;

          _progressCache[challenge.id] = progress.copyWith(
            currentCount: newCount,
            completed: nowCompleted,
            completedAt: nowCompleted ? DateTime.now() : null,
          );

          if (nowCompleted && !progress.completed) {
            anyCompleted = true;
            print('🎉 Challenge completed: ${challenge.title}');
          }
        }
      }
    }

    if (anyCompleted) {
      await _save();
    }

    return anyCompleted;
  }

  /// Claim reward for a completed challenge
  static Future<int> claimReward(String challengeId) async {
    if (!_isLoaded) await load();

    final challenge = _activeChallenges[challengeId];
    final progress = _progressCache[challengeId];

    if (challenge == null || progress == null) {
      throw StateError('Challenge not found: $challengeId');
    }

    if (!progress.completed) {
      throw StateError('Challenge not completed yet');
    }

    if (progress.rewardClaimed) {
      throw StateError('Reward already claimed');
    }

    // Mark reward as claimed
    _progressCache[challengeId] = progress.copyWith(rewardClaimed: true);
    await _save();

    print('💰 Claimed ${challenge.rewardPoints} points for ${challenge.title}');
    return challenge.rewardPoints;
  }

  /// Reset all data (for testing)
  static Future<void> reset() async {
    _activeChallenges.clear();
    _progressCache.clear();
    _isLoaded = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kActiveChallenges);
    await prefs.remove(_kChallengeProgress);
    await prefs.remove(_kLastDailyRotation);
    await prefs.remove(_kLastWeeklyRotation);

    print('🔄 ChallengeManager reset');
  }
}
