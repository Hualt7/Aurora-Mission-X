import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../models/mission_config.dart';
import '../utils/nav.dart';
import 'game_screen.dart';
import '../widgets/aurora_button.dart';
import '../widgets/starfield_background.dart';
import '../ui/spacing.dart';
import '../game/lander_game.dart';

class StageBriefScreen extends StatefulWidget {
  final MissionConfig mission;

  const StageBriefScreen({super.key, required this.mission});

  @override
  State<StageBriefScreen> createState() => _StageBriefScreenState();
}

class _StageBriefScreenState extends State<StageBriefScreen> {
  bool _aiGhostEnabled = false;

  List<String> _getTrainingTips() {
    // Generate tips based on mission characteristics
    final tips = <String>[];

    if (widget.mission.windX > 0) {
      tips.add(
        'Wind will push you sideways. Use rotation + thrust to correct.',
      );
      tips.add('Anticipate drift early and compensate with controlled burns.');
    } else if (widget.mission.startingFuel < 50) {
      tips.add('Fuel is limited. Use short, controlled bursts.');
      tips.add('Plan your descent path carefully before starting.');
    } else if (widget.mission.nightMode) {
      tips.add('Visibility is low. Trust your HUD: ALT and VSPD.');
      tips.add('Landing pad will glow - use it as your guide.');
    } else {
      tips.add('Use main thruster 🔥 to slow down before touchdown.');
      tips.add('Keep vertical speed under 140 m/s when landing.');
      if (widget.mission.stage >= 3) {
        tips.add('Aim for the glowing cyan landing pad for full score.');
      }
    }

    return tips;
  }

  @override
  Widget build(BuildContext context) {
    final tips = _getTrainingTips();

    return Scaffold(
      body: Stack(
        children: [
          // Animated starfield background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 100,
              twinkle: true,
            ),
          ),
          
          // Main content
          SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isShort = constraints.maxHeight < 700;
              return Column(
                children: [
                  // Header with back button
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

                  // Title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              Color(0xFF00E0FF),
                              Color(0xFF00B8CC),
                              Color(0xFF00E0FF),
                            ],
                          ).createShader(bounds),
                          child: Text(
                            'Stage ${widget.mission.stage}: ${widget.mission.title}',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: isShort ? 20.0 : 24.0,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Gap.md,
                        Text(
                          widget.mission.objective,
                          style: const TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 14,
                            color: Colors.white70,
                            letterSpacing: 0.8,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  Gap.lg,

                  // Training Tips panel
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0x1100E0FF),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF00E0FF).withOpacity(0.5),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Training Tips',
                                  style: TextStyle(
                                    fontFamily: 'Orbitron',
                                    fontSize: 16,
                                    color: Color(0xFF00E0FF),
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1,
                                  ),
                                ),
                                Gap.sm,
                                ...tips.map(
                                  (tip) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8, left: 8),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          '• ',
                                          style: TextStyle(
                                            fontFamily: 'Orbitron',
                                            fontSize: 14,
                                            color: Color(0xFF00E0FF),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            tip,
                                            style: const TextStyle(
                                              fontFamily: 'Orbitron',
                                              fontSize: 13,
                                              color: Colors.white70,
                                              letterSpacing: 0.5,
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

                          Gap.md,

                          // AI Ghost Race Toggle
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0x1100E0FF),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF00E0FF).withOpacity(0.5),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'AI Ghost Race',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 16,
                                          color: Color(0xFF00E0FF),
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Race against AURORA AI',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 12,
                                          color: Colors.white.withOpacity(0.6),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: _aiGhostEnabled,
                                  onChanged: (value) {
                                    setState(() {
                                      _aiGhostEnabled = value;
                                    });
                                  },
                                  activeColor: const Color(0xFF00E0FF),
                                  activeTrackColor: const Color(0xFF00E0FF).withOpacity(0.3),
                                  inactiveThumbColor: Colors.grey,
                                  inactiveTrackColor: Colors.grey.withOpacity(0.3),
                                ),
                              ],
                            ),
                          ),

                          Gap.md,

                          // Watch Demo button
                          SizedBox(
                            width: double.infinity,
                            child: AuroraButton(
                              label: 'WATCH DEMO (8s)',
                              onTap: () => _showDemoModal(context, widget.mission.stage),
                              style: AuroraButtonStyle.outline,
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // START STAGE button
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, isShort ? 12.0 : 16.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: AuroraButton(
                        label: _aiGhostEnabled ? 'START RACE' : 'YOUR TURN — START STAGE',
                        onTap: () async {
                          // Wait for game to complete and check if we should refresh
                          final shouldRefresh = await AuroraNav.pushSlideUp(
                            context: context,
                            page: GameScreen(
                              mission: widget.mission,
                              aiChallengeMode: _aiGhostEnabled,
                            ),
                          );
                          
                          // If game was completed, pop back to training select with refresh signal
                          if (shouldRefresh == true && context.mounted) {
                            Navigator.pop(context, true);
                          }
                        },
                        style: AuroraButtonStyle.filled,
                        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        ],
      ),
    );
  }

  void _showDemoModal(BuildContext context, int stageId) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black87,
      builder: (modalContext) {
        // Create game instance
        final demoGame = LanderGame(
          mission: widget.mission,
        );
        
        // Start demo after game loads
        Future.delayed(const Duration(milliseconds: 500), () {
          if (demoGame.isLoaded) {
            demoGame.startDemo(stageId);
          }
        });
        
        // Full screen game view
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              // Game fills entire screen
              GameWidget(
                loadingBuilder: (_) => const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00E0FF)),
                ),
                game: demoGame,
              ),
              // Close button at top-right
              Positioned(
                top: 40,
                right: 16,
                child: GestureDetector(
                  onTap: () => Navigator.of(modalContext).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF00E0FF).withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Color(0xFF00E0FF),
                      size: 24,
                    ),
                  ),
                ),
              ),
              // Demo label directly under HUD
              Positioned(
                left: 16,
                top: 120, // Right below HUD area (HUD is at top ~16-100px)
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF00E0FF).withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: const Text(
                    'DEMO REPLAY',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      color: Color(0xFF00E0FF),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
            ],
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
