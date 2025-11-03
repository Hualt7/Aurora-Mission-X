import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/leaderboard_entry.dart';

/// Service for managing leaderboards using SharedPreferences
class LeaderboardStore {
  static const _kLeaderboardData = 'leaderboard_data_v1';
  static const _kPlayerName = 'player_name_v1';
  static const _kMaxEntriesPerStage = 10; // Top 10 per stage

  // In-memory cache: stage -> list of entries
  static final Map<int, List<LeaderboardEntry>> _leaderboardCache = {};
  static String? _cachedPlayerName;
  static bool _isLoaded = false;

  /// Load all leaderboard data from SharedPreferences
  static Future<void> load() async {
    if (_isLoaded) return;

    final prefs = await SharedPreferences.getInstance();

    // Load leaderboard entries
    final leaderboardJson = prefs.getString(_kLeaderboardData);
    if (leaderboardJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(leaderboardJson);
        _leaderboardCache.clear();
        data.forEach((key, value) {
          final stage = int.parse(key);
          final List<dynamic> entriesList = value as List;
          _leaderboardCache[stage] = entriesList
              .map((json) => LeaderboardEntry.fromJson(json))
              .toList();
        });
      } catch (e) {
        print('Error loading leaderboard data: $e');
      }
    }

    // Load saved player name
    _cachedPlayerName = prefs.getString(_kPlayerName);

    _isLoaded = true;
  }

  /// Save all leaderboard data to SharedPreferences
  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();

    // Save leaderboard entries
    final leaderboardData = <String, dynamic>{};
    _leaderboardCache.forEach((stage, entries) {
      leaderboardData[stage.toString()] = entries.map((e) => e.toJson()).toList();
    });
    await prefs.setString(_kLeaderboardData, jsonEncode(leaderboardData));

    // Save player name if it exists
    if (_cachedPlayerName != null) {
      await prefs.setString(_kPlayerName, _cachedPlayerName!);
    }
  }

  /// Get leaderboard entries for a specific stage, sorted by composite score (lower is better)
  static List<LeaderboardEntry> getLeaderboard(int stage) {
    if (!_isLoaded) {
      throw StateError('LeaderboardStore not loaded. Call load() first.');
    }

    final entries = _leaderboardCache[stage] ?? [];
    
    // Sort by composite score (lower is better)
    final sorted = List<LeaderboardEntry>.from(entries);
    sorted.sort((a, b) => a.compositeScore.compareTo(b.compositeScore));
    
    return sorted;
  }

  /// Get all leaderboard entries across all stages
  static List<LeaderboardEntry> getAllEntries() {
    if (!_isLoaded) {
      throw StateError('LeaderboardStore not loaded. Call load() first.');
    }

    final allEntries = <LeaderboardEntry>[];
    _leaderboardCache.values.forEach((entries) {
      allEntries.addAll(entries);
    });

    // Sort by composite score
    allEntries.sort((a, b) => a.compositeScore.compareTo(b.compositeScore));
    
    return allEntries;
  }

  /// Get available stages that have leaderboard entries
  static List<int> getAvailableStages() {
    if (!_isLoaded) {
      throw StateError('LeaderboardStore not loaded. Call load() first.');
    }

    final stages = _leaderboardCache.keys.toList();
    stages.sort();
    return stages;
  }

  /// Add a new leaderboard entry
  static Future<bool> addEntry(LeaderboardEntry entry) async {
    if (!_isLoaded) await load();

    // Get current leaderboard for this stage
    final stageEntries = _leaderboardCache[entry.stage] ?? [];
    
    // Add the new entry
    stageEntries.add(entry);
    
    // Sort by composite score (lower is better)
    stageEntries.sort((a, b) => a.compositeScore.compareTo(b.compositeScore));
    
    // Keep only top N entries
    if (stageEntries.length > _kMaxEntriesPerStage) {
      stageEntries.removeRange(_kMaxEntriesPerStage, stageEntries.length);
    }
    
    // Check if this entry made it into the top N
    final madeLeaderboard = stageEntries.any((e) => e.id == entry.id);
    
    // Update cache
    _leaderboardCache[entry.stage] = stageEntries;
    
    // Save to disk
    await _save();
    
    return madeLeaderboard;
  }

  /// Get the saved player name (or null if not set)
  static String? getPlayerName() {
    return _cachedPlayerName;
  }

  /// Save player name for future use
  static Future<void> savePlayerName(String name) async {
    if (!_isLoaded) await load();
    
    _cachedPlayerName = name.trim();
    await _save();
  }

  /// Check if a time would make it into the leaderboard for a stage
  static bool wouldMakeLeaderboard(int stage, double timeSeconds) {
    if (!_isLoaded) return true; // If not loaded, assume it would make it

    final entries = _leaderboardCache[stage] ?? [];
    
    // If less than max entries, it automatically makes it
    if (entries.length < _kMaxEntriesPerStage) return true;
    
    // Check if this time is better than the worst entry
    final worstEntry = entries.last;
    return timeSeconds < worstEntry.timeSeconds;
  }

  /// Get the rank for a specific entry ID in a stage (1-indexed)
  static int? getEntryRank(int stage, String entryId) {
    final entries = getLeaderboard(stage);
    
    for (int i = 0; i < entries.length; i++) {
      if (entries[i].id == entryId) {
        return i + 1; // 1-indexed rank
      }
    }
    
    return null;
  }

  /// Get statistics for a player across all stages
  static PlayerStats getPlayerStats(String playerName) {
    if (!_isLoaded) {
      throw StateError('LeaderboardStore not loaded. Call load() first.');
    }

    final allEntries = getAllEntries();
    final playerEntries = allEntries.where((e) => e.playerName == playerName).toList();

    if (playerEntries.isEmpty) {
      return PlayerStats(
        playerName: playerName,
        totalEntries: 0,
        bestStage: null,
        bestTime: null,
        averageTime: null,
      );
    }

    final bestEntry = playerEntries.first; // Already sorted by composite score
    final avgTime = playerEntries.fold<double>(0, (sum, e) => sum + e.timeSeconds) / playerEntries.length;

    return PlayerStats(
      playerName: playerName,
      totalEntries: playerEntries.length,
      bestStage: bestEntry.stage,
      bestTime: bestEntry.timeSeconds,
      averageTime: avgTime,
    );
  }

  /// Clear all leaderboard data (for debugging/testing)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLeaderboardData);
    _leaderboardCache.clear();
    _isLoaded = true; // Keep loaded with empty cache
  }

  /// Clear leaderboard for a specific stage
  static Future<void> clearStage(int stage) async {
    if (!_isLoaded) await load();
    _leaderboardCache.remove(stage);
    await _save();
  }
}

/// Player statistics across all leaderboards
class PlayerStats {
  final String playerName;
  final int totalEntries;
  final int? bestStage;
  final double? bestTime;
  final double? averageTime;

  const PlayerStats({
    required this.playerName,
    required this.totalEntries,
    this.bestStage,
    this.bestTime,
    this.averageTime,
  });
}

