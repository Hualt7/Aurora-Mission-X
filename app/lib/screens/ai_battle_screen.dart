import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/lander_game.dart';
import '../data/missions.dart';

class AiBattleScreen extends StatefulWidget {
  const AiBattleScreen({super.key});

  @override
  State<AiBattleScreen> createState() => _AiBattleScreenState();
}

class _AiBattleScreenState extends State<AiBattleScreen> {
  late LanderGame game;

  String _formatCopilotCoach(String text) {
    if (text.startsWith('AURORA:')) {
      return text.replaceFirst('AURORA:', 'AURORA (COPILOT):');
    }
    return 'AURORA (COPILOT): $text';
  }

  @override
  void initState() {
    super.initState();
    // For now, just use Stage 5 config (hazards on) to make it spicy
    game = LanderGame(
      mission: missions[4], // stage 5 index
      aiChallengeMode: true,
      onMissionEnd: () {
        setState(() {});
      },
      onMissionReset: () {
        setState(() {});
      },
    );

    // Rebuild overlay when game state changes
    game.onStateChanged = () {
      if (!mounted) return;

      // avoid setState during frame build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    };
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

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
          child: Stack(
            children: [
              // back button top-left
              Positioned(
                top: 16,
                left: 16,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E0FF).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF00E0FF),
                        width: 1,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back,
                          color: Color(0xFF00E0FF),
                          size: 20,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Back',
                          style: TextStyle(
                            color: Color(0xFF00E0FF),
                            fontFamily: 'Orbitron',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // header text top-center
              Positioned(
                top: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Column(
                    children: const [
                      Text(
                        'PLAYER vs AURORA_AI',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 14,
                          color: Color(0xFF00E0FF),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'First safe landing wins',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 10,
                          color: Colors.white54,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // game widget
              Center(child: GameWidget(game: game)),

              // Player coach overlay (top-right) - only for the human player's game
              if (game.coachMessage.isNotEmpty)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 200),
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
                      _formatCopilotCoach(game.coachMessage),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

              // player controls (same layout as existing GameScreen)
              Positioned(
                left: 0,
                bottom: 0,
                width: screenW / 3,
                height: 120,
                child: GestureDetector(
                  onTapDown: (_) => game.leftPressed = true,
                  onTapUp: (_) => game.leftPressed = false,
                  onTapCancel: () => game.leftPressed = false,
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
              Positioned(
                left: screenW / 3,
                bottom: 0,
                width: screenW / 3,
                height: 120,
                child: GestureDetector(
                  onTapDown: (_) => game.thrustPressed = true,
                  onTapUp: (_) => game.thrustPressed = false,
                  onTapCancel: () => game.thrustPressed = false,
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
              Positioned(
                left: screenW * 2 / 3,
                bottom: 0,
                width: screenW / 3,
                height: 120,
                child: GestureDetector(
                  onTapDown: (_) => game.rightPressed = true,
                  onTapUp: (_) => game.rightPressed = false,
                  onTapCancel: () => game.rightPressed = false,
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

              // END-OF-MISSION OVERLAY (winner panel)
              if (game.aiChallengeMode &&
                  (game.missionFinished || game.battleFinished))
                Container(
                  color: const Color(0xCC000000),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            game.battleResultTitle,
                            style: const TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            game.battleResultDetail,
                            style: const TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 13,
                              color: Colors.white70,
                              letterSpacing: 0.8,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),

                          // Retry / Exit row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    game.resetMission();
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x2200E0FF),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFF00E0FF),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF00E0FF,
                                        ).withOpacity(0.4),
                                        blurRadius: 12,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    'RETRY',
                                    style: TextStyle(
                                      fontFamily: 'Orbitron',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF00E0FF),
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x22FF0000),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.redAccent,
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.redAccent.withOpacity(
                                          0.3,
                                        ),
                                        blurRadius: 12,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    'EXIT',
                                    style: TextStyle(
                                      fontFamily: 'Orbitron',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.redAccent,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
