import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/lander_game.dart';

class GameScreen extends StatelessWidget {
  final LanderGame game;

  GameScreen({super.key}) : game = LanderGame();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Flame game itself
            Positioned.fill(
              child: GameWidget(game: game),
            ),

            // LEFT control (rotate counterclockwise)
            Positioned(
              left: 0,
              bottom: 0,
              width: MediaQuery.of(context).size.width / 3,
              height: 120,
              child: GestureDetector(
                onTapDown: (_) {
                  game.leftPressed = true;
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

            // THRUST control (main engine)
            Positioned(
              left: MediaQuery.of(context).size.width / 3,
              bottom: 0,
              width: MediaQuery.of(context).size.width / 3,
              height: 120,
              child: GestureDetector(
                onTapDown: (_) {
                  game.thrustPressed = true;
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

            // RIGHT control (rotate clockwise)
            Positioned(
              left: MediaQuery.of(context).size.width * 2 / 3,
              bottom: 0,
              width: MediaQuery.of(context).size.width / 3,
              height: 120,
              child: GestureDetector(
                onTapDown: (_) {
                  game.rightPressed = true;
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
          ],
        ),
      ),
    );
  }
}
