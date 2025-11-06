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
import 'ar_screen.dart';
import 'ai_training_theater_screen.dart';
import 'practice_mode_screen.dart';
import '../widgets/aurora_button.dart';
import '../widgets/glass_button.dart';
import '../utils/haptic_utils.dart';
import '../ui/spacing.dart';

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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: IconButton(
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
                        ),
                      ),

                      const Spacer(flex: 2),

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

                      const Spacer(flex: 3),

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
                        label: 'AR MODE',
                        icon: Icons.view_in_ar,
                        filled: false,
                        gradientColors: const [Color(0xFF00E0FF), Color(0xFF00B8CC)],
                        onTap: () {
                          HapticUtils.selection();
                          pushFade(context, const ArScreen());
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

                      const Spacer(flex: 3),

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
