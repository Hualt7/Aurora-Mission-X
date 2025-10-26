import 'package:flutter/material.dart';

class MissionBriefScreen extends StatelessWidget {
  const MissionBriefScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textStyleHeader = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: Colors.tealAccent.shade400,
      letterSpacing: 0.5,
    );

    const textStyleBody = TextStyle(
      fontSize: 16,
      color: Colors.white70,
      height: 1.4,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title / Program
              Text(
                'JUSTITIA DESCENT TRAINING',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.tealAccent.shade400,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'UAE Student Lander Program • Team AURORA UAE',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white38,
                ),
              ),

              const SizedBox(height: 24),

              // Mission overview
              Text('MISSION OVERVIEW', style: textStyleHeader),
              const SizedBox(height: 8),
              const Text(
                'You are the pilot of a training lander approaching asteroid Justitia. '
                'Your objective is to achieve a controlled descent and touch down safely '
                'with minimal fuel usage.',
                style: textStyleBody,
              ),

              const SizedBox(height: 24),

              // Controls
              Text('FLIGHT CONTROLS', style: textStyleHeader),
              const SizedBox(height: 8),
              const Text(
                '⟲  ROTATE LEFT\n'
                '🔥  THRUST (MAIN ENGINE)\n'
                '⟳  ROTATE RIGHT\n\n'
                'Keep vertical speed low and fuel above zero. A hard impact will CRASH.',
                style: textStyleBody,
              ),

              const SizedBox(height: 24),

              // Learning goal
              Text('WHY THIS MATTERS', style: textStyleHeader),
              const SizedBox(height: 8),
              const Text(
                'This simulator teaches future UAE engineers core descent principles: '
                'attitude control, thrust vectoring, vertical velocity management, '
                'and fuel discipline under pressure.',
                style: textStyleBody,
              ),

              const Spacer(),

              // Begin button
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent.shade400,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 36,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushNamed(context, '/game');
                  },
                  child: const Text('BEGIN MISSION'),
                ),
              ),

              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'AURORA UAE • Prototype Build',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white24,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

