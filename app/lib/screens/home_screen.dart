import 'dart:io';
import 'package:flutter/material.dart';
import '../widgets/aurora_title.dart';
import '../widgets/starfield_background.dart';
import 'rl_demo_screen.dart';
import '../widgets/aurora_background.dart';
import '../routes/fade_route.dart';
import 'mission_brief_screen.dart';
import 'about_screen.dart';
import 'settings_screen.dart';
import 'leaderboard_screen.dart';
// import 'ar_screen.dart'; // Temporarily disabled for production build
import 'ai_training_theater_screen.dart';
import 'practice_mode_screen.dart';
import 'tutorial_game_screen.dart';
import 'app_tour_screen.dart';
import 'replay_library_screen.dart';
import 'achievements_screen.dart';
import 'skins_screen.dart';
import 'challenges_screen.dart';
import 'coop_setup_screen.dart';
import 'theme_demo_screen.dart';
import '../widgets/aurora_button.dart';
import '../widgets/glass_button.dart';
import '../utils/haptic_utils.dart';
import '../utils/ar_availability.dart';
import '../ui/spacing.dart';
import '../services/progression_store.dart';
import '../theme/aurora_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeIn;

  late final AnimationController _pulseCtrl;
  late final Animation<double> _scale;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _fadeIn = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _scale = Tween<double>(
      begin: 0.985,
      end: 1.015,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _glow = Tween<double>(
      begin: 0.35,
      end: 0.85,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Check if app tour should be shown
    _checkAppTourStatus();
  }

  void _checkAppTourStatus() async {
    // Ensure ProgressionStore is loaded
    await ProgressionStore.load();

    // Check if this is a first-time user who hasn't seen the app tour
    if (!ProgressionStore.isAppTourCompleted()) {
      // Show app tour dialog after a short delay
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) {
          _showAppTourDialog();
        }
      });
    }
  }

  void _launchArMode() {
    // On Android, show warning about ARCore requirements
    if (Platform.isAndroid) {
      showDialog(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0F1A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.orangeAccent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.orangeAccent.withOpacity(0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orangeAccent,
                  size: 48,
                ),
                const SizedBox(height: 16),
                const Text(
                  'AR Mode Requirements',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: Colors.orangeAccent,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  ArAvailability.getAndroidRequirements(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white30),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'CANCEL',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 13,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          // pushFade(context, const ArScreen()); // Temporarily disabled for production build
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('AR mode temporarily unavailable')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'TRY ANYWAY',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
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
      );
    } else {
      // iOS - ARKit is always available, go directly to AR
      // pushFade(context, const ArScreen()); // Temporarily disabled for production build
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AR mode temporarily unavailable')),
      );
    }
  }

  void _showAppTourDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0F1A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AuroraTheme.cyan,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AuroraTheme.cyan.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // AURORA indicator
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AuroraTheme.cyan,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AuroraTheme.cyan,
                      blurRadius: 12,
                      spreadRadius: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Welcome, Pilot!',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: AuroraTheme.cyan,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'I\'m AURORA, your Aurora AI assistant.\n\nLet\'s have a look around the application.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // Mark app tour as skipped (completed)
                        ProgressionStore.markAppTourCompleted();
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white30),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'SKIP',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 13,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        pushFade(context, const AppTourScreen());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AuroraTheme.cyan,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'START TOUR',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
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
    );
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuroraBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const StarfieldBackground(starCount: 140, twinkle: true),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x000A0F1A), Color(0xCC0A0F1A)],
                ),
              ),
            ),
            SafeArea(
              child: FadeTransition(
                opacity: _fadeIn,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Settings Button (right)
                            IconButton(
                              icon: const Icon(
                                Icons.settings,
                                color: Color(0xFF00E0FF),
                                size: 28,
                              ),
                              onPressed: () {
                                pushFade(context, const SettingsScreen());
                              },
                              iconSize: 40,
                              padding: const EdgeInsets.all(8),
                              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 60),

                      const AuroraTitle(text: 'AURORA MISSION X', fontSize: 36),
                      Gap.sm,
                      const Text(
                        'UAE Deep Space Training Program',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 13,
                          color: Colors.white70,
                          letterSpacing: 1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Gap.xs,
                      const Text(
                        'Preparing for MBR Explorer — Justitia Landing 2035',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 11,
                          color: Color(0xFF00E0FF),
                          letterSpacing: 0.8,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 30),

                      AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (context, _) {
                          return Transform.scale(
                            scale: _scale.value,
                            child: GlassButton(
                              label: 'START MISSION',
                              icon: Icons.rocket_launch,
                              filled: true,
                              gradientColors: const [
                                Color(0xFF00E0FF),
                                Color(0xFF8A2BE2),
                              ],
                              onTap: () {
                                HapticUtils.medium();
                                pushFade(context, const MissionBriefScreen());
                              },
                            ),
                          );
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'LEADERBOARD',
                        icon: Icons.emoji_events,
                        filled: false,
                        gradientColors: const [Color(0xFFFFD700), Color(0xFFFF8800)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const LeaderboardScreen());
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'AI PERFORMANCE ANALYSIS',
                        icon: Icons.psychology,
                        filled: false,
                        gradientColors: const [Color(0xFF00E0FF), Color(0xFF8A2BE2)],
                        onTap: () {
                          HapticUtils.selection();
                          Navigator.pushNamed(context, '/performance-analysis');
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'PRACTICE MODE',
                        icon: Icons.tune,
                        filled: false,
                        gradientColors: const [Color(0xFF00FF88), Color(0xFF00CC66)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const PracticeModeScreen());
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'LANDING SITE SELECTION',
                        icon: Icons.map,
                        filled: false,
                        gradientColors: const [Color(0xFFFF6B00), Color(0xFFFF8800)],
                        onTap: () {
                          HapticUtils.selection();
                          Navigator.pushNamed(context, '/landing-site-selection');
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'REPLAY LIBRARY',
                        icon: Icons.video_library,
                        filled: false,
                        gradientColors: const [Color(0xFFFF6B6B), Color(0xFFFF1493)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const ReplayLibraryScreen());
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'ACHIEVEMENTS',
                        icon: Icons.emoji_events,
                        filled: false,
                        gradientColors: const [Color(0xFFFFD700), Color(0xFFFF8800)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const AchievementsScreen());
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'LANDER SKINS',
                        icon: Icons.palette,
                        filled: false,
                        gradientColors: const [Color(0xFFFF6B6B), Color(0xFFFF1493)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const SkinsScreen());
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'DAILY CHALLENGES',
                        icon: Icons.calendar_today,
                        filled: false,
                        gradientColors: const [Color(0xFF8A2BE2), Color(0xFF00E0FF)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const ChallengesScreen());
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'CO-OP MODE',
                        icon: Icons.people,
                        filled: false,
                        gradientColors: const [Color(0xFFFF6B6B), Color(0xFFFF1493)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const CoopSetupScreen());
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'AR',
                        icon: Icons.view_in_ar,
                        filled: false,
                        gradientColors: const [Color(0xFF00E0FF), Color(0xFF00B8CC)],
                        onTap: () {
                          HapticUtils.selection();
                          _launchArMode();
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'WATCH AI LEARN',
                        icon: Icons.psychology,
                        filled: false,
                        gradientColors: const [Color(0xFF8A2BE2), Color(0xFFFF1493)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const RlDemoScreen());
                        },
                      ),

                      Gap.md,

                      GlassButton(
                        label: 'ABOUT PROJECT',
                        icon: Icons.info_outline,
                        filled: false,
                        gradientColors: const [Color(0xFF00E0FF), Color(0xFF8A2BE2)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const AboutScreen());
                        },
                      ),

                      const SizedBox(height: 40),

                      const Padding(
                        padding: EdgeInsets.only(bottom: 28),
                        child: Text(
                          'A project by Team AURORA UAE · 2025',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 11,
                            color: Colors.white38,
                            letterSpacing: 1,
                          ),
                          textAlign: TextAlign.center,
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
    );
  }
}

// QA Checklist
// - No text overflows at 320dp width
// - Buttons ≥ 56dp high
// - All scrollables auto-scroll when dynamic content grows (MissionBrief)
// - Overlay on GameScreen never sits behind stats or HUD
// - Back buttons always visible and consistent style
// - Portrait only verified
