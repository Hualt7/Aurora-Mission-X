import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flame/game.dart';
import '../game/lander_game.dart';
import '../models/mission_config.dart';
import '../models/medal.dart';
import '../models/practice_config.dart';
import '../widgets/starfield_background.dart';
import '../widgets/planetary_background.dart';
import '../widgets/aurora_button.dart';
import '../ui/spacing.dart';
import 'replay_viewer_screen.dart';
import 'stats_dashboard_screen.dart';

class GameScreen extends StatefulWidget {
  final MissionConfig mission;
  final bool aiChallengeMode;
  final PracticeConfig? practiceConfig; // NEW: Practice mode configuration

  const GameScreen({
    super.key,
    required this.mission,
    this.aiChallengeMode = false,
    this.practiceConfig,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final LanderGame game;
  Timer? _uiTimer;
  bool _showLoading = true;

  @override
  void initState() {
    super.initState();
    game = LanderGame(
      mission: widget.mission,
      aiChallengeMode: widget.aiChallengeMode,
      practiceConfig: widget.practiceConfig, // NEW: Pass practice config
      onMissionEnd: () {
        // Player landed/crashed. Mission is finished.
        setState(() {
          // Trigger rebuild so RETRY MISSION button appears.
        });
      },
      onMissionReset: () {
        // Player pressed retry and we reset the mission.
        setState(() {
          // Trigger rebuild so RETRY button hides.
        });
      },
    );

    // Guarantee a clean slate every time you open the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      game.resetControls();
    });

    _uiTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() {
        // Periodic rebuild to reflect live coaching and HUD changes.
      });
    });

    // Short delay to let assets load (reduced from 1200ms to avoid lander falling)
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _showLoading = false);
    });
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    super.dispose();
  }

  void _handleRetry() {
    game.resetMission();
    setState(() {
      // Trigger rebuild so overlay disappears when missionFinished becomes false
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Layer 1: Deep space starfield
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 200,
              twinkle: true,
            ),
          ),
          
          // Layer 2: Subtle nebula (different position for variety)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.3, 0.4),
                  radius: 1.2,
                  colors: [
                    const Color(0x15663399).withOpacity(0.08), // Very subtle purple
                    const Color(0x0A001133).withOpacity(0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Layer 2.5: Planetary background for stages 7-14
          Positioned.fill(
            child: PlanetaryBackground(stageId: widget.mission.stage),
          ),

          // Layer 2.6: Planetary horizon
          PlanetaryHorizon(stageId: widget.mission.stage),

          // Layer 3: Game content
          SafeArea(
            child: Stack(
              children: [
                // GAME ITSELF in the center
                Center(child: GameWidget(game: game)),

              // RACE UI OVERLAY (top-right) - Only in AI challenge mode
              if (widget.aiChallengeMode && !game.missionFinished)
                Positioned(
                  top: 16,
                  right: 16,
                  left: 200, // Leave space for HUD on the left
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC0A0F1A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF00E0FF),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E0FF).withOpacity(0.4),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Player status
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'YOU',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 10,
                                color: Colors.white60,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: game.playerFinished
                                    ? (game.playerLandedSafe ? Colors.green : Colors.red)
                                    : Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: game.playerFinished
                                        ? (game.playerLandedSafe ? Colors.green : Colors.red)
                                        : Colors.white,
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        // VS label
                        const Text(
                          'VS',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 14,
                            color: Color(0xFF00E0FF),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(width: 20),
                        // AI status
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'AI',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 10,
                                color: Colors.white60,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: game.aiFinished
                                    ? (game.aiLandedSafe ? Colors.green : Colors.red)
                                    : const Color(0xFF00E0FF),
                                boxShadow: [
                                  BoxShadow(
                                    color: game.aiFinished
                                        ? (game.aiLandedSafe ? Colors.green : Colors.red)
                                        : const Color(0xFF00E0FF),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              // AURORA coach overlay (top-right), above game but below controls/HUD
              if (game.coachMessage.isNotEmpty && !game.missionFinished && !widget.aiChallengeMode)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 220),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC0A0F1A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF00E0FF),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E0FF).withOpacity(0.4),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Text(
                      game.coachMessage,
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 11,
                        color: Color(0xFF00E0FF),
                        height: 1.3,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

              // LEFT control (rotate CCW)
              Positioned(
                left: 0,
                bottom: 0,
                width: screenWidth / 3,
                height: 120,
                child: IgnorePointer(
                  ignoring: game.missionFinished,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => game.leftPressed = true,
                    onPointerUp: (_) => game.leftPressed = false,
                    onPointerCancel: (_) => game.leftPressed = false,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0x2200FF00),
                        border: Border.all(
                          color: Colors.greenAccent.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '⟲',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // THRUST control
              Positioned(
                left: screenWidth / 3,
                bottom: 0,
                width: screenWidth / 3,
                height: 120,
                child: IgnorePointer(
                  ignoring: game.missionFinished,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => game.thrustPressed = true,
                    onPointerUp: (_) => game.thrustPressed = false,
                    onPointerCancel: (_) => game.thrustPressed = false,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0x22FF0000),
                        border: Border.all(
                          color: Colors.redAccent.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '🔥',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // RIGHT control (rotate CW)
              Positioned(
                left: screenWidth * 2 / 3,
                bottom: 0,
                width: screenWidth / 3,
                height: 120,
                child: IgnorePointer(
                  ignoring: game.missionFinished,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => game.rightPressed = true,
                    onPointerUp: (_) => game.rightPressed = false,
                    onPointerCancel: (_) => game.rightPressed = false,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0x220000FF),
                        border: Border.all(
                          color: Colors.lightBlueAccent.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '⟳',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // RESULT OVERLAY (centered, vertical layout)
              if (game.missionFinished)
                Positioned.fill(
                  child: SafeArea(
                    child: Container(
                      color: Colors.black.withOpacity(0.3),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xCC0A0F1A),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF00E0FF).withOpacity(0.5),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E0FF).withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                game.resultTitle,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Orbitron',
                                ),
                                textAlign: TextAlign.center,
                              ),

                              Gap.xs,

                              Text(
                                game.resultSubtitle,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                  fontFamily: 'Orbitron',
                                  letterSpacing: 1.2,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              Gap.md,

                              Text(
                                game.resultStats,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontFamily: 'Orbitron',
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              Gap.md,

                              // Medal display (only for non-AI mode)
                              if (!widget.aiChallengeMode && game.lastEarnedMedal != null && game.lastEarnedMedal != Medal.none)
                                Column(
                                  children: [
                                    Text(
                                      game.lastEarnedMedal!.emoji,
                                      style: const TextStyle(fontSize: 48),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${game.lastEarnedMedal!.displayName} Medal',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontFamily: 'Orbitron',
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    Gap.md,
                                  ],
                                ),

                              Text(
                                game.resultAdvice,
                                style: const TextStyle(
                                  color: Color(0xFF00E0FF),
                                  fontSize: 13,
                                  fontFamily: 'Orbitron',
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              Gap.md,

                              // View Replay and Stats buttons (only if recording available)
                              if (!widget.aiChallengeMode && game.getFlightRecording() != null)
                                Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        AuroraButton(
                                          label: 'VIEW REPLAY',
                                          onTap: () {
                                            final recording = game.getFlightRecording();
                                            if (recording != null) {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => ReplayViewerScreen(recording: recording),
                                                ),
                                              );
                                            }
                                          },
                                          filled: false,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                            horizontal: 16,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        AuroraButton(
                                          label: 'STATS',
                                          onTap: () {
                                            final recording = game.getFlightRecording();
                                            if (recording != null) {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => StatsDashboardScreen(recording: recording),
                                                ),
                                              );
                                            }
                                          },
                                          filled: false,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                            horizontal: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Gap.sm,
                                  ],
                                ),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AuroraButton(
                                    label: 'RETRY',
                                    onTap: _handleRetry,
                                    filled: true,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  AuroraButton(
                                    label: 'EXIT',
                                    onTap: () {
                                      // Pop and return a signal to refresh
                                      Navigator.pop(context, true);
                                    },
                                    filled: false,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 24,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              // Loading overlay on top (brief 100ms)
              if (_showLoading)
                Container(
                  alignment: Alignment.center,
                  color: const Color(0xCC0A0F1A),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      SizedBox(
                        width: 180,
                        child: LinearProgressIndicator(
                          minHeight: 4,
                          backgroundColor: Color(0x3300E0FF),
                          valueColor: AlwaysStoppedAnimation(Color(0xFF00E0FF)),
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Calibrating lander systems…',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 12,
                          color: Colors.white70,
                          letterSpacing: 1,
                        ),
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
}

// QA Checklist
// - No text overflows at 320dp width
// - Buttons ≥ 56dp high
// - All scrollables auto-scroll when dynamic content grows (MissionBrief)
// - Overlay on GameScreen never sits behind stats or HUD
// - Back buttons always visible and consistent style
// - Portrait only verified
