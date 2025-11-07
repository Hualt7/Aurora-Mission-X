import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tournament.dart';

class TournamentService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get current active tournament
  static Future<Tournament?> getCurrentTournament() async {
    try {
      final now = DateTime.now();
      final snapshot = await _firestore
          .collection('tournaments')
          .where('status', whereIn: [
            TournamentStatus.registration.index,
            TournamentStatus.inProgress.index
          ])
          .where('endDate', isGreaterThan: Timestamp.fromDate(now))
          .orderBy('endDate')
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return Tournament.fromFirestore(snapshot.docs.first);
    } catch (e) {
      print('Error getting current tournament: $e');
      return null;
    }
  }

  /// Get all tournaments (for history)
  static Future<List<Tournament>> getAllTournaments() async {
    try {
      final snapshot = await _firestore
          .collection('tournaments')
          .orderBy('startDate', descending: true)
          .limit(20)
          .get();

      return snapshot.docs.map((doc) => Tournament.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting tournaments: $e');
      return [];
    }
  }

  /// Register player for tournament
  static Future<bool> registerPlayer(
    String tournamentId,
    String playerId,
    String playerName,
  ) async {
    try {
      final tournamentRef = _firestore.collection('tournaments').doc(tournamentId);

      // Use transaction to ensure atomic update
      await _firestore.runTransaction((transaction) async {
        final tournamentDoc = await transaction.get(tournamentRef);
        if (!tournamentDoc.exists) throw Exception('Tournament not found');

        final tournament = Tournament.fromFirestore(tournamentDoc);

        // Check if can register
        if (!tournament.canRegister) {
          throw Exception('Tournament registration is closed or full');
        }

        // Check if already registered
        if (tournament.registeredPlayerIds.contains(playerId)) {
          throw Exception('Already registered');
        }

        // Add player to registered list
        final updatedPlayers = [...tournament.registeredPlayerIds, playerId];
        transaction.update(tournamentRef, {
          'registeredPlayerIds': updatedPlayers,
        });
      });

      return true;
    } catch (e) {
      print('Error registering for tournament: $e');
      return false;
    }
  }

  /// Submit score for tournament
  static Future<bool> submitScore(
    String tournamentId,
    String playerId,
    String playerName,
    double score,
  ) async {
    try {
      // Check if this is better than existing score
      final existingEntry = await _firestore
          .collection('tournament_entries')
          .where('tournamentId', isEqualTo: tournamentId)
          .where('playerId', isEqualTo: playerId)
          .limit(1)
          .get();

      if (existingEntry.docs.isNotEmpty) {
        final entry = TournamentEntry.fromFirestore(existingEntry.docs.first);
        if (score <= entry.bestScore) {
          return false; // Score not better than existing
        }

        // Update existing entry
        await existingEntry.docs.first.reference.update({
          'bestScore': score,
          'submittedAt': Timestamp.fromDate(DateTime.now()),
        });
      } else {
        // Create new entry
        final entry = TournamentEntry(
          tournamentId: tournamentId,
          playerId: playerId,
          playerName: playerName,
          bestScore: score,
          submittedAt: DateTime.now(),
        );
        await _firestore.collection('tournament_entries').add(entry.toFirestore());
      }

      return true;
    } catch (e) {
      print('Error submitting tournament score: $e');
      return false;
    }
  }

  /// Get tournament leaderboard
  static Future<List<TournamentEntry>> getLeaderboard(String tournamentId) async {
    try {
      final snapshot = await _firestore
          .collection('tournament_entries')
          .where('tournamentId', isEqualTo: tournamentId)
          .orderBy('bestScore', descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) => TournamentEntry.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting leaderboard: $e');
      return [];
    }
  }

  /// Generate bracket matches for tournament
  static Future<void> generateBracket(String tournamentId) async {
    try {
      final entries = await getLeaderboard(tournamentId);
      if (entries.isEmpty) return;

      // Get tournament to know max players
      final tournamentDoc = await _firestore.collection('tournaments').doc(tournamentId).get();
      final tournament = Tournament.fromFirestore(tournamentDoc);

      // Take top N players based on maxPlayers
      final qualifiedPlayers = entries.take(tournament.maxPlayers).toList();

      // Generate first round matches
      final matchesPerRound = tournament.maxPlayers ~/ 2;
      for (int i = 0; i < matchesPerRound; i++) {
        final player1Index = i;
        final player2Index = qualifiedPlayers.length - 1 - i;

        final match = TournamentMatch(
          id: '',
          tournamentId: tournamentId,
          round: 1,
          matchNumber: i,
          player1Id: qualifiedPlayers[player1Index].playerId,
          player1Name: qualifiedPlayers[player1Index].playerName,
          player1Score: qualifiedPlayers[player1Index].bestScore,
          player2Id: player2Index < qualifiedPlayers.length
              ? qualifiedPlayers[player2Index].playerId
              : null,
          player2Name: player2Index < qualifiedPlayers.length
              ? qualifiedPlayers[player2Index].playerName
              : null,
          player2Score: player2Index < qualifiedPlayers.length
              ? qualifiedPlayers[player2Index].bestScore
              : null,
        );

        await _firestore.collection('tournament_matches').add(match.toFirestore());
      }

      // Update tournament status
      await _firestore.collection('tournaments').doc(tournamentId).update({
        'status': TournamentStatus.inProgress.index,
      });
    } catch (e) {
      print('Error generating bracket: $e');
    }
  }

  /// Get matches for a specific tournament round
  static Future<List<TournamentMatch>> getRoundMatches(
    String tournamentId,
    int round,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('tournament_matches')
          .where('tournamentId', isEqualTo: tournamentId)
          .where('round', isEqualTo: round)
          .orderBy('matchNumber')
          .get();

      return snapshot.docs.map((doc) => TournamentMatch.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting round matches: $e');
      return [];
    }
  }

  /// Advance winner to next round
  static Future<void> advanceWinner(String matchId, String winnerId) async {
    try {
      final matchRef = _firestore.collection('tournament_matches').doc(matchId);
      final matchDoc = await matchRef.get();
      final match = TournamentMatch.fromFirestore(matchDoc);

      // Mark match as complete
      await matchRef.update({
        'winnerId': winnerId,
        'completedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Create next round match if needed
      final nextRound = match.round + 1;
      final nextMatchNumber = match.matchNumber ~/ 2;

      // Check if next round match exists
      final nextMatches = await _firestore
          .collection('tournament_matches')
          .where('tournamentId', isEqualTo: match.tournamentId)
          .where('round', isEqualTo: nextRound)
          .where('matchNumber', isEqualTo: nextMatchNumber)
          .get();

      if (nextMatches.docs.isEmpty) {
        // Create new match for next round
        final winnerEntry = await _getPlayerEntry(match.tournamentId, winnerId);
        final newMatch = TournamentMatch(
          id: '',
          tournamentId: match.tournamentId,
          round: nextRound,
          matchNumber: nextMatchNumber,
          player1Id: winnerId,
          player1Name: winnerEntry?.playerName,
          player1Score: winnerEntry?.bestScore,
        );
        await _firestore.collection('tournament_matches').add(newMatch.toFirestore());
      } else {
        // Add winner to existing match as player2
        final winnerEntry = await _getPlayerEntry(match.tournamentId, winnerId);
        await nextMatches.docs.first.reference.update({
          'player2Id': winnerId,
          'player2Name': winnerEntry?.playerName,
          'player2Score': winnerEntry?.bestScore,
        });
      }
    } catch (e) {
      print('Error advancing winner: $e');
    }
  }

  static Future<TournamentEntry?> _getPlayerEntry(
    String tournamentId,
    String playerId,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('tournament_entries')
          .where('tournamentId', isEqualTo: tournamentId)
          .where('playerId', isEqualTo: playerId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return TournamentEntry.fromFirestore(snapshot.docs.first);
    } catch (e) {
      return null;
    }
  }

  /// Create a new weekly tournament (admin function)
  static Future<String?> createTournament({
    required String name,
    required int stage,
    required DateTime startDate,
    required DateTime endDate,
    int maxPlayers = 16,
  }) async {
    try {
      final tournament = Tournament(
        id: '',
        name: name,
        stage: stage,
        startDate: startDate,
        endDate: endDate,
        status: TournamentStatus.registration,
        maxPlayers: maxPlayers,
      );

      final docRef = await _firestore
          .collection('tournaments')
          .add(tournament.toFirestore());

      return docRef.id;
    } catch (e) {
      print('Error creating tournament: $e');
      return null;
    }
  }
}
