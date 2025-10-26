import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game/lander_game.dart';
import 'screens/home_screen.dart';
import 'screens/about_screen.dart';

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
        '/about': (context) => const AboutScreen(),

        // /game route: Flame game + touch controls overlayed
        '/game': (context) {
          final game = LanderGame();

          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Stack(
                children: [
                  // The Flame game itself (fills the screen)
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
                        color: const Color(0x3300FF00), // translucent green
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
                        color: const Color(0x33FF0000), // translucent red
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
                        color: const Color(0x330000FF), // translucent blue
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
