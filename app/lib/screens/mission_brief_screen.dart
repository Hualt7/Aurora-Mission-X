import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/aurora_title.dart';
import '../widgets/aurora_button.dart';
import '../ui/spacing.dart';
import '../utils/nav.dart';
import 'training_select_screen.dart';

class MissionBriefScreen extends StatefulWidget {
  const MissionBriefScreen({super.key});

  @override
  State<MissionBriefScreen> createState() => _MissionBriefScreenState();
}

class _MissionBriefScreenState extends State<MissionBriefScreen> {
  // Conversation log shown on screen
  final List<_ChatEntry> _messages = [];

  // Scroll controller for chat ListView
  final ScrollController _chatScrollController = ScrollController();

  // Scripted intro briefing from AURORA
  final List<String> _script = const [
    "AURORA: Welcome, Cadet. You’re entering the UAE Deep Space Training Program.",
    "AURORA: Your mission is to master controlled descent and precision landing.",
    "AURORA: We’ll build your skills step by step—thrust control, rotation, targeting.",
    "AURORA: Every safe landing protects payloads, science, and future crewed missions.",
    "AURORA: Watch your ALT and VSPD. Fuel is limited. Plan, correct, breathe.",
    "AURORA: When ready, begin training. I’ll be with you on every step.",
  ];

  // Typing / sequencing state
  bool _isTyping = false;
  bool _finishedBriefing = false;
  int _currentScriptIndex = 0;

  // Q&A removed for streamlined brief

  @override
  void initState() {
    super.initState();
    _playBriefingSequence();
  }

  @override
  void dispose() {
    _chatScrollController.dispose();
    super.dispose();
  }

  Future<void> _playBriefingSequence() async {
    // reveal scripted AURORA lines one by one with human-ish pacing
    while (_currentScriptIndex < _script.length && mounted) {
      setState(() {
        _isTyping = true;
      });

      // "thinking" pause before each line (make it feel alive)
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;

      // push next line
      final line = _script[_currentScriptIndex];
      _messages.add(
        _ChatEntry(
          speaker: "AURORA",
          text: line.trim(),
          fromAurora: true,
        ),
      );

      setState(() {
        _isTyping = false;
        _currentScriptIndex += 1;
      });

      // Auto-scroll to bottom after adding message
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_chatScrollController.hasClients) {
          _chatScrollController.animateTo(
            _chatScrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });

      // small pause after showing a line
      await Future.delayed(const Duration(milliseconds: 800));
    }

    if (!mounted) return;
    setState(() {
      _finishedBriefing = true;
    });
  }

  // Q&A handlers removed

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A0F1A), Color(0xFF111827)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final h = constraints.maxHeight;
              final isShort = h < 700;

              final titleSize = isShort ? 24.0 : 28.0;
              final subFont = isShort ? 10.0 : 12.0;

              return Column(
                children: [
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

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        AuroraTitle(
                          text: 'Mission Briefing',
                          fontSize: titleSize,
                        ),
                        Gap.xs,
                        Text(
                          'Training Clearance: LEVEL A1',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: subFont,
                            color: Colors.white70,
                            letterSpacing: 1,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  Gap.md,

                  Expanded(
                    child: SingleChildScrollView(
                      controller: _chatScrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20)
                          .add(const EdgeInsets.only(bottom: 24)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final entry in _messages)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _ChatBubble(entry: entry),
                            ),
                          if (_isTyping) const _TypingIndicator(),
                          Gap.xxl,
                        ],
                      ),
                    ),
                  ),

                  AnimatedOpacity(
                    opacity: _finishedBriefing ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: IgnorePointer(
                      ignoring: !_finishedBriefing,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: Center(
                          child: AuroraButton(
                            label: 'BEGIN TRAINING',
                            onTap: () {
                              AuroraNav.pushFade(
                                context: context,
                                page: const TrainingSelectScreen(),
                              );
                            },
                            style: AuroraButtonStyle.filled,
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

// A single chat entry in the log
class _ChatEntry {
  final String speaker; // "AURORA" or "YOU"
  final String text;
  final bool fromAurora;
  _ChatEntry({
    required this.speaker,
    required this.text,
    required this.fromAurora,
  });
}

// Visual bubble for a chat entry
class _ChatBubble extends StatelessWidget {
  final _ChatEntry entry;
  const _ChatBubble({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Text(
      entry.text,
      style: const TextStyle(
        fontFamily: 'Orbitron',
        fontSize: 14,
        color: Colors.white70,
        height: 1.5,
        letterSpacing: 0.6,
      ),
      textAlign: TextAlign.left,
    );
  }
}

// Blinking typing indicator row
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _blink;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _opacityAnim = CurvedAnimation(parent: _blink, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnim,
      child: Row(
        children: const [
          SizedBox(width: 4),
          Text(
            'AURORA is typing…',
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 11,
              color: Color(0xFF00E0FF),
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

// QA Checklist
// - No text overflows at 320dp width
// - Buttons ≥ 56dp high
// - All scrollables auto-scroll when dynamic content grows (MissionBrief)
// - Overlay on GameScreen never sits behind stats or HUD
// - Back buttons always visible and consistent style
// - Portrait only verified
