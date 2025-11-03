/// Model for a leaderboard entry
class LeaderboardEntry {
  final String playerName;
  final int stage;
  final double timeSeconds;
  final double landingSpeed;
  final double fuelRemaining;
  final DateTime timestamp;
  final String id; // Unique identifier

  const LeaderboardEntry({
    required this.playerName,
    required this.stage,
    required this.timeSeconds,
    required this.landingSpeed,
    required this.fuelRemaining,
    required this.timestamp,
    required this.id,
  });

  /// Create from JSON map (for SharedPreferences)
  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      playerName: json['playerName'] as String,
      stage: json['stage'] as int,
      timeSeconds: json['timeSeconds'] as double,
      landingSpeed: json['landingSpeed'] as double,
      fuelRemaining: json['fuelRemaining'] as double,
      timestamp: DateTime.parse(json['timestamp'] as String),
      id: json['id'] as String,
    );
  }

  /// Convert to JSON map (for SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'playerName': playerName,
      'stage': stage,
      'timeSeconds': timeSeconds,
      'landingSpeed': landingSpeed,
      'fuelRemaining': fuelRemaining,
      'timestamp': timestamp.toIso8601String(),
      'id': id,
    };
  }

  /// Calculate a composite score for ranking (lower is better)
  /// Primary: time, Secondary: landing speed, Tertiary: fuel
  double get compositeScore {
    // Time is most important (80% weight)
    // Landing speed (15% weight)
    // Fuel bonus (5% weight, inverted so more fuel = lower score)
    return (timeSeconds * 0.80) + 
           (landingSpeed * 0.15) - 
           (fuelRemaining * 0.05);
  }

  /// Format time as MM:SS.mmm
  String get formattedTime {
    final minutes = timeSeconds ~/ 60;
    final seconds = timeSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toStringAsFixed(3).padLeft(6, '0')}';
  }

  /// Format date as relative time (e.g., "2 hours ago", "Today", "Yesterday")
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins ${mins == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${timestamp.month}/${timestamp.day}/${timestamp.year}';
    }
  }
}

