import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.tealAccent,
        foregroundColor: Colors.black,
        title: const Text(
          'Mission Brief',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Text(
            "MISSION OVERVIEW:\n\n"
            "You are a trainee pilot for the UAE asteroid exploration program. "
            "Your job is to guide an unmanned lander to a safe touchdown "
            "on asteroid Justitia.\n\n"
            "OBJECTIVE:\n"
            "• Land with a safe vertical speed (below ~4 m/s).\n"
            "• Avoid hard impact.\n"
            "• Conserve fuel.\n\n"
            "AURA ASSISTANT:\n"
            "Your onboard AI assistant, AURA, will warn you if descent speed "
            "is too high and suggest corrections.\n\n"
            "WHY THIS MATTERS:\n"
            "This simulator teaches real space landing logic (thrust control, "
            "attitude adjustment, fuel management) in a fun way for future UAE engineers.",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
