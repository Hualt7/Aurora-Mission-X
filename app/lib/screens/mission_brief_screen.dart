import 'package:flutter/material.dart';
import '../widgets/aurora_button.dart';

class MissionBriefScreen extends StatefulWidget {
  const MissionBriefScreen({super.key});

  @override
  State<MissionBriefScreen> createState() => _MissionBriefScreenState();
}

class _MissionBriefScreenState extends State<MissionBriefScreen> {
  final List<String> _dialogueLines = [
    'AURORA_AI > Welcome, Cadet. You are entering Aurora Mission X.',
    'AURORA_AI > Your assignment: perform precision landings on hostile terrain to support UAE deep space operations.',
    'AURORA_AI > A hard landing can destroy cargo, waste fuel, or end a mission.',
    'AURORA_AI > We will train you to descend, control rotation, and land on target pads using minimal fuel.',
    'AURORA_AI > Do not panic-burn your thrusters. Control is more important than power.',
    'AURORA_AI > Tap BEGIN TRAINING when ready.',
  ];

  final List<bool> _visibleLines = [];
  int _currentLineIndex = 0;

  @override
  void initState() {
    super.initState();
    _visibleLines.addAll(List.generate(_dialogueLines.length, (_) => false));
    _startTypingAnimation();
  }

  void _startTypingAnimation() {
    Future.delayed(const Duration(milliseconds: 800), () {
      _showNextLine();
    });
  }

  void _showNextLine() {
    if (_currentLineIndex < _dialogueLines.length) {
      setState(() {
        _visibleLines[_currentLineIndex] = true;
        _currentLineIndex++;
      });
      if (_currentLineIndex < _dialogueLines.length) {
        Future.delayed(const Duration(milliseconds: 1800), () {
          _showNextLine();
        });
      }
    }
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
              Color(0xFF0A0F1A),
              Color(0xFF111827),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Exit/Back button
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: GestureDetector(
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
                ),
              ),

              // Chat dialogue area
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 0; i < _dialogueLines.length; i++)
                          AnimatedOpacity(
                            opacity: _visibleLines[i] ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeIn,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0x2200E0FF).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF00E0FF).withOpacity(0.3),
                                  width: 1,
                                ),
                                boxShadow: _visibleLines[i]
                                    ? [
                                        BoxShadow(
                                          color:
                                              const Color(0xFF00E0FF).withOpacity(0.2),
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Text(
                                _dialogueLines[i],
                                style: const TextStyle(
                                  fontFamily: 'Orbitron',
                                  fontSize: 14,
                                  color: Color(0xFF00E0FF),
                                  letterSpacing: 0.8,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.left,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // BEGIN TRAINING button
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: AnimatedOpacity(
                  opacity: _currentLineIndex >= _dialogueLines.length ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 500),
                  child: IgnorePointer(
                    ignoring: _currentLineIndex < _dialogueLines.length,
                    child: AuroraButton(
                      label: 'BEGIN TRAINING',
                      fontSize: 16,
                      onTap: () {
                        Navigator.pushNamed(context, '/training-select');
                      },
                    ),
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