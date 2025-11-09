import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/game_screen.dart';
// import 'screens/ar_screen.dart'; // Temporarily disabled for production build
import 'screens/about_screen.dart';
import 'screens/mission_brief_screen.dart';
import 'screens/training_select_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/ai_battle_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/theme_demo_screen.dart';
import 'screens/landing_site_selection_screen.dart';
import 'screens/performance_analysis_screen.dart';
import 'data/missions.dart';
import 'services/settings_store.dart';
import 'services/progression_store.dart';
import 'services/leaderboard_store.dart';
import 'services/sfx_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/firestore_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyBjjagTwGal_aM7KTfZRw8ub5jK9RP5br0',
        authDomain: 'kuproj-784f9.firebaseapp.com',
        projectId: 'kuproj-784f9',
        storageBucket: 'kuproj-784f9.firebasestorage.app',
        messagingSenderId: '866502635145',
        appId: '1:866502635145:web:YOUR_APP_ID',
      ),
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('❌ Firebase initialization error: $e');
  }
  
  // Initialize local services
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
      title: 'AURORA MISSION X',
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
          error: Color(0xFFFF2D55),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 28,
            color: Color(0xFF00E0FF),
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
          ),
          headlineMedium: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 22,
            color: Color(0xFF00E0FF),
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 18,
            color: Colors.white,
            letterSpacing: 1.0,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 16,
            color: Colors.white70,
            letterSpacing: 0.5,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 14,
            color: Colors.white70,
          ),
          bodySmall: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 12,
            color: Colors.white60,
          ),
          labelLarge: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 14,
            color: Color(0xFF00E0FF),
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1F2937).withOpacity(0.3),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(
              color: Color(0x4D00E0FF),
              width: 1,
            ),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00E0FF),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1F2937).withOpacity(0.3),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0x4D00E0FF),
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0x4D00E0FF),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFF00E0FF),
              width: 2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
      home: const AuthWrapper(),
      routes: {
        '/auth': (context) => const AuthScreen(),
        '/splash': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/mission-brief': (context) => const MissionBriefScreen(),
        '/training-select': (context) => const TrainingSelectScreen(),
        '/landing-site-selection': (context) => const LandingSiteSelectionScreen(),
        '/performance-analysis': (context) => const PerformanceAnalysisScreen(),
        '/game': (context) =>
            GameScreen(mission: missions[0]), // Default to stage 1
        // '/ar': (context) => const ArScreen(), // Temporarily disabled for production build
        '/about': (context) => const AboutScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/ai-battle': (context) => const AiBattleScreen(),
        '/theme-demo': (context) => const ThemeDemoScreen(),
      },
    );
  }
}

// Auth wrapper to check if user is signed in
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseAuthService.authStateChanges,
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0A0F1A),
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF00E0FF),
              ),
            ),
          );
        }
        
        // User is signed in
        if (snapshot.hasData && snapshot.data != null) {
          // Update last active timestamp
          FirestoreService.updateLastActive();
          return const SplashScreen();
        }
        
        // User is not signed in
        return const AuthScreen();
      },
    );
  }
}
