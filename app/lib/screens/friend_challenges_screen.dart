import 'package:flutter/material.dart';
import '../models/friend_challenge.dart';
import '../services/challenge_service.dart';
import '../services/firestore_service.dart';
import '../theme/aurora_theme.dart';
import '../widgets/aurora_button.dart';
import '../data/missions.dart';
import 'game_screen.dart';
import '../routes/fade_route.dart';

class FriendChallengesScreen extends StatefulWidget {
  const FriendChallengesScreen({super.key});

  @override
  State<FriendChallengesScreen> createState() => _FriendChallengesScreenState();
}

class _FriendChallengesScreenState extends State<FriendChallengesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<FriendChallenge> _receivedChallenges = [];
  List<FriendChallenge> _sentChallenges = [];
  List<FriendChallenge> _completedChallenges = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadChallenges();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadChallenges() async {
    setState(() => _loading = true);

    final userId = await FirestoreService.getCurrentUserId();
    if (userId == null) {
      setState(() => _loading = false);
      return;
    }

    final received = await ChallengeService.getReceivedChallenges(userId);
    final sent = await ChallengeService.getSentChallenges(userId);
    final completed = await ChallengeService.getCompletedChallenges(userId);

    setState(() {
      _receivedChallenges = received;
      _sentChallenges = sent;
      _completedChallenges = completed;
      _loading = false;
    });
  }

  Future<void> _acceptChallenge(FriendChallenge challenge) async {
    final success = await ChallengeService.acceptChallenge(challenge.id);
    if (success) {
      _showMessage('Challenge accepted!');
      _playChallenge(challenge);
    } else {
      _showMessage('Failed to accept challenge');
    }
  }

  Future<void> _declineChallenge(FriendChallenge challenge) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Decline Challenge'),
        content: const Text('Are you sure you want to decline this challenge?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Decline', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ChallengeService.declineChallenge(challenge.id);
      if (success) {
        _showMessage('Challenge declined');
        _loadChallenges();
      }
    }
  }

  void _playChallenge(FriendChallenge challenge) {
    final mission = getMissionForStage(challenge.stage);
    Navigator.push(
      context,
      FadeRoute(page: GameScreen(mission: mission)),
    );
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
                      'FRIEND CHALLENGES',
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

              // Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: AuroraTheme.cyan,
                labelColor: AuroraTheme.cyan,
                unselectedLabelColor: Colors.white60,
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('RECEIVED'),
                        if (_receivedChallenges.where((c) => c.isPending).isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                            child: Center(
                              child: Text(
                                '${_receivedChallenges.where((c) => c.isPending).length}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Tab(text: 'SENT'),
                  const Tab(text: 'HISTORY'),
                ],
              ),

              // Content
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(color: AuroraTheme.cyan),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildReceivedTab(),
                          _buildSentTab(),
                          _buildHistoryTab(),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceivedTab() {
    if (_receivedChallenges.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox,
              size: 64,
              color: Colors.white38,
            ),
            const SizedBox(height: 16),
            const Text(
              'No challenges received',
              style: TextStyle(color: Colors.white60, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadChallenges,
      color: AuroraTheme.cyan,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _receivedChallenges.length,
        itemBuilder: (context, index) {
          return _buildReceivedChallengeCard(_receivedChallenges[index]);
        },
      ),
    );
  }

  Widget _buildSentTab() {
    if (_sentChallenges.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.send,
              size: 64,
              color: Colors.white38,
            ),
            const SizedBox(height: 16),
            const Text(
              'No challenges sent',
              style: TextStyle(color: Colors.white60, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Challenge your friends from the\nleaderboard or after completing a mission',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _sentChallenges.length,
      itemBuilder: (context, index) {
        return _buildSentChallengeCard(_sentChallenges[index]);
      },
    );
  }

  Widget _buildHistoryTab() {
    if (_completedChallenges.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.white38,
            ),
            const SizedBox(height: 16),
            const Text(
              'No completed challenges',
              style: TextStyle(color: Colors.white60, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _completedChallenges.length,
      itemBuilder: (context, index) {
        return _buildCompletedChallengeCard(_completedChallenges[index]);
      },
    );
  }

  Widget _buildReceivedChallengeCard(FriendChallenge challenge) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: challenge.isPending
              ? Colors.orangeAccent.withOpacity(0.5)
              : AuroraTheme.cyan.withOpacity(0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AuroraTheme.cyan.withOpacity(0.2),
                  child: Text(
                    challenge.challengerName[0].toUpperCase(),
                    style: const TextStyle(
                      color: AuroraTheme.cyan,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        challenge.challengerName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'challenged you',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (challenge.isPending)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orangeAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'NEW',
                      style: TextStyle(
                        color: Colors.orangeAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    challenge.message,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildInfoChip(Icons.flag, 'Stage ${challenge.stage}'),
                      if (challenge.targetScore != null)
                        _buildInfoChip(
                          Icons.stars,
                          'Beat ${challenge.targetScore!.toInt()}',
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (challenge.isPending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AuroraButton(
                      label: 'DECLINE',
                      onTap: () => _declineChallenge(challenge),
                      style: AuroraButtonStyle.outline,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: AuroraButton(
                      label: 'ACCEPT & PLAY',
                      onTap: () => _acceptChallenge(challenge),
                      style: AuroraButtonStyle.filled,
                    ),
                  ),
                ],
              ),
            ] else if (challenge.isAccepted) ...[
              const SizedBox(height: 12),
              AuroraButton(
                label: 'CONTINUE',
                onTap: () => _playChallenge(challenge),
                style: AuroraButtonStyle.filled,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSentChallengeCard(FriendChallenge challenge) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AuroraTheme.cyan.withOpacity(0.2),
                  child: Text(
                    challenge.challengedName[0].toUpperCase(),
                    style: const TextStyle(
                      color: AuroraTheme.cyan,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        challenge.challengedName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _getStatusText(challenge.status),
                        style: TextStyle(
                          color: _getStatusColor(challenge.status),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(challenge.status),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _buildInfoChip(Icons.flag, 'Stage ${challenge.stage}'),
                if (challenge.targetScore != null)
                  _buildInfoChip(
                    Icons.stars,
                    'Your Score: ${challenge.targetScore!.toInt()}',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedChallengeCard(FriendChallenge challenge) {
    final won = challenge.didChallengedWin();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: won
              ? Colors.greenAccent.withOpacity(0.5)
              : Colors.redAccent.withOpacity(0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${challenge.challengerName} vs ${challenge.challengedName}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(
                  won ? Icons.check_circle : Icons.cancel,
                  color: won ? Colors.greenAccent : Colors.redAccent,
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Target Score',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    Text(
                      challenge.targetScore?.toStringAsFixed(0) ?? 'N/A',
                      style: const TextStyle(
                        color: AuroraTheme.cyan,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Final Score',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    Text(
                      challenge.challengedScore?.toStringAsFixed(0) ?? 'N/A',
                      style: TextStyle(
                        color: won ? Colors.greenAccent : Colors.redAccent,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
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

  Widget _buildStatusBadge(ChallengeStatus status) {
    Color color;
    String text;

    switch (status) {
      case ChallengeStatus.pending:
        color = Colors.orange;
        text = 'PENDING';
        break;
      case ChallengeStatus.accepted:
        color = Colors.blue;
        text = 'ACCEPTED';
        break;
      case ChallengeStatus.completed:
        color = Colors.green;
        text = 'COMPLETED';
        break;
      case ChallengeStatus.declined:
        color = Colors.red;
        text = 'DECLINED';
        break;
      case ChallengeStatus.expired:
        color = Colors.grey;
        text = 'EXPIRED';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _getStatusText(ChallengeStatus status) {
    switch (status) {
      case ChallengeStatus.pending:
        return 'Waiting for response';
      case ChallengeStatus.accepted:
        return 'Challenge accepted';
      case ChallengeStatus.completed:
        return 'Challenge completed';
      case ChallengeStatus.declined:
        return 'Challenge declined';
      case ChallengeStatus.expired:
        return 'Challenge expired';
    }
  }

  Color _getStatusColor(ChallengeStatus status) {
    switch (status) {
      case ChallengeStatus.pending:
        return Colors.orange;
      case ChallengeStatus.accepted:
        return Colors.blue;
      case ChallengeStatus.completed:
        return Colors.greenAccent;
      case ChallengeStatus.declined:
        return Colors.redAccent;
      case ChallengeStatus.expired:
        return Colors.grey;
    }
  }
}
