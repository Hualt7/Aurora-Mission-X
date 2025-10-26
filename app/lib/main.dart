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

      // first screen when app opens:
      initialRoute: '/',

      routes: {
        '/': (context) => const HomeScreen(),

        // the Flame game — this is your lander sim with gravity
        '/game': (context) => Scaffold(
              backgroundColor: Colors.black,
              body: SafeArea(
                child: GameWidget(
                  game: LanderGame(),
                ),
              ),
            ),

        // mission explanation / UAE context
        '/about': (context) => const AboutScreen(),
      },
    );
  }
}

