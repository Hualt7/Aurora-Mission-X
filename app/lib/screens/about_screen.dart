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
            colors: [
              Color(0xFF0A0F1A),
              Color(0xFF111827),
            ],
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
                              'AURORA MISSION X is an interactive UAE deep space landing trainer.\n\n'
                              'Students learn how real landers control thrust, angle, and descent speed '
                              'so they can touch down safely on extreme terrain.',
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
                              'Your training is split into 7 stages. Each stage teaches one real landing skill:',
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
                            ..._getBulletPoints().map((bullet) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '• ',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 13,
                                          color: Colors.white70,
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
                                )),
                            const SizedBox(height: 12),
                            const Text(
                              'After training, you face an AI pilot in a landing challenge.',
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
                              'Team AURORA UAE\n'
                              'Husain — Mission Systems & Flight Control\n'
                              'Hoor — UI / UX, Training Flow, Outreach\n'
                              'AI Copilot — AURORA_AI',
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
      'Controlled descent',
      'Rotation stability',
      'Precision pad landing',
      'Low fuel survival',
      'Hazard avoidance',
      'Wind drift compensation',
      'Night landing',
    ];
  }
}