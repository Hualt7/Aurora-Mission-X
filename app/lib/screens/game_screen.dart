import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/lander_game.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final LanderGame game;

  @override
  void initState() {
    super.initState();
    game = LanderGame(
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
  }

  void _handleRetry() {
    game.resetMission();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0F1A),
              Color(0xFF111827),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // GAME ITSELF in the center
              Center(
                child: GameWidget(game: game),
              ),

              // LEFT control (rotate CCW)
              Positioned(
                left: 0,
                bottom: 0,
                width: screenWidth / 3,
                height: 120,
                child: IgnorePointer(
                  ignoring: game.missionFinished,
                  child: GestureDetector(
                    onTapDown: (_) {
                      if (!game.missionFinished) {
                        game.leftPressed = true;
                      }
                    },
                    onTapUp: (_) {
                      game.leftPressed = false;
                    },
                    onTapCancel: () {
                      game.leftPressed = false;
                    },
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
                  child: GestureDetector(
                    onTapDown: (_) {
                      if (!game.missionFinished) {
                        game.thrustPressed = true;
                      }
                    },
                    onTapUp: (_) {
                      game.thrustPressed = false;
                    },
                    onTapCancel: () {
                      game.thrustPressed = false;
                    },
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
                  child: GestureDetector(
                    onTapDown: (_) {
                      if (!game.missionFinished) {
                        game.rightPressed = true;
                      }
                    },
                    onTapUp: (_) {
                      game.rightPressed = false;
                    },
                    onTapCancel: () {
                      game.rightPressed = false;
                    },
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

              // EXIT BUTTON (always visible)
              Positioned(
                left: 16,
                bottom: 150,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC0A0F1A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF00E0FF),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E0FF).withOpacity(0.6),
                          blurRadius: 14,
                          spreadRadius: 2,
                        ),
                      ],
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
                          'EXIT',
                          style: TextStyle(
                            color: Color(0xFF00E0FF),
                            fontFamily: 'Orbitron',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // RETRY MISSION BUTTON (centered below result)
              if (game.missionFinished)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.of(context).size.height / 2 - 80, // centerish placement
                  child: Center(
                    child: GestureDetector(
                      onTap: () {
                        _handleRetry();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xCC0A0F1A),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF00E0FF),
                            width: 1.3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.5),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Text(
                          "RETRY MISSION",
                          style: TextStyle(
                            color: Color(0xFF00E0FF),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Orbitron',
                            letterSpacing: 1.1,
                          ),
                        ),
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
