import 'package:flutter/material.dart';
import '../models/mission_config.dart';
import '../utils/nav.dart';
import 'game_screen.dart';

class StageBriefScreen extends StatelessWidget {
  final MissionConfig mission;

  const StageBriefScreen({
    super.key,
    required this.mission,
  });

  List<String> _getTrainingTips() {
    // Generate tips based on mission characteristics
    final tips = <String>[];
    
    if (mission.windX > 0) {
      tips.add('Wind will push you sideways. Use rotation + thrust to correct.');
      tips.add('Anticipate drift early and compensate with controlled burns.');
    } else if (mission.startingFuel < 50) {
      tips.add('Fuel is limited. Use short, controlled bursts.');
      tips.add('Plan your descent path carefully before starting.');
    } else if (mission.nightMode) {
      tips.add('Visibility is low. Trust your HUD: ALT and VSPD.');
      tips.add('Landing pad will glow - use it as your guide.');
    } else {
      tips.add('Use main thruster 🔥 to slow down before touchdown.');
      tips.add('Keep vertical speed under 140 m/s when landing.');
      if (mission.stage >= 3) {
        tips.add('Aim for the glowing cyan landing pad for full score.');
      }
    }
    
    return tips;
  }

  @override
  Widget build(BuildContext context) {
    final tips = _getTrainingTips();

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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isShort = constraints.maxHeight < 700;
              return Column(
                children: [
              // Header with back button
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => AuroraNav.pop(context),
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

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFF00E0FF),
                          Color(0xFF00B8CC),
                          Color(0xFF00E0FF),
                        ],
                      ).createShader(bounds),
                      child: Text(
                        'Stage ${mission.stage}: ${mission.title}',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: isShort ? 20.0 : 24.0,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      mission.objective,
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 14,
                        color: Colors.white70,
                        letterSpacing: 0.8,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Training Tips panel
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x1100E0FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.5),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Training Tips',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 16,
                                color: Color(0xFF00E0FF),
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...tips.map((tip) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '• ',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 14,
                                          color: Color(0xFF00E0FF),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          tip,
                                          style: const TextStyle(
                                            fontFamily: 'Orbitron',
                                            fontSize: 13,
                                            color: Colors.white70,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Demo placeholder
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0x1100E0FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Demo playback coming soon',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 12,
                              color: Colors.white38,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

                  // START STAGE button
                  Padding(
                    padding: EdgeInsets.all(isShort ? 12.0 : 16.0),
                    child: GestureDetector(
                      onTap: () {
                        AuroraNav.pushSlideUp(
                          context: context,
                          page: GameScreen(mission: mission),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF00E0FF),
                              Color(0xFF00B8CC),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.6),
                              blurRadius: 16,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'YOUR TURN — START STAGE',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: isShort ? 14.0 : 16.0,
                              color: const Color(0xFF0A0F1A),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

