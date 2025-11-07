import 'package:cloud_firestore/cloud_firestore.dart';

/// Tournament bracket match between two players
class TournamentMatch {
  final String id;
  final String tournamentId;
  final int round; // 1=quarterfinals, 2=semifinals, 3=finals
  final int matchNumber;
  final String? player1Id;
  final String? player1Name;
  final double? player1Score;
  final String? player2Id;
  final String? player2Name;
  final double? player2Score;
  final String? winnerId;
  final DateTime? completedAt;

  TournamentMatch({
    required this.id,
    required this.tournamentId,
    required this.round,
    required this.matchNumber,
    this.player1Id,
    this.player1Name,
    this.player1Score,
    this.player2Id,
    this.player2Name,
    this.player2Score,
    this.winnerId,
    this.completedAt,
  });

  factory TournamentMatch.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TournamentMatch(
      id: doc.id,
      tournamentId: data['tournamentId'] ?? '',
      round: data['round'] ?? 1,
      matchNumber: data['matchNumber'] ?? 0,
      player1Id: data['player1Id'],
      player1Name: data['player1Name'],
      player1Score: data['player1Score']?.toDouble(),
      player2Id: data['player2Id'],
      player2Name: data['player2Name'],
      player2Score: data['player2Score']?.toDouble(),
      winnerId: data['winnerId'],
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tournamentId': tournamentId,
      'round': round,
      'matchNumber': matchNumber,
      'player1Id': player1Id,
      'player1Name': player1Name,
      'player1Score': player1Score,
      'player2Id': player2Id,
      'player2Name': player2Name,
      'player2Score': player2Score,
      'winnerId': winnerId,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }

  bool get isComplete => winnerId != null;
  bool get hasPlayer1 => player1Id != null;
  bool get hasPlayer2 => player2Id != null;
}

/// Weekly tournament with bracket system
class Tournament {
  final String id;
  final String name;
  final int stage; // Which mission stage to compete on
  final DateTime startDate;
  final DateTime endDate;
  final TournamentStatus status;
  final int maxPlayers; // 8, 16, 32, etc.
  final List<String> registeredPlayerIds;
  final String? championId;
  final String? championName;

  Tournament({
    required this.id,
    required this.name,
    required this.stage,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.maxPlayers = 16,
    this.registeredPlayerIds = const [],
    this.championId,
    this.championName,
  });

  factory Tournament.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Tournament(
      id: doc.id,
      name: data['name'] ?? '',
      stage: data['stage'] ?? 1,
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      status: TournamentStatus.values[data['status'] ?? 0],
      maxPlayers: data['maxPlayers'] ?? 16,
      registeredPlayerIds: List<String>.from(data['registeredPlayerIds'] ?? []),
      championId: data['championId'],
      championName: data['championName'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'stage': stage,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'status': status.index,
      'maxPlayers': maxPlayers,
      'registeredPlayerIds': registeredPlayerIds,
      'championId': championId,
      'championName': championName,
    };
  }

  bool get isFull => registeredPlayerIds.length >= maxPlayers;
  bool get canRegister => status == TournamentStatus.registration && !isFull;
  bool get isActive => status == TournamentStatus.inProgress;
  bool get isComplete => status == TournamentStatus.completed;

  int get registeredCount => registeredPlayerIds.length;
  int get roundCount {
    // Calculate number of rounds based on player count
    if (maxPlayers <= 2) return 1;
    if (maxPlayers <= 4) return 2;
    if (maxPlayers <= 8) return 3;
    if (maxPlayers <= 16) return 4;
    return 5; // 32 players
  }
}

enum TournamentStatus {
  registration, // Players can sign up
  inProgress,   // Tournament is running
  completed,    // Tournament finished
  cancelled,    // Tournament cancelled
}

/// Player's tournament entry with their best score
class TournamentEntry {
  final String tournamentId;
  final String playerId;
  final String playerName;
  final double bestScore;
  final DateTime submittedAt;
  final bool eliminated;

  TournamentEntry({
    required this.tournamentId,
    required this.playerId,
    required this.playerName,
    required this.bestScore,
    required this.submittedAt,
    this.eliminated = false,
  });

  factory TournamentEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TournamentEntry(
      tournamentId: data['tournamentId'] ?? '',
      playerId: data['playerId'] ?? '',
      playerName: data['playerName'] ?? '',
      bestScore: data['bestScore']?.toDouble() ?? 0.0,
      submittedAt: (data['submittedAt'] as Timestamp).toDate(),
      eliminated: data['eliminated'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tournamentId': tournamentId,
      'playerId': playerId,
      'playerName': playerName,
      'bestScore': bestScore,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'eliminated': eliminated,
    };
  }
}
