import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/game_screen.dart';
import 'screens/ar_screen.dart';
import 'screens/about_screen.dart';
import 'screens/mission_brief_screen.dart';
import 'screens/training_select_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/ai_battle_screen.dart';
import 'data/missions.dart';
import 'services/settings_store.dart';
import 'services/progression_store.dart';
import 'services/leaderboard_store.dart';
import 'services/sfx_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsStore.load();
  await ProgressionStore.load(); // Load medal and progression data
  await LeaderboardStore.load(); // Load leaderboard data
  await SFXService().initialize(); // Initialize sound effects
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
        scaffoldBackgroundColor: const Color(0xFF0A0F1A),
        fontFamily: 'Orbitron',
        useMaterial3: false,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E0FF),
          secondary: Color(0xFF00B8CC),
          background: Color(0xFF0A0F1A),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 28,
            color: Color(0xFF00E0FF),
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
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/': (context) => const HomeScreen(),
        '/mission-brief': (context) => const MissionBriefScreen(),
        '/training-select': (context) => const TrainingSelectScreen(),
        '/game': (context) =>
            GameScreen(mission: missions[0]), // Default to stage 1
        '/ar': (context) => const ArScreen(),
        '/about': (context) => const AboutScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/ai-battle': (context) => const AiBattleScreen(),
      },
    );
  }
}
