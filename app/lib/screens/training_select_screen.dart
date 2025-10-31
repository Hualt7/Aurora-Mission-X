import 'package:flutter/material.dart';
import '../widgets/aurora_title.dart';
import '../widgets/aurora_button.dart';
import '../ui/spacing.dart';
import '../data/missions.dart';
import '../models/mission_config.dart';
import '../utils/nav.dart';
import 'stage_brief_screen.dart';

class TrainingSelectScreen extends StatelessWidget {
  const TrainingSelectScreen({super.key});

  String _getDifficultyDots(int difficulty) {
    // difficulty: 1,2,3 -> "●○○", "●●○", "●●●"
    return '●' * difficulty + '○' * (3 - difficulty);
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
              Gap.xs,
              const Text(
                'Complete each stage to unlock AI Challenge Mode',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 12,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
                textAlign: TextAlign.center,
              ),
              Gap.lg,

              // ========== LIST OF MISSIONS ==========
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: missions.length,
                  separatorBuilder: (_, __) => Gap.md,
                  itemBuilder: (context, index) {
                    final MissionConfig missionConfig = missions[index];

                    return _MissionCard(
                      mission: missionConfig,
                      difficultyDots: _getDifficultyDots(
                        _difficultyForStage(missionConfig),
                      ),
                      onStart: () {
                        // go to stage brief, passing this mission
                        AuroraNav.pushSlideUp(
                          context: context,
                          page: StageBriefScreen(mission: missionConfig),
                        );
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
                    // Temporary AI Challenge (BETA) button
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
      ),
    );
  }

  /// simple mapping for UI dots:
  /// stage 1-2 => easy (1 dot)
  /// stage 3-4 => medium (2 dots)
  /// stage 5-7 => hard (3 dots)
  int _difficultyForStage(MissionConfig m) {
    if (m.stage <= 2) return 1;
    if (m.stage <= 4) return 2;
    return 3;
  }
}

// ========================= CARD WIDGET =========================

class _MissionCard extends StatefulWidget {
  final MissionConfig mission;
  final String difficultyDots;
  final VoidCallback onStart;

  const _MissionCard({
    required this.mission,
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

  @override
  Widget build(BuildContext context) {
    final mission = widget.mission;

    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, _) {
        final glowOpacity = _isPressed ? _glowAnimation.value : 0.3;

        return GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          child: Container(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x1100E0FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF00E0FF).withOpacity(0.5),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00E0FF).withOpacity(glowOpacity),
                  blurRadius: _isPressed ? 16 : 8,
                  spreadRadius: _isPressed ? 2 : 0,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // top row: "Stage X" + Title + dots
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // left block: Stage + Title (wrapped so no overflow)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                          Text(
                            'Stage ${mission.stage} — ${mission.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 18,
                              color: Color(0xFF00E0FF),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // right block: difficulty dots
                    Text(
                      widget.difficultyDots,
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 14,
                        color: Color(0xFF00E0FF),
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),

                Gap.sm,

                // mission objective/description
                Text(
                  mission.objective,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 13,
                    color: Colors.white70,
                    letterSpacing: 0.5,
                  ),
                ),

                Gap.md,

                // START button aligned right
                Align(
                  alignment: Alignment.centerRight,
                  child: AuroraButton(
                    label: 'START',
                    onTap: widget.onStart,
                    style: AuroraButtonStyle.outline,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  ),
                ),
              ],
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
