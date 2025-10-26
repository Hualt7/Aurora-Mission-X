import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final headerStyle = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: Colors.tealAccent.shade400,
      letterSpacing: 0.6,
    );

    const bodyStyle = TextStyle(
      fontSize: 15,
      color: Colors.white70,
      height: 1.4,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              Text('MISSION OVERVIEW', style: headerStyle),
              const SizedBox(height: 8),
              const Text(
                'Justitia Quest is a training simulator created by Team AURORA UAE. '
                'It teaches controlled landing on asteroid Justitia using thrust vectoring, '
                'attitude control, and fuel discipline.',
                style: bodyStyle,
              ),
              const SizedBox(height: 24),

              Text('AURA ASSISTANT', style: headerStyle),
              const SizedBox(height: 8),
              const Text(
                'AURA is the mission mentor concept. In the final vision, AURA will guide '
                'the trainee pilot during descent by giving warnings like:\n'
                '– "Vertical speed too high"\n'
                '– "Fuel critical, stabilize now"\n'
                '– "Adjust attitude before touchdown"\n\n'
                'This helps students learn decision-making under pressure.',
                style: bodyStyle,
              ),
              const SizedBox(height: 24),

              Text('WHY THIS MATTERS FOR THE UAE', style: headerStyle),
              const SizedBox(height: 8),
              const Text(
                'We want UAE students to experience real aerospace thinking from day one. '
                'Instead of only reading theory, they fly a descent profile, manage fuel, '
                'and try to land safely. This builds future planetary landing engineers.',
                style: bodyStyle,
              ),
              const SizedBox(height: 24),

              Text('STATUS', style: headerStyle),
              const SizedBox(height: 8),
              const Text(
                'This is an active prototype. Physics and landing logic are already working '
                'on real Android hardware. Visual polish, AR inspection mode, and AURA guidance '
                'are planned next.',
                style: bodyStyle,
              ),
              const SizedBox(height: 32),

              const Text(
                'Team AURORA UAE',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white30,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
