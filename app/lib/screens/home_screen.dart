import 'package:flutter/material.dart';
import '../widgets/aurora_title.dart';
import '../widgets/aurora_button.dart';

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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                
                // Main Title
                const AuroraTitle(
                  text: 'AURORA MISSION X',
                  fontSize: 36,
                ),
                
                const SizedBox(height: 12),
                
                // Subtitle
                const Text(
                  'Team AURORA UAE • 2025',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 14,
                    color: Colors.white70,
                    letterSpacing: 1.5,
                  ),
                ),
                
                const Spacer(flex: 3),
                
                // Mission Button
                _AuroraButton(
                  label: 'START MISSION 🚀',
                  onTap: () {
                    Navigator.pushNamed(context, '/mission-brief');
                  },
                ),
                
                const SizedBox(height: 20),
                
                // AR Mode Button
                _AuroraButton(
                  label: 'AR MODE 🛰️',
                  onTap: () {
                    Navigator.pushNamed(context, '/ar');
                  },
                ),
                
                const SizedBox(height: 20),
                
                // About Button
                _AuroraButton(
                  label: 'ABOUT / CREDITS',
                  onTap: () {
                    Navigator.pushNamed(context, '/about');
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
    );
  }
}

class _AuroraButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _AuroraButton({
    required this.label,
    required this.onTap,
    super.key,
  });

  @override
  State<_AuroraButton> createState() => _AuroraButtonState();
}

class _AuroraButtonState extends State<_AuroraButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final glowIntensity = (_animation.value.clamp(0.0, 1.0) * 0.5) + 0.3;
        
        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF00E0FF).withOpacity(0.6),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00E0FF).withOpacity(glowIntensity),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ShaderMask(
              shaderCallback: (bounds) {
                return LinearGradient(
                  colors: const [
                    Color(0xFF00E0FF),
                    Colors.white,
                    Color(0xFF00E0FF),
                  ],
                  stops: [
                    0.0,
                    _animation.value.clamp(0.0, 1.0),
                    (_animation.value * 1.2).clamp(0.0, 1.0),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ).createShader(bounds);
              },
              child: Text(
                widget.label,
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
          ),
        );
      },
    );
  }
}

