import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A0F1A), Color(0xFF111827)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // BACK button row at the top
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x660A0F1A),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back,
                              color: Color(0xFF00E0FF),
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'BACK',
                              style: TextStyle(
                                color: Color(0xFF00E0FF),
                                fontFamily: 'Orbitron',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Expanded scroll content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // CARD 1: WHAT IS AURORA MISSION X?
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x1100E0FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.3),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'WHAT IS AURORA MISSION X?',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF00E0FF),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'AURORA MISSION X is an immersive UAE deep space landing simulator that transforms students into future lunar mission engineers.\n\n'
                              'Through cutting-edge physics simulation and AI-powered guidance, cadets master the critical skills required for real planetary landings: '
                              'precision thrust vectoring, real-time trajectory correction, fuel optimization, and hazard navigation.\n\n'
                              'Built on authentic aerospace principles, this training platform bridges classroom theory with practical mission control experience, '
                              'preparing the next generation of UAE space pioneers for humanity\'s expansion beyond Earth.',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 13,
                                color: Colors.white70,
                                letterSpacing: 0.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // CARD 2: HOW TRAINING WORKS
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x1100E0FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.3),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'HOW TRAINING WORKS',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF00E0FF),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'The training program follows a progressive 14-stage curriculum, each meticulously designed to build mission-critical competencies:\n',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 13,
                                color: Colors.white70,
                                letterSpacing: 0.5,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Bullet points
                            ..._getBulletPoints().map(
                              (bullet) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '• ',
                                      style: TextStyle(
                                        fontFamily: 'Orbitron',
                                        fontSize: 13,
                                        color: Color(0xFF00E0FF),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        bullet,
                                        style: const TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 13,
                                          color: Colors.white70,
                                          letterSpacing: 0.5,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Each stage introduces authentic mission parameters: limited fuel reserves, real-time telemetry, environmental hazards, and dynamic weather conditions. '
                              'Cadets receive instant AI-powered feedback from AURORA, our Gemini-powered training assistant, ensuring rapid skill development.\n\n'
                              'Upon completion, pilots face the ultimate test: an AI vs Human landing challenge powered by reinforcement learning algorithms, '
                              'demonstrating their mastery against an intelligent autonomous system trained on thousands of simulated landings.',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 13,
                                color: Colors.white70,
                                letterSpacing: 0.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // CARD 3: TEAM
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x1100E0FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.3),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TEAM',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF00E0FF),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Team AURORA UAE\n\n'
                              'Husain Altelly\n'
                              'Robotics & AI — Khalifa University\n\n'
                              'Hoor Salman\n'
                              'Computer Engineering — United Arab Emirates University\n\n'
                              'AI Assistant: AURORA\n'
                              'Powered by Google Gemini 2.5 Flash',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 13,
                                color: Colors.white70,
                                letterSpacing: 0.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Footer texts
                      const SizedBox(height: 24),
                      const Text(
                        'This project was built for the UAE Planet X / Space Aware 2025 challenge '
                        'to inspire future mission engineers.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 10,
                          color: Colors.white38,
                          letterSpacing: 0.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Powered by Flutter + Flame Engine',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 10,
                          color: Colors.white30,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _getBulletPoints() {
    return [
      'Stage 1: Basic Descent — Master thrust management and vertical velocity control',
      'Stage 2: Rotation Control — Achieve precise angular control and orientation',
      'Stage 3: Low Fuel Survival — Execute landings with minimal fuel reserves',
      'Stage 4: Hazard Dodge — Navigate around debris and obstacles',
      'Stage 5: Wind Drift Compensation — Correct for atmospheric drift and lateral forces',
      'Stage 6: Night Landing — Navigate using instruments and limited visibility',
      'Stage 7: Horizontal Transit — Fly from one pad to another',
      'Stage 8: The Long Haul — Epic journey across vast distances (UNLIMITED FUEL)',
      'Stage 9: Sky Fortress Descent — Launch from high altitude through hazards (UNLIMITED FUEL)',
      'Stage 10: Valley Runner — Navigate low-altitude terrain (UNLIMITED FUEL)',
      'Stage 11: Tower Climb — Vertical ascent against gravity and wind (UNLIMITED FUEL)',
      'Stage 12: Crater Crossing — Traverse deep basins with crosswinds (UNLIMITED FUEL)',
      'Stage 13: Midnight Express — Full-map night flight (UNLIMITED FUEL)',
      'Stage 14: Gauntlet Run — Ultimate test with all challenges combined (UNLIMITED FUEL)',
    ];
  }
}
