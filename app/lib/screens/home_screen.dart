import 'package:flutter/material.dart';
import '../widgets/aurora_title.dart';
import '../utils/nav.dart';
import 'mission_brief_screen.dart';
import 'about_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0F1A), // Dark blue
              Color(0xFF111827), // Darker gray-blue
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  // Settings button in top-right
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16, right: 0),
                      child: IconButton(
                        icon: const Icon(
                          Icons.settings,
                          color: Color(0xFF00E0FF),
                          size: 28,
                        ),
                        onPressed: () {
                          AuroraNav.pushFade(
                            context: context,
                            page: const SettingsScreen(),
                          );
                        },
                      ),
                    ),
                  ),
                  
                  const Spacer(flex: 2),
                  
                  // Main Title with animated shimmer
                  const AuroraTitle(
                    text: 'AURORA MISSION X',
                    fontSize: 36,
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Subtitle
                  const Text(
                    'UAE Deep Space Training Program',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 13,
                      color: Colors.white70,
                      letterSpacing: 1,
                    ),
                  ),
                  
                  const Spacer(flex: 3),
                  
                  // START MISSION Button with cyan glow gradient
                  _GradientGlowButton(
                    label: 'START MISSION',
                    onTap: () {
                      AuroraNav.pushFade(
                        context: context,
                        page: const MissionBriefScreen(),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // ABOUT THE PROJECT Button (outlined)
                  _OutlinedGlowButton(
                    label: 'ABOUT THE PROJECT',
                    onTap: () {
                      AuroraNav.pushFade(
                        context: context,
                        page: const AboutScreen(),
                      );
                    },
                  ),
                  
                  const Spacer(flex: 3),
                  
                  // Footer
                  const Padding(
                    padding: EdgeInsets.only(bottom: 32),
                    child: Text(
                      'Training future UAE mission engineers',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 11,
                        color: Colors.white30,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Gradient glow button with filled background
class _GradientGlowButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GradientGlowButton({
    required this.label,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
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
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

// Outlined glow button with transparent background
class _OutlinedGlowButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _OutlinedGlowButton({
    required this.label,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF00E0FF),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E0FF).withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF00E0FF),
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

