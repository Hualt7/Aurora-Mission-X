import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF2D1B4E),  // Deep purple
            Color(0xFF1E3A5F),  // Navy blue
            Color(0xFF0A1F3D),  // Dark blue
            Color(0xFF0F1B2E),  // Very dark blue
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Pulsing title with neon cyan aura
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final pulseValue = _pulseController.value;
                    final glowOpacity = 0.3 + (pulseValue * 0.2);
                    final textOpacity = 0.9 + (pulseValue * 0.1);
                    
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer glow shadow
                        Text(
                          'AURORA MISSION X',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            foreground: Paint()
                              ..style = PaintingStyle.stroke
                              ..strokeWidth = 2
                              ..color = Colors.cyanAccent.withOpacity(glowOpacity),
                            shadows: [
                              Shadow(
                                color: Colors.cyanAccent.withOpacity(glowOpacity),
                                blurRadius: 20,
                              ),
                              Shadow(
                                color: Colors.cyanAccent.withOpacity(glowOpacity * 0.5),
                                blurRadius: 40,
                              ),
                            ],
                          ),
                        ),
                        // Main text with opacity pulse
                        Text(
                          'AURORA MISSION X',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.white.withOpacity(textOpacity),
                            letterSpacing: 3,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                
                const SizedBox(height: 60),
                
                // Start Mission button
                _GlowButton(
                  label: 'Start Mission',
                  emoji: '🚀',
                  onTap: () {
                    Navigator.pushNamed(context, '/game');
                  },
                  isPrimary: true,
                ),
                
                const SizedBox(height: 20),
                
                // AR Mode button
                _GlowButton(
                  label: 'AR Mode',
                  emoji: '🛰️',
                  onTap: () {
                    Navigator.pushNamed(context, '/ar');
                  },
                  isPrimary: false,
                ),
                
                const SizedBox(height: 40),
                
                // About / Credits button
                _GlowButton(
                  label: 'About / Credits',
                  emoji: 'ℹ️',
                  onTap: () {
                    Navigator.pushNamed(context, '/about');
                  },
                  isPrimary: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlowButton extends StatelessWidget {
  final String label;
  final String emoji;
  final VoidCallback onTap;
  final bool isPrimary;

  const _GlowButton({
    required this.label,
    required this.emoji,
    required this.onTap,
    required this.isPrimary,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final buttonColor = isPrimary ? Colors.cyanAccent : Colors.blueAccent;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
        decoration: BoxDecoration(
          color: buttonColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: buttonColor,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: buttonColor.withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 3,
            ),
            BoxShadow(
              color: buttonColor.withOpacity(0.3),
              blurRadius: 40,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: buttonColor,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


