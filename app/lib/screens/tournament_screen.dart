import 'package:flutter/material.dart';
import '../models/tournament.dart';
import '../services/tournament_service.dart';
import '../services/firestore_service.dart';
import '../theme/aurora_theme.dart';
import '../widgets/aurora_button.dart';
import '../data/missions.dart';
import 'game_screen.dart';
import '../routes/fade_route.dart';

class TournamentScreen extends StatefulWidget {
  const TournamentScreen({super.key});

  @override
  State<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState extends State<TournamentScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Tournament? _currentTournament;
  List<TournamentMatch> _currentRoundMatches = [];
  List<TournamentEntry> _leaderboard = [];
  bool _loading = true;
  bool _isRegistered = false;
  int _selectedRound = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadTournamentData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTournamentData() async {
    setState(() => _loading = true);

    final tournament = await TournamentService.getCurrentTournament();
    if (tournament != null) {
      final userId = await FirestoreService.getCurrentUserId();
      final matches = await TournamentService.getRoundMatches(tournament.id, _selectedRound);
      final leaderboard = await TournamentService.getLeaderboard(tournament.id);

      setState(() {
        _currentTournament = tournament;
        _currentRoundMatches = matches;
        _leaderboard = leaderboard;
        _isRegistered = userId != null && tournament.registeredPlayerIds.contains(userId);
        _loading = false;
      });
    } else {
      setState(() {
        _currentTournament = null;
        _loading = false;
      });
    }
  }

  Future<void> _registerForTournament() async {
    if (_currentTournament == null) return;

    final userId = await FirestoreService.getCurrentUserId();
    final userName = await FirestoreService.getCurrentUserName();

    if (userId == null || userName == null) {
      _showMessage('Please sign in to register');
      return;
    }

    final success = await TournamentService.registerPlayer(
      _currentTournament!.id,
      userId,
      userName,
    );

    if (success) {
      _showMessage('Successfully registered!');
      _loadTournamentData();
    } else {
      _showMessage('Registration failed. Tournament may be full.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A0F1A), Color(0xFF111827)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AuroraTheme.cyan),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'WEEKLY TOURNAMENT',
                      style: TextStyle(
                        color: AuroraTheme.cyan,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Orbitron',
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),

              if (_loading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: AuroraTheme.cyan),
                  ),
                )
              else if (_currentTournament == null)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.emoji_events,
                          size: 64,
                          color: AuroraTheme.cyan.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No active tournament',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 18,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Check back soon for the next tournament!',
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                // Tournament info card
                _buildTournamentInfoCard(),

                // Tabs
                TabBar(
                  controller: _tabController,
                  indicatorColor: AuroraTheme.cyan,
                  labelColor: AuroraTheme.cyan,
                  unselectedLabelColor: Colors.white60,
                  tabs: const [
                    Tab(text: 'BRACKET'),
                    Tab(text: 'LEADERBOARD'),
                    Tab(text: 'INFO'),
                  ],
                ),

                // Tab content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildBracketTab(),
                      _buildLeaderboardTab(),
                      _buildInfoTab(),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTournamentInfoCard() {
    final tournament = _currentTournament!;
    final daysLeft = tournament.endDate.difference(DateTime.now()).inDays;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events, color: AuroraTheme.cyan),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tournament.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Orbitron',
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(tournament.status),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _getStatusText(tournament.status),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(Icons.sports_esports, 'Stage ${tournament.stage}'),
              const SizedBox(width: 8),
              _buildInfoChip(Icons.people, '${tournament.registeredCount}/${tournament.maxPlayers}'),
              const SizedBox(width: 8),
              _buildInfoChip(Icons.timer, '$daysLeft days left'),
            ],
          ),
          if (tournament.status == TournamentStatus.registration && !_isRegistered)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: AuroraButton(
                label: 'REGISTER NOW',
                onTap: _registerForTournament,
                style: AuroraButtonStyle.filled,
              ),
            )
          else if (_isRegistered)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.greenAccent, size: 16),
                  const SizedBox(width: 8),
                  const Text(
                    'Registered',
                    style: TextStyle(color: Colors.greenAccent, fontSize: 14),
                  ),
                  const Spacer(),
                  AuroraButton(
                    label: 'PLAY MISSION',
                    onTap: () => _playTournamentMission(),
                    style: AuroraButtonStyle.filled,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBracketTab() {
    if (_currentTournament!.status == TournamentStatus.registration) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.schedule,
              size: 48,
              color: Colors.white38,
            ),
            const SizedBox(height: 16),
            const Text(
              'Bracket will be generated\nwhen tournament starts',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Round selector
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text(
                'Round:',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_currentTournament!.roundCount, (index) {
                      final round = index + 1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_getRoundName(round)),
                          selected: _selectedRound == round,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedRound = round);
                              _loadRoundMatches();
                            }
                          },
                          selectedColor: AuroraTheme.cyan,
                          labelStyle: TextStyle(
                            color: _selectedRound == round ? Colors.black : Colors.white70,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Matches
        Expanded(
          child: _currentRoundMatches.isEmpty
              ? const Center(
                  child: Text(
                    'No matches yet',
                    style: TextStyle(color: Colors.white60),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _currentRoundMatches.length,
                  itemBuilder: (context, index) {
                    return _buildMatchCard(_currentRoundMatches[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMatchCard(TournamentMatch match) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: match.isComplete
              ? Colors.greenAccent.withOpacity(0.3)
              : AuroraTheme.cyan.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Match ${match.matchNumber + 1}',
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
              fontFamily: 'Orbitron',
            ),
          ),
          const SizedBox(height: 12),
          _buildPlayerRow(
            match.player1Name ?? 'TBD',
            match.player1Score,
            match.winnerId == match.player1Id,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'VS',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _buildPlayerRow(
            match.player2Name ?? 'TBD',
            match.player2Score,
            match.winnerId == match.player2Id,
          ),
          if (match.isComplete)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.greenAccent, size: 16),
                  const SizedBox(width: 8),
                  const Text(
                    'Match Complete',
                    style: TextStyle(color: Colors.greenAccent, fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlayerRow(String name, double? score, bool isWinner) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWinner
            ? Colors.greenAccent.withOpacity(0.1)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: isWinner
            ? Border.all(color: Colors.greenAccent, width: 2)
            : null,
      ),
      child: Row(
        children: [
          if (isWinner)
            const Icon(Icons.emoji_events, color: Colors.greenAccent, size: 20)
          else
            const SizedBox(width: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                color: isWinner ? Colors.greenAccent : Colors.white,
                fontSize: 16,
                fontWeight: isWinner ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          if (score != null)
            Text(
              score.toStringAsFixed(0),
              style: TextStyle(
                color: isWinner ? Colors.greenAccent : AuroraTheme.cyan,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardTab() {
    return _leaderboard.isEmpty
        ? const Center(
            child: Text(
              'No scores submitted yet',
              style: TextStyle(color: Colors.white60),
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _leaderboard.length,
            itemBuilder: (context, index) {
              final entry = _leaderboard[index];
              return _buildLeaderboardEntry(entry, index + 1);
            },
          );
  }

  Widget _buildLeaderboardEntry(TournamentEntry entry, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: rank <= 3 ? AuroraTheme.cyan.withOpacity(0.5) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _getRankColor(rank),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              entry.playerName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
          Text(
            entry.bestScore.toStringAsFixed(0),
            style: const TextStyle(
              color: AuroraTheme.cyan,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTab() {
    final tournament = _currentTournament!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoSection('Tournament Format', [
            'Single elimination bracket',
            '${tournament.maxPlayers} player maximum',
            'Best score from registration period seeds bracket',
            'Winners advance to next round',
          ]),
          const SizedBox(height: 16),
          _buildInfoSection('How to Compete', [
            'Register for the tournament',
            'Play Stage ${tournament.stage} to set your best score',
            'Top ${tournament.maxPlayers} players enter the bracket',
            'Bracket matches determined by seeding',
            'Highest score in each match advances',
          ]),
          const SizedBox(height: 16),
          _buildInfoSection('Prizes', [
            '🥇 Champion - Special trophy badge',
            '🥈 Runner-up - Silver badge',
            '🥉 Top 4 - Bronze badge',
            'All participants earn tournament XP',
          ]),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AuroraTheme.cyan,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'Orbitron',
          ),
        ),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: Colors.white70)),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Future<void> _loadRoundMatches() async {
    if (_currentTournament == null) return;

    final matches = await TournamentService.getRoundMatches(
      _currentTournament!.id,
      _selectedRound,
    );

    setState(() {
      _currentRoundMatches = matches;
    });
  }

  void _playTournamentMission() {
    if (_currentTournament == null) return;

    final mission = getMissionForStage(_currentTournament!.stage);
    Navigator.push(
      context,
      FadeRoute(page: GameScreen(mission: mission)),
    );
  }

  String _getRoundName(int round) {
    final maxPlayers = _currentTournament!.maxPlayers;
    if (round == _currentTournament!.roundCount) return 'Finals';
    if (round == _currentTournament!.roundCount - 1) return 'Semifinals';
    if (round == _currentTournament!.roundCount - 2) return 'Quarterfinals';
    return 'Round $round';
  }

  Color _getStatusColor(TournamentStatus status) {
    switch (status) {
      case TournamentStatus.registration:
        return Colors.blue;
      case TournamentStatus.inProgress:
        return Colors.orange;
      case TournamentStatus.completed:
        return Colors.green;
      case TournamentStatus.cancelled:
        return Colors.red;
    }
  }

  String _getStatusText(TournamentStatus status) {
    switch (status) {
      case TournamentStatus.registration:
        return 'OPEN';
      case TournamentStatus.inProgress:
        return 'LIVE';
      case TournamentStatus.completed:
        return 'ENDED';
      case TournamentStatus.cancelled:
        return 'CANCELLED';
    }
  }

  Color _getRankColor(int rank) {
    if (rank == 1) return const Color(0xFFFFD700); // Gold
    if (rank == 2) return const Color(0xFFC0C0C0); // Silver
    if (rank == 3) return const Color(0xFFCD7F32); // Bronze
    return Colors.white24;
  }
}
