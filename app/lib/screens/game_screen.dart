import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flame/game.dart';
import '../game/lander_game.dart';
import '../models/mission_config.dart';
import '../utils/nav.dart';

class GameScreen extends StatefulWidget {
  final MissionConfig mission;

  const GameScreen({
    super.key,
    required this.mission,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final LanderGame game;
  Timer? _uiTimer;

  @override
  void initState() {
    super.initState();
    game = LanderGame(
      mission: widget.mission,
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

    _uiTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() {
        // Periodic rebuild to reflect live coaching and HUD changes.
      });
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

              // AURORA coach overlay (top-right), above game but below controls/HUD
              if (game.coachMessage.isNotEmpty && !game.missionFinished)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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

              // RESULT OVERLAY (centered, vertical layout)
              if (game.missionFinished)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.3), // semi-transparent backdrop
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
                            // Big result line (CRASHED ❌ / LANDED SAFE ✅)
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
                            
                            const SizedBox(height: 8),
                            
                            // Subtitle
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
                            
                            const SizedBox(height: 16),
                            
                            // Stats (Impact Speed / Fuel Remaining)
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
                            
                            const SizedBox(height: 16),
                            
                            // Coaching line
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
                            
                            const SizedBox(height: 24),
                            
                            // RETRY MISSION button
                            GestureDetector(
                              onTap: () {
                                _handleRetry();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xCC0A0F1A),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFF00E0FF),
                                    width: 1.5,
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
                            
                            const SizedBox(height: 16),
                            
                            // EXIT TO MENU button (cyan gradient like START MISSION)
                            GestureDetector(
                              onTap: () {
                                AuroraNav.pop(context);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 40,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00E0FF),
                                      Color(0xFF00B8CC),
                                    ],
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
                                  'EXIT TO MENU',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Orbitron',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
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
