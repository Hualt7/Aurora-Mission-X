// lib/services/progression_store.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medal.dart';
import '../models/mission_stats.dart';
import '../models/flight_recording.dart';
import '../models/achievement.dart';
import '../models/lander_skin.dart';
import '../models/prestige.dart';
import 'leaderboard_store.dart';

/// Service for managing mission progression and medals using SharedPreferences
class ProgressionStore {
  static const _kMissionStats = 'mission_stats_v1';
  static const _kAIBattleStats = 'ai_battle_stats_v1';
  static const _kTutorialCompleted = 'tutorial_completed';
  static const _kAppTourCompleted = 'app_tour_completed';
  static const _kReplayLibrary = 'replay_library_v1';
  static const _kAchievements = 'achievements_v1';
  static const _kSkins = 'skins_v1';
  static const _kSelectedSkin = 'selected_skin';
  static const _kPrestige = 'prestige_v1';

  // In-memory cache
  static final Map<int, MissionStats> _missionCache = {};
  static final Map<int, AIBattleStats> _aiBattleCache = {};
  static final Map<int, List<FlightRecording>> _replayCache = {};
  static final Map<AchievementType, AchievementProgress> _achievementCache = {};
  static final Map<LanderSkinType, SkinUnlockData> _skinCache = {};
  static final Map<int, StagePrestige> _prestigeCache = {};
  static bool _isLoaded = false;
  static bool _tutorialCompleted = false;
  static bool _appTourCompleted = false;
  static LanderSkinType _selectedSkin = LanderSkinType.default_;

  // Replay storage limit per stage
  static const int _maxReplaysPerStage = 3;

  /// Load all progression data from SharedPreferences
  static Future<void> load() async {
    if (_isLoaded) return;

    final prefs = await SharedPreferences.getInstance();

    // Load mission stats
    final missionJson = prefs.getString(_kMissionStats);
    if (missionJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(missionJson);
        _missionCache.clear();
        data.forEach((key, value) {
          final stage = int.parse(key);
          _missionCache[stage] = MissionStats.fromJson(value);
        });
      } catch (e) {
        print('Error loading mission stats: $e');
      }
    }

    // Load AI battle stats
    final aiJson = prefs.getString(_kAIBattleStats);
    if (aiJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(aiJson);
        _aiBattleCache.clear();
        data.forEach((key, value) {
          final battleId = int.parse(key);
          _aiBattleCache[battleId] = AIBattleStats.fromJson(value);
        });
      } catch (e) {
        print('Error loading AI battle stats: $e');
      }
    }

    // Load tutorial completion status
    _tutorialCompleted = prefs.getBool(_kTutorialCompleted) ?? false;

    // Load app tour completion status
    _appTourCompleted = prefs.getBool(_kAppTourCompleted) ?? false;

    // Load replay library
    final replayJson = prefs.getString(_kReplayLibrary);
    if (replayJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(replayJson);
        _replayCache.clear();
        data.forEach((key, value) {
          final stage = int.parse(key);
          final replays = (value as List)
              .map((r) => FlightRecording.fromJson(r as Map<String, dynamic>))
              .toList();
          _replayCache[stage] = replays;
        });
      } catch (e) {
        print('Error loading replay library: $e');
      }
    }

    // Load achievements
    final achievementJson = prefs.getString(_kAchievements);
    if (achievementJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(achievementJson);
        _achievementCache.clear();
        data.forEach((key, value) {
          final type = AchievementType.values[int.parse(key)];
          _achievementCache[type] = AchievementProgress.fromJson(value);
        });
      } catch (e) {
        print('Error loading achievements: $e');
      }
    } else {
      // Initialize all achievements with 0 progress
      for (final type in AchievementType.values) {
        _achievementCache[type] = AchievementProgress(
          type: type,
          currentCount: 0,
          unlocked: false,
        );
      }
    }

    // Load skins
    final skinJson = prefs.getString(_kSkins);
    if (skinJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(skinJson);
        _skinCache.clear();
        data.forEach((key, value) {
          final type = LanderSkinType.values[int.parse(key)];
          _skinCache[type] = SkinUnlockData.fromJson(value);
        });
      } catch (e) {
        print('Error loading skins: $e');
      }
    } else {
      // Initialize all skins as locked except default
      for (final type in LanderSkinType.values) {
        _skinCache[type] = SkinUnlockData(
          type: type,
          unlocked: type == LanderSkinType.default_,
        );
      }
    }

    // Load selected skin
    final selectedSkinIndex = prefs.getInt(_kSelectedSkin);
    if (selectedSkinIndex != null) {
      _selectedSkin = LanderSkinType.values[selectedSkinIndex];
    }

    // Load prestige data
    final prestigeJson = prefs.getString(_kPrestige);
    if (prestigeJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(prestigeJson);
        _prestigeCache.clear();
        data.forEach((key, value) {
          final stage = int.parse(key);
          _prestigeCache[stage] = StagePrestige.fromJson(value);
        });
      } catch (e) {
        print('Error loading prestige: $e');
      }
    }

    _isLoaded = true;
  }

  /// Save all progression data to SharedPreferences
  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();

    // Save mission stats
    final missionData = <String, dynamic>{};
    _missionCache.forEach((stage, stats) {
      missionData[stage.toString()] = stats.toJson();
    });
    await prefs.setString(_kMissionStats, jsonEncode(missionData));

    // Save AI battle stats
    final aiData = <String, dynamic>{};
    _aiBattleCache.forEach((battleId, stats) {
      aiData[battleId.toString()] = stats.toJson();
    });
    await prefs.setString(_kAIBattleStats, jsonEncode(aiData));

    // Save replay library
    final replayData = <String, dynamic>{};
    _replayCache.forEach((stage, replays) {
      replayData[stage.toString()] = replays.map((r) => r.toJson()).toList();
    });
    await prefs.setString(_kReplayLibrary, jsonEncode(replayData));

    // Save achievements
    final achievementData = <String, dynamic>{};
    _achievementCache.forEach((type, progress) {
      achievementData[type.index.toString()] = progress.toJson();
    });
    await prefs.setString(_kAchievements, jsonEncode(achievementData));

    // Save skins
    final skinData = <String, dynamic>{};
    _skinCache.forEach((type, unlockData) {
      skinData[type.index.toString()] = unlockData.toJson();
    });
    await prefs.setString(_kSkins, jsonEncode(skinData));

    // Save selected skin
    await prefs.setInt(_kSelectedSkin, _selectedSkin.index);

    // Save prestige data
    final prestigeData = <String, dynamic>{};
    _prestigeCache.forEach((stage, prestige) {
      prestigeData[stage.toString()] = prestige.toJson();
    });
    await prefs.setString(_kPrestige, jsonEncode(prestigeData));
  }

  // ========== MISSION PROGRESSION ==========

  /// Get stats for a specific mission stage
  static MissionStats getMissionStats(int stage) {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return _missionCache[stage] ?? MissionStats(stage: stage);
  }

  /// Get all mission stats
  static Map<int, MissionStats> getAllMissionStats() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return Map.unmodifiable(_missionCache);
  }

  /// Check if a stage is unlocked
  static bool isStageUnlocked(int stage) {
    if (!_isLoaded) return false;
    if (stage == 1) return true; // First stage always unlocked

    final previousStats = getMissionStats(stage - 1);
    return previousStats.isCompleted;
  }

  /// Record a mission attempt and update stats if performance improved
  static Future<void> recordMissionAttempt({
    required int stage,
    required MissionPerformance performance,
    required double maxSpeed,
    required double maxTime,
  }) async {
    if (!_isLoaded) await load();

    final currentStats = getMissionStats(stage);
    final newMedal = performance.getMedal(maxSpeed: maxSpeed, maxTime: maxTime);
    
    // Increment attempts
    final newAttempts = currentStats.attempts + 1;

    // Update best medal if improved
    final bestMedal = newMedal.index > currentStats.bestMedal.index
        ? newMedal
        : currentStats.bestMedal;

    // Update best scores if improved
    final bestSpeed = _updateBest(
      currentStats.bestLandingSpeed,
      performance.landingSpeed,
      lowerIsBetter: true,
      onlyIfSuccess: !performance.crashed,
    );

    final bestFuel = _updateBest(
      currentStats.bestFuelRemaining,
      performance.fuelRemaining,
      lowerIsBetter: false,
      onlyIfSuccess: !performance.crashed,
    );

    final bestTime = _updateBest(
      currentStats.bestTimeSeconds,
      performance.timeSeconds,
      lowerIsBetter: true,
      onlyIfSuccess: !performance.crashed,
    );

    // Create updated stats
    final updatedStats = currentStats.copyWith(
      bestMedal: bestMedal,
      attempts: newAttempts,
      bestLandingSpeed: bestSpeed,
      bestFuelRemaining: bestFuel,
      bestTimeSeconds: bestTime,
    );

    _missionCache[stage] = updatedStats;
    await _save();
    
    // Debug logging
    print('💾 SAVED Stage $stage: Medal=${bestMedal.displayName}, Attempts=${newAttempts}');
  }

  /// Helper to update best score
  static double? _updateBest(
    double? current,
    double newValue, {
    required bool lowerIsBetter,
    required bool onlyIfSuccess,
  }) {
    if (onlyIfSuccess == false) return current; // Don't update on crash
    if (current == null) return newValue;

    if (lowerIsBetter) {
      return newValue < current ? newValue : current;
    } else {
      return newValue > current ? newValue : current;
    }
  }

  /// Get total completion percentage across all stages
  static double getOverallCompletion(int totalStages) {
    if (!_isLoaded) return 0.0;
    
    int completedCount = 0;
    for (int i = 1; i <= totalStages; i++) {
      final stats = getMissionStats(i);
      if (stats.isCompleted) completedCount++;
    }
    
    return (completedCount / totalStages * 100);
  }

  /// Get total number of attempts across all missions
  static int getTotalAttempts() {
    if (!_isLoaded) return 0;
    return _missionCache.values.fold(0, (sum, stats) => sum + stats.attempts);
  }

  // ========== AI BATTLE PROGRESSION ==========

  /// Get AI battle stats
  static AIBattleStats getAIBattleStats(int battleId) {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return _aiBattleCache[battleId] ?? AIBattleStats(battleId: battleId);
  }

  /// Get all AI battle stats
  static Map<int, AIBattleStats> getAllAIBattleStats() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return Map.unmodifiable(_aiBattleCache);
  }

  /// Record an AI battle result
  static Future<void> recordAIBattle({
    required int battleId,
    required bool playerWon,
    required double playerScore,
    required double aiScore,
    required int roundNumber,
  }) async {
    if (!_isLoaded) await load();

    final currentStats = getAIBattleStats(battleId);
    
    final newBattles = currentStats.totalBattles + 1;
    final newWins = playerWon ? currentStats.playerWins + 1 : currentStats.playerWins;
    final newLosses = !playerWon ? currentStats.playerLosses + 1 : currentStats.playerLosses;
    
    // Track AI improvement (higher scores over time = AI learning)
    final aiScores = List<double>.from(currentStats.aiScoreHistory);
    aiScores.add(aiScore);
    
    // Keep last 20 scores for trend analysis
    if (aiScores.length > 20) {
      aiScores.removeAt(0);
    }

    // Update best player score
    final bestPlayerScore = currentStats.bestPlayerScore == null
        ? playerScore
        : (playerScore > currentStats.bestPlayerScore! ? playerScore : currentStats.bestPlayerScore);

    final updatedStats = AIBattleStats(
      battleId: battleId,
      totalBattles: newBattles,
      playerWins: newWins,
      playerLosses: newLosses,
      bestPlayerScore: bestPlayerScore,
      aiScoreHistory: aiScores,
      lastRoundNumber: roundNumber,
    );

    _aiBattleCache[battleId] = updatedStats;
    await _save();
  }

  /// Reset all progression (for debugging/testing)
  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kMissionStats);
    await prefs.remove(_kAIBattleStats);
    _missionCache.clear();
    _aiBattleCache.clear();

    // Also clear leaderboards
    try {
      await LeaderboardStore.clearAll();
      print('✅ Leaderboards cleared');
    } catch (e) {
      print('Note: Could not clear leaderboards: $e');
    }

    // Keep loaded with empty cache instead of marking as not loaded
    // This prevents "not loaded" errors when the app continues running
  }

  /// Reset specific mission (for debugging/testing)
  static Future<void> resetMission(int stage) async {
    if (!_isLoaded) await load();
    _missionCache.remove(stage);
    await _save();
  }

  /// Unlock all stages up to maxStage (for debugging/testing)
  /// Creates completed missions with bronze medals for all stages
  static Future<void> setHighestUnlockedStage(int maxStage) async {
    if (!_isLoaded) await load();
    
    // Create completed stats for all stages up to maxStage
    for (int stage = 1; stage <= maxStage; stage++) {
      final currentStats = getMissionStats(stage);
      
      // If stage doesn't have any completion yet, give it a bronze medal
      if (!currentStats.isCompleted) {
        final completedStats = MissionStats(
          stage: stage,
          bestMedal: Medal.bronze,
          attempts: 1,
          bestLandingSpeed: 100.0,
          bestFuelRemaining: 50.0,
          bestTimeSeconds: 20.0,
        );
        _missionCache[stage] = completedStats;
      }
    }
    
    await _save();
    print('🔓 DEBUG: Unlocked all stages up to stage $maxStage');
  }

  // ========== TUTORIAL TRACKING ==========

  /// Check if tutorial has been completed
  static bool isTutorialCompleted() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return _tutorialCompleted;
  }

  /// Mark tutorial as completed
  static Future<void> markTutorialCompleted() async {
    if (!_isLoaded) await load();
    _tutorialCompleted = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kTutorialCompleted, true);
    print('✅ Tutorial marked as completed');
  }

  /// Reset tutorial status (for debugging/testing)
  static Future<void> resetTutorial() async {
    if (!_isLoaded) await load();
    _tutorialCompleted = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kTutorialCompleted, false);
    print('🔄 Tutorial reset');
  }

  // ========== APP TOUR TRACKING ==========

  /// Check if app tour has been completed
  static bool isAppTourCompleted() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return _appTourCompleted;
  }

  /// Mark app tour as completed
  static Future<void> markAppTourCompleted() async {
    if (!_isLoaded) await load();
    _appTourCompleted = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAppTourCompleted, true);
    print('✅ App tour marked as completed');
  }

  /// Reset app tour status (for debugging/testing)
  static Future<void> resetAppTour() async {
    if (!_isLoaded) await load();
    _appTourCompleted = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAppTourCompleted, false);
    print('🔄 App tour reset');
  }

  // ========== REPLAY LIBRARY ==========

  /// Get all replays for a specific stage
  static List<FlightRecording> getReplaysForStage(int stage) {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return List.unmodifiable(_replayCache[stage] ?? []);
  }

  /// Get all replays across all stages
  static Map<int, List<FlightRecording>> getAllReplays() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return Map.unmodifiable(_replayCache);
  }

  /// Save a flight recording
  /// Keeps only the most recent 3 replays per stage
  static Future<void> saveReplay(FlightRecording recording) async {
    if (!_isLoaded) await load();

    final stage = recording.stage;
    final replays = _replayCache[stage] ?? [];

    // Add new recording at the beginning
    replays.insert(0, recording);

    // Keep only the most recent 3
    if (replays.length > _maxReplaysPerStage) {
      replays.removeRange(_maxReplaysPerStage, replays.length);
    }

    _replayCache[stage] = replays;
    await _save();
    print('💾 Replay saved for stage $stage (${replays.length} total)');
  }

  /// Delete a specific replay
  static Future<void> deleteReplay(int stage, int index) async {
    if (!_isLoaded) await load();

    final replays = _replayCache[stage];
    if (replays != null && index >= 0 && index < replays.length) {
      replays.removeAt(index);
      if (replays.isEmpty) {
        _replayCache.remove(stage);
      }
      await _save();
      print('🗑️ Replay deleted from stage $stage');
    }
  }

  /// Delete all replays for a stage
  static Future<void> deleteAllReplaysForStage(int stage) async {
    if (!_isLoaded) await load();

    _replayCache.remove(stage);
    await _save();
    print('🗑️ All replays deleted for stage $stage');
  }

  /// Clear entire replay library
  static Future<void> clearReplayLibrary() async {
    if (!_isLoaded) await load();

    _replayCache.clear();
    await _save();
    print('🗑️ Replay library cleared');
  }

  // ========== ACHIEVEMENTS ==========

  /// Get achievement progress
  static AchievementProgress getAchievementProgress(AchievementType type) {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return _achievementCache[type] ?? AchievementProgress(
      type: type,
      currentCount: 0,
      unlocked: false,
    );
  }

  /// Get all achievement progress
  static Map<AchievementType, AchievementProgress> getAllAchievements() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return Map.unmodifiable(_achievementCache);
  }

  /// Increment achievement progress
  static Future<bool> incrementAchievement(AchievementType type, {int amount = 1}) async {
    if (!_isLoaded) await load();

    final current = getAchievementProgress(type);
    if (current.unlocked) return false; // Already unlocked

    final achievement = Achievement.getAchievement(type);
    final newCount = current.currentCount + amount;
    final nowUnlocked = newCount >= achievement.targetCount;

    _achievementCache[type] = AchievementProgress(
      type: type,
      currentCount: newCount.clamp(0, achievement.targetCount),
      unlocked: nowUnlocked,
    );

    await _save();

    if (nowUnlocked && !current.unlocked) {
      print('🏆 Achievement Unlocked: ${achievement.title}');
      return true; // Newly unlocked
    }

    return false;
  }

  /// Get unlocked achievement count
  static int getUnlockedCount() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return _achievementCache.values.where((p) => p.unlocked).length;
  }

  // ========== SKINS ==========

  /// Get skin unlock status
  static SkinUnlockData getSkinData(LanderSkinType type) {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return _skinCache[type] ?? SkinUnlockData(type: type, unlocked: false);
  }

  /// Get all skins
  static Map<LanderSkinType, SkinUnlockData> getAllSkins() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return Map.unmodifiable(_skinCache);
  }

  /// Get selected skin
  static LanderSkinType getSelectedSkin() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return _selectedSkin;
  }

  /// Select a skin (must be unlocked)
  static Future<void> selectSkin(LanderSkinType type) async {
    if (!_isLoaded) await load();

    final skinData = getSkinData(type);
    if (!skinData.unlocked) {
      throw StateError('Cannot select locked skin: $type');
    }

    _selectedSkin = type;
    await _save();
    print('🎨 Skin selected: $type');
  }

  /// Unlock a skin
  static Future<void> unlockSkin(LanderSkinType type) async {
    if (!_isLoaded) await load();

    _skinCache[type] = SkinUnlockData(type: type, unlocked: true);
    await _save();
    print('🎨 Skin unlocked: $type');
  }

  // ========== PRESTIGE SYSTEM ==========

  /// Get prestige data for a stage
  static StagePrestige getPrestige(int stage) {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return _prestigeCache[stage] ?? StagePrestige(
      stage: stage,
      highestCompleted: PrestigeTier.normal,
      currentTier: PrestigeTier.normal,
      totalPrestigeScore: 0,
    );
  }

  /// Set the current prestige tier for a stage
  static Future<void> setPrestigeTier(int stage, PrestigeTier tier) async {
    if (!_isLoaded) await load();

    final current = getPrestige(stage);
    _prestigeCache[stage] = current.copyWith(currentTier: tier);
    await _save();
    print('🏆 Stage $stage prestige tier set to: $tier');
  }

  /// Complete a prestige level for a stage
  static Future<void> completePrestige(int stage, PrestigeTier tier, int score) async {
    if (!_isLoaded) await load();

    final current = getPrestige(stage);

    // Update highest completed if this is better
    final newHighest = tier.index > current.highestCompleted.index
        ? tier
        : current.highestCompleted;

    _prestigeCache[stage] = current.copyWith(
      highestCompleted: newHighest,
      totalPrestigeScore: current.totalPrestigeScore + score,
    );

    await _save();
    print('🏆 Stage $stage completed at $tier prestige! Total score: ${current.totalPrestigeScore + score}');
  }

  /// Get all prestige data
  static Map<int, StagePrestige> getAllPrestige() {
    if (!_isLoaded) {
      throw StateError('ProgressionStore not loaded. Call load() first.');
    }
    return Map.unmodifiable(_prestigeCache);
  }

  /// Check if a stage has any prestige progress
  static bool hasPrestigeProgress(int stage) {
    final prestige = getPrestige(stage);
    return prestige.highestCompleted != PrestigeTier.normal;
  }
}



/// Statistics for AI battle mode
class AIBattleStats {
  final int battleId;
  final int totalBattles;
  final int playerWins;
  final int playerLosses;
  final double? bestPlayerScore;
  final List<double> aiScoreHistory; // Track AI improvement over time
  final int lastRoundNumber;

  const AIBattleStats({
    required this.battleId,
    this.totalBattles = 0,
    this.playerWins = 0,
    this.playerLosses = 0,
    this.bestPlayerScore,
    this.aiScoreHistory = const [],
    this.lastRoundNumber = 0,
  });

  /// Win rate percentage
  double get winRate {
    if (totalBattles == 0) return 0.0;
    return (playerWins / totalBattles * 100);
  }

  /// Check if AI is improving (compare recent scores to earlier ones)
  double get aiImprovementTrend {
    if (aiScoreHistory.length < 4) return 0.0;

    final halfPoint = aiScoreHistory.length ~/ 2;
    final firstHalf = aiScoreHistory.sublist(0, halfPoint);
    final secondHalf = aiScoreHistory.sublist(halfPoint);

    final avgFirst = firstHalf.reduce((a, b) => a + b) / firstHalf.length;
    final avgSecond = secondHalf.reduce((a, b) => a + b) / secondHalf.length;

    // Positive = AI is improving, Negative = AI is getting worse
    return ((avgSecond - avgFirst) / avgFirst * 100);
  }

  factory AIBattleStats.fromJson(Map<String, dynamic> json) {
    return AIBattleStats(
      battleId: json['battleId'] as int,
      totalBattles: json['totalBattles'] as int? ?? 0,
      playerWins: json['playerWins'] as int? ?? 0,
      playerLosses: json['playerLosses'] as int? ?? 0,
      bestPlayerScore: json['bestPlayerScore'] as double?,
      aiScoreHistory: (json['aiScoreHistory'] as List?)?.cast<double>() ?? [],
      lastRoundNumber: json['lastRoundNumber'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'battleId': battleId,
      'totalBattles': totalBattles,
      'playerWins': playerWins,
      'playerLosses': playerLosses,
      'bestPlayerScore': bestPlayerScore,
      'aiScoreHistory': aiScoreHistory,
      'lastRoundNumber': lastRoundNumber,
    };
  }
}

