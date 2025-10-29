import 'package:flutter/material.dart';
import '../widgets/aurora_title.dart';
import '../widgets/starfield_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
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

    _scale = Tween<double>(begin: 0.985, end: 1.015).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _glow = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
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
    return Scaffold(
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
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: IconButton(
                          icon: const Icon(Icons.settings,
                              color: Color(0xFF00E0FF), size: 28),
                          onPressed: () {
                            Navigator.pushNamed(context, '/settings');
                          },
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),

                    const AuroraTitle(
                      text: 'AURORA MISSION X',
                      fontSize: 36,
                    ),
                    const SizedBox(height: 12),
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
                          child: GestureDetector(
                            onTap: () => Navigator.pushNamed(context, '/mission-brief'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 40),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF00E0FF), Color(0xFF00B8CC)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00E0FF)
                                        .withOpacity(0.25 + 0.35 * _glow.value),
                                    blurRadius: 18 + 8 * _glow.value,
                                    spreadRadius: 1 + 1 * _glow.value,
                                  ),
                                ],
                              ),
                              child: const Text(
                                'START MISSION',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Orbitron',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/about'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 40),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF), width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.35),
                              blurRadius: 14, spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Text(
                          'ABOUT THE PROJECT',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF00E0FF),
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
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
    );
  }
}

