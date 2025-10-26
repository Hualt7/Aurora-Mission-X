import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/game_screen.dart';
import 'screens/ar_screen.dart';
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
        scaffoldBackgroundColor: const Color(0xFF000011),
        fontFamily: 'Roboto',
        useMaterial3: false,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00FFFF), // neon cyan
          secondary: Color(0xFF0099FF), // neon blue
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 28,
            color: Colors.cyanAccent,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 14,
            color: Colors.white70,
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/game': (context) => GameScreen(),
        '/ar': (context) => const ArScreen(),
        '/about': (context) => const AboutScreen(),
      },
    );
  }
}
