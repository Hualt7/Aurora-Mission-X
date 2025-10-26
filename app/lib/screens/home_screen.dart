import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final titleStyle = TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: Colors.tealAccent.shade400,
      letterSpacing: 1.5,
    );

    const subtitleStyle = TextStyle(
      fontSize: 14,
      color: Colors.white54,
      letterSpacing: 0.5,
    );

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0A0A16),
            Color(0xFF000000),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header / Title
                Text('JUSTITIA QUEST', style: titleStyle),
                const SizedBox(height: 8),
                const Text(
                  'UAE Lander Training Simulator',
                  style: subtitleStyle,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Team AURORA UAE',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white24,
                    letterSpacing: 0.8,
                  ),
                ),

                const Spacer(),

                // Buttons
                _MainButton(
                  label: 'START SIMULATION',
                  onTap: () {
                    Navigator.pushNamed(context, '/mission');
                  },
                ),
                const SizedBox(height: 16),

                _MainButton(
                  label: 'MISSION BRIEF',
                  onTap: () {
                    Navigator.pushNamed(context, '/mission');
                  },
                ),
                const SizedBox(height: 16),

                _MainButton(
                  label: 'ABOUT / PURPOSE',
                  onTap: () {
                    Navigator.pushNamed(context, '/about');
                  },
                ),
                const SizedBox(height: 16),

                _ArModeButton(
                  onTap: () {
                    Navigator.pushNamed(context, '/ar');
                  },
                ),

                const Spacer(),

                // Footer
                const Text(
                  'Prototype build • Educational use\nNot flight-certified',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white24,
                    height: 1.4,
                    letterSpacing: 0.5,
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

class _MainButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _MainButton({required this.label, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.tealAccent.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.tealAccent.shade400.withOpacity(0.5),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.tealAccent.shade400.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.tealAccent.shade400,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArModeButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ArModeButton({required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.cyanAccent.withOpacity(0.6),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.15),
              blurRadius: 15,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.camera_outlined,
              color: Colors.cyanAccent,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              'AR MODE',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

