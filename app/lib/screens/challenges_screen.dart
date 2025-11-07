import 'package:flutter/material.dart';
import '../models/daily_challenge.dart';
import '../services/challenge_manager.dart';
import '../widgets/starfield_background.dart';
import '../theme/aurora_theme.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  Challenge? _dailyChallenge;
  Challenge? _weeklyChallenge;
  ChallengeProgress? _dailyProgress;
  ChallengeProgress? _weeklyProgress;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChallenges();
  }

  Future<void> _loadChallenges() async {
    await ChallengeManager.load();
    setState(() {
      _dailyChallenge = ChallengeManager.getDailyChallenge();
      _weeklyChallenge = ChallengeManager.getWeeklyChallenge();

      if (_dailyChallenge != null) {
        _dailyProgress = ChallengeManager.getProgress(_dailyChallenge!.id);
      }
      if (_weeklyChallenge != null) {
        _weeklyProgress = ChallengeManager.getProgress(_weeklyChallenge!.id);
      }

      _isLoading = false;
    });
  }

  Future<void> _claimReward(Challenge challenge) async {
    try {
      final points = await ChallengeManager.claimReward(challenge.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '🎉 Claimed $points bonus points!',
              style: const TextStyle(fontFamily: 'Orbitron'),
            ),
            backgroundColor: challenge.color,
            duration: const Duration(seconds: 2),
          ),
        );

        // Reload to update UI
        _loadChallenges();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString()}',
              style: const TextStyle(fontFamily: 'Orbitron'),
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 200,
              twinkle: true,
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: AuroraTheme.cyan),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'CHALLENGES',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          color: AuroraTheme.cyan,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),

                // Description
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Complete daily and weekly challenges for bonus rewards!',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                // Challenge list
                if (_isLoading)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AuroraTheme.cyan,
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (_dailyChallenge != null && _dailyProgress != null)
                          _buildChallengeCard(
                            _dailyChallenge!,
                            _dailyProgress!,
                          ),
                        if (_dailyChallenge != null && _dailyProgress != null)
                          const SizedBox(height: 16),
                        if (_weeklyChallenge != null && _weeklyProgress != null)
                          _buildChallengeCard(
                            _weeklyChallenge!,
                            _weeklyProgress!,
                          ),
                        if (_dailyChallenge == null && _weeklyChallenge == null)
                          _buildEmptyState(),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.all(32),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1A).withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.calendar_today,
            color: Colors.white30,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'No active challenges',
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: Colors.white.withOpacity(0.5),
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back soon for new challenges!',
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeCard(Challenge challenge, ChallengeProgress progress) {
    final progressPercent = progress.progressPercentage(challenge.targetCount);
    final isCompleted = progress.completed;
    final canClaim = isCompleted && !progress.rewardClaimed;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1A).withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: challenge.color.withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: challenge.color.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: challenge.color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  challenge.icon,
                  color: challenge.color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),

              // Title and type
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: challenge.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        challenge.type == ChallengeType.daily ? 'DAILY' : 'WEEKLY',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          color: challenge.color,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      challenge.description,
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Progress section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress: ${progress.currentCount} / ${challenge.targetCount}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
              Text(
                challenge.timeRemainingString,
                style: TextStyle(
                  color: challenge.color,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressPercent,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(challenge.color),
            ),
          ),

          const SizedBox(height: 16),

          // Reward section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.stars,
                    color: const Color(0xFFFFD700),
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '+${challenge.rewardPoints} points',
                    style: const TextStyle(
                      fontFamily: 'Orbitron',
                      color: Color(0xFFFFD700),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              // Claim button
              if (canClaim)
                ElevatedButton(
                  onPressed: () => _claimReward(challenge),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: challenge.color,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'CLAIM',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                )
              else if (progress.rewardClaimed)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.green,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'CLAIMED',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          color: Colors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    'IN PROGRESS',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
