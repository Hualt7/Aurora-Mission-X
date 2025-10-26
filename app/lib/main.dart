import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game/lander_game.dart';
import 'screens/home_screen.dart';
import 'screens/about_screen.dart';
import 'screens/mission_brief_screen.dart';
import 'screens/ar_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JustitiaQuestApp());
}

class JustitiaQuestApp extends StatelessWidget {
  const JustitiaQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Justitia Quest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'Roboto',
        useMaterial3: false,
        colorScheme: ColorScheme.dark(
          primary: Colors.tealAccent.shade400,
          secondary: Colors.tealAccent.shade700,
          background: Colors.black,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/mission': (context) => const MissionBriefScreen(),
        '/about': (context) => const AboutScreen(),
        '/ar': (context) => const ArScreen(),
        '/game': (context) {
          final game = LanderGame();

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
        },
      },
    );
  }
}
