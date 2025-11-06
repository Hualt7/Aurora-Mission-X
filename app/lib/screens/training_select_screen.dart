import 'package:flutter/material.dart';
import '../widgets/aurora_title.dart';
import '../widgets/aurora_button.dart';
import '../widgets/starfield_background.dart';
import '../ui/spacing.dart';
import '../data/missions.dart';
import '../models/mission_config.dart';
import '../models/medal.dart';
import '../models/mission_stats.dart';
import '../services/progression_store.dart';
import '../utils/nav.dart';
import 'stage_brief_screen.dart';
import 'leaderboard_screen.dart';

class TrainingSelectScreen extends StatefulWidget {
  const TrainingSelectScreen({super.key});

  @override
  State<TrainingSelectScreen> createState() => _TrainingSelectScreenState();
}

class _TrainingSelectScreenState extends State<TrainingSelectScreen> with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App came back to foreground, refresh
      setState(() {});
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rebuild when dependencies change
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  String _getDifficultyDots(int difficulty) {
    // difficulty: 1,2,3 -> "●○○", "●●○", "●●●"
    return '●' * difficulty + '○' * (3 - difficulty);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated starfield background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 150,
              twinkle: true,
            ),
          ),
          
          // Nebula overlay for depth
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.5, -0.5),
                  radius: 1.5,
                  colors: [
                    Color(0x22663399), // Purple nebula
                    Color(0x11001133),
                    Color(0x00000000),
                  ],
                ),
              ),
            ),
          ),
          
          // Main content
          SafeArea(
          child: Column(
            children: [
              // ========== HEADER ROW WITH BACK ==========
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => AuroraNav.pop(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x660A0F1A),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back,
                              color: Color(0xFF00E0FF),
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'BACK',
                              style: TextStyle(
                                color: Color(0xFF00E0FF),
                                fontFamily: 'Orbitron',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ========== TITLE / SUBTITLE ==========
              const AuroraTitle(text: 'Training Program', fontSize: 28),
              Gap.lg,

              // ========== LIST OF MISSIONS ==========
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: missions.length,
                  separatorBuilder: (_, __) => Gap.md,
                  itemBuilder: (context, index) {
                    final MissionConfig missionConfig = missions[index];
                    final isUnlocked = ProgressionStore.isStageUnlocked(missionConfig.stage);
                    final stats = ProgressionStore.getMissionStats(missionConfig.stage);

                    return _MissionCard(
                      mission: missionConfig,
                      isUnlocked: isUnlocked,
                      stats: stats,
                      difficultyDots: _getDifficultyDots(
                        _difficultyForStage(missionConfig),
                      ),
                      onStart: () async {
                        if (!isUnlocked) {
                          // Show locked message
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: const Color(0xFF1A1F2E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: const Color(0xFF00E0FF).withOpacity(0.5),
                                  width: 1,
                                ),
                              ),
                              title: const Text(
                                'STAGE LOCKED',
                                style: TextStyle(
                                  fontFamily: 'Orbitron',
                                  color: Color(0xFF00E0FF),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                              ),
                              content: Text(
                                'Complete Stage ${missionConfig.stage - 1} with at least a Bronze medal to unlock this stage.',
                                style: const TextStyle(
                                  fontFamily: 'Orbitron',
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text(
                                    'OK',
                                    style: TextStyle(
                                      fontFamily: 'Orbitron',
                                      color: Color(0xFF00E0FF),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                          return;
                        }
                        
                        // go to stage brief, passing this mission
                        final shouldRefresh = await AuroraNav.pushSlideUp(
                          context: context,
                          page: StageBriefScreen(mission: missionConfig),
                        );
                        
                        // If mission was completed, refresh to show new medals/unlocks
                        if (shouldRefresh == true && context.mounted) {
                          setState(() {});
                        }
                      },
                    );
                  },
                ),
              ),

              // ========== FOOTER ==========
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  children: [
                    // DEBUG: Unlock All Stages Button (TODO: Remove before production)
                    GestureDetector(
                      onTap: () async {
                        // Unlock all 14 stages for testing (Stage 3 removed)
                        await ProgressionStore.setHighestUnlockedStage(14);
                        if (context.mounted) {
                          setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                '🔓 All stages unlocked for testing!',
                                style: TextStyle(
                                  fontFamily: 'Orbitron',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: const Color(0xFF00FF88),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFF6B00).withOpacity(0.5),
                            width: 2,
                          ),
                          color: const Color(0x11FF6B00),
                        ),
                        child: const Text(
                          '🔓 UNLOCK ALL STAGES (DEBUG)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFF6B00),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    Gap.md,
                    // Leaderboard button
                    GestureDetector(
                      onTap: () {
                        AuroraNav.pushSlideUp(
                          context: context,
                          page: const LeaderboardScreen(),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.5),
                            width: 2,
                          ),
                          color: const Color(0x1100E0FF),
                        ),
                        child: const Text(
                          '🏆 VIEW LEADERBOARD',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF00E0FF),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    Gap.md,
                    // AI Challenge (BETA) button
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/ai-battle');
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00E0FF), Color(0xFF00B8CC)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.6),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Text(
                          'AI CHALLENGE (BETA)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                    ),
                    Gap.md,
                    Text(
                      'Created by Team AURORA UAE (Husain & Hoor)',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.4),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Gap.xs,
                    Text(
                      'Powered by Flutter + Flame',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.4),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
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

  /// simple mapping for UI dots:
  /// stage 1-2 => easy (1 dot) - Basic Descent, Rotation Control
  /// stage 3-4 => medium (2 dots) - Low Fuel Survival, Hazard Dodge
  /// stage 5-7 => hard (3 dots) - Wind Drift, Night Landing, Horizontal Transit
  /// stage 8+ => hard (3 dots) - Advanced stages with unlimited fuel
  int _difficultyForStage(MissionConfig m) {
    if (m.stage <= 2) return 1;
    if (m.stage <= 4) return 2;
    return 3;
  }
}

// ========================= CARD WIDGET =========================

class _MissionCard extends StatefulWidget {
  final MissionConfig mission;
  final bool isUnlocked;
  final MissionStats stats;
  final String difficultyDots;
  final VoidCallback onStart;

  const _MissionCard({
    required this.mission,
    required this.isUnlocked,
    required this.stats,
    required this.difficultyDots,
    required this.onStart,
  });

  @override
  State<_MissionCard> createState() => _MissionCardState();
}

class _MissionCardState extends State<_MissionCard>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Color _getMedalColor(Medal medal) {
    switch (medal) {
      case Medal.platinum:
        return const Color(0xFFE5E4E2);
      case Medal.gold:
        return const Color(0xFFFFD700);
      case Medal.silver:
        return const Color(0xFFC0C0C0);
      case Medal.bronze:
        return const Color(0xFFCD7F32);
      case Medal.none:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mission = widget.mission;
    final isUnlocked = widget.isUnlocked;
    final stats = widget.stats;

    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, _) {
        final glowOpacity = _isPressed ? _glowAnimation.value : 0.3;

        return GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          child: Opacity(
            opacity: isUnlocked ? 1.0 : 0.6,
            child: Container(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isUnlocked 
                    ? const Color(0x1100E0FF) 
                    : const Color(0x11666666),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isUnlocked
                      ? const Color(0xFF00E0FF).withOpacity(0.5)
                      : Colors.grey.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: isUnlocked
                    ? [
                        BoxShadow(
                          color: const Color(0xFF00E0FF).withOpacity(glowOpacity),
                          blurRadius: _isPressed ? 16 : 8,
                          spreadRadius: _isPressed ? 2 : 0,
                        ),
                      ]
                    : [],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                // top row: "Stage X" + Title + medal/lock
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // left block: Stage + Title (wrapped so no overflow)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Stage',
                                style: TextStyle(
                                  fontFamily: 'Orbitron',
                                  fontSize: 12,
                                  color: Colors.white60,
                                  letterSpacing: 1,
                                ),
                              ),
                              if (!isUnlocked) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.lock,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                              ],
                            ],
                          ),
                          Text(
                            'Stage ${mission.stage} — ${mission.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 18,
                              color: isUnlocked ? const Color(0xFF00E0FF) : Colors.grey,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // right block: medal or difficulty dots
                    if (isUnlocked && stats.bestMedal != Medal.none) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            stats.bestMedal.emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                          Text(
                            'Attempts: ${stats.attempts}',
                            style: const TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 10,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      Text(
                        widget.difficultyDots,
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 14,
                          color: isUnlocked ? const Color(0xFF00E0FF) : Colors.grey,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ],
                ),

                Gap.sm,

                // mission objective/description
                Text(
                  mission.objective,
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 13,
                    color: isUnlocked ? Colors.white70 : Colors.grey,
                    letterSpacing: 0.5,
                  ),
                ),

                Gap.md,

                // START button aligned right
                Align(
                  alignment: Alignment.centerRight,
                  child: AuroraButton(
                    label: isUnlocked ? 'START' : 'LOCKED',
                    onTap: widget.onStart,
                    style: isUnlocked ? AuroraButtonStyle.outline : AuroraButtonStyle.disabled,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  ),
                ),
              ],
            ),
            ),
          ),
        );
      },
    );
  }
}

// QA Checklist
// - No text overflows at 320dp width
// - Buttons ≥ 56dp high
// - All scrollables auto-scroll when dynamic content grows (MissionBrief)
// - Overlay on GameScreen never sits behind stats or HUD
// - Back buttons always visible and consistent style
// - Portrait only verified
