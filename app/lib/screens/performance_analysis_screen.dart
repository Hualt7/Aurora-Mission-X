import 'package:flutter/material.dart';
import '../services/adaptive_difficulty_service.dart';
import '../widgets/aurora_button.dart';
import '../widgets/aurora_card.dart';
import '../widgets/starfield_background.dart';
import '../ui/spacing.dart';

/// Performance Analysis Screen
/// Shows AI-driven performance insights and recommendations
class PerformanceAnalysisScreen extends StatefulWidget {
  const PerformanceAnalysisScreen({super.key});

  @override
  State<PerformanceAnalysisScreen> createState() =>
      _PerformanceAnalysisScreenState();
}

class _PerformanceAnalysisScreenState extends State<PerformanceAnalysisScreen> {
  final _adaptiveService = AdaptiveDifficultyService.instance;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _adaptiveService.load();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final profile = _adaptiveService.profile;
    final adjustments = _adaptiveService.adjustments;
    final recommendations = _adaptiveService.getRecommendations();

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

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuroraButton(
                        label: 'BACK',
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.pop(context),
                        filled: false,
                        variant: AuroraButtonVariant.primary,
                        size: AuroraButtonSize.small,
                      ),
                      Gap.md,
                      const Text(
                        '🤖 AI PERFORMANCE ANALYSIS',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00E0FF),
                          letterSpacing: 2,
                        ),
                      ),
                      Gap.xs,
                      const Text(
                        'AURORA AI adaptive difficulty engine',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 11,
                          color: Colors.white60,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Skill Level Card
                        AuroraCard(
                          child: Column(
                            children: [
                              const Text(
                                'SKILL LEVEL ASSESSMENT',
                                style: TextStyle(
                                  fontFamily: 'Orbitron',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00E0FF),
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Gap.md,
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 150,
                                    height: 150,
                                    child: CircularProgressIndicator(
                                      value: profile.estimatedSkillLevel,
                                      strokeWidth: 12,
                                      backgroundColor:
                                          Colors.white.withOpacity(0.1),
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                        _getSkillColor(
                                            profile.estimatedSkillLevel),
                                      ),
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        '${_adaptiveService.skillLevelPercentage}%',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                          color: _getSkillColor(
                                              profile.estimatedSkillLevel),
                                        ),
                                      ),
                                      Text(
                                        _getSkillLabel(
                                            profile.estimatedSkillLevel),
                                        style: const TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 12,
                                          color: Colors.white70,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        Gap.md,

                        // Performance Stats
                        AuroraCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'PERFORMANCE STATISTICS',
                                style: TextStyle(
                                  fontFamily: 'Orbitron',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00E0FF),
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Gap.sm,
                              _buildStatRow('Total Missions',
                                  profile.totalAttempts.toString()),
                              _buildStatRow('Successful Landings',
                                  profile.successfulLandings.toString()),
                              _buildStatRow('Crashes', profile.crashes.toString()),
                              _buildStatRow(
                                'Success Rate',
                                profile.totalAttempts > 0
                                    ? '${(profile.successfulLandings / profile.totalAttempts * 100).toStringAsFixed(1)}%'
                                    : 'N/A',
                              ),
                            ],
                          ),
                        ),

                        Gap.md,

                        // Current Difficulty
                        AuroraCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ADAPTIVE DIFFICULTY SETTINGS',
                                style: TextStyle(
                                  fontFamily: 'Orbitron',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00E0FF),
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Gap.sm,
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _getDifficultyColor(
                                          adjustments.difficultyLabel)
                                      .withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: _getDifficultyColor(
                                        adjustments.difficultyLabel),
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    adjustments.difficultyLabel,
                                    style: TextStyle(
                                      fontFamily: 'Orbitron',
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: _getDifficultyColor(
                                          adjustments.difficultyLabel),
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ),
                              ),
                              Gap.sm,
                              const Text(
                                'Active Adjustments:',
                                style: TextStyle(
                                  fontFamily: 'Orbitron',
                                  fontSize: 11,
                                  color: Colors.white60,
                                ),
                              ),
                              Gap.xs,
                              _buildAdjustmentRow('Gravity',
                                  adjustments.gravityMultiplier),
                              _buildAdjustmentRow('Fuel',
                                  adjustments.fuelMultiplier),
                              _buildAdjustmentRow('Wind',
                                  adjustments.windMultiplier),
                              _buildAdjustmentRow('Landing Pad Size',
                                  adjustments.targetSizeMultiplier),
                              _buildAdjustmentRow('System Failure Chance',
                                  adjustments.systemFailureChance),
                            ],
                          ),
                        ),

                        Gap.md,

                        // AI Recommendations
                        AuroraCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.psychology,
                                    color: Color(0xFF00E0FF),
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'AURORA AI RECOMMENDATIONS',
                                    style: TextStyle(
                                      fontFamily: 'Orbitron',
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF00E0FF),
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                              Gap.sm,
                              ...recommendations.map(
                                (rec) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '• ',
                                        style: TextStyle(
                                          color: Color(0xFF00FF88),
                                          fontSize: 14,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          rec,
                                          style: const TextStyle(
                                            fontFamily: 'Orbitron',
                                            fontSize: 12,
                                            color: Colors.white70,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Gap.lg,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustmentRow(String label, double multiplier) {
    final isIncrease = multiplier > 1.0;
    final isDecrease = multiplier < 1.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 11,
              color: Colors.white60,
            ),
          ),
          Row(
            children: [
              if (isIncrease)
                const Icon(Icons.arrow_upward, color: Colors.orange, size: 14),
              if (isDecrease)
                const Icon(Icons.arrow_downward, color: Colors.green, size: 14),
              const SizedBox(width: 4),
              Text(
                '${(multiplier * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isIncrease
                      ? Colors.orange
                      : (isDecrease ? Colors.green : Colors.white70),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getSkillColor(double skill) {
    if (skill < 0.3) return const Color(0xFF00FF88); // Green - Beginner
    if (skill < 0.5) return const Color(0xFF00E0FF); // Cyan - Intermediate
    if (skill < 0.75) return const Color(0xFFFFD700); // Gold - Advanced
    return const Color(0xFFFF00FF); // Magenta - Expert
  }

  String _getSkillLabel(double skill) {
    if (skill < 0.3) return 'BEGINNER';
    if (skill < 0.5) return 'INTERMEDIATE';
    if (skill < 0.75) return 'ADVANCED';
    return 'EXPERT';
  }

  Color _getDifficultyColor(String label) {
    switch (label) {
      case 'BEGINNER-FRIENDLY':
        return const Color(0xFF00FF88);
      case 'BALANCED':
        return const Color(0xFF00E0FF);
      case 'ADVANCED':
        return const Color(0xFFFFD700);
      case 'EXPERT':
        return const Color(0xFFFF00FF);
      default:
        return const Color(0xFF00E0FF);
    }
  }
}
