import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/aurora_title.dart';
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
    "AURORA: Welcome, trainee. You are now part of the UAE Deep Space Program.",
    "AURORA: Your mission is to prove you can land a research craft safely on unstable terrain.",
    "AURORA: You will train in controlled stages. Thrust control. Rotation. Precision landing. Hazard avoidance.",
    "AURORA: Crashing is allowed in training. Crashing in reality is not.",
    "AURORA: Every burn uses fuel. Every mistake teaches.",
    "AURORA: Complete all stages and you'll face our autonomous lander in a live challenge.",
  ];

  // Typing / sequencing state
  bool _isTyping = false;
  bool _finishedBriefing = false;
  int _currentScriptIndex = 0;

  // user input state (for fake Q&A after briefing)
  final TextEditingController _inputController = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _playBriefingSequence();
  }

  @override
  void dispose() {
    _inputController.dispose();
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
          text: line.replaceFirst("AURORA:", "").trim(),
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

  Future<void> _handleSend() async {
    if (_sending) return;
    if (_inputController.text.trim().isEmpty) return;

    final userMsg = _inputController.text.trim();
    _inputController.clear();

    // Add the user's question to the chat log
    setState(() {
      _messages.add(
        _ChatEntry(
          speaker: "YOU",
          text: userMsg,
          fromAurora: false,
        ),
      );
    });

    // Auto-scroll after user message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    // If briefing not finished yet: respond with "wait"
    if (!_finishedBriefing) {
      setState(() {
        _messages.add(
          _ChatEntry(
            speaker: "AURORA",
            text: "Training calibration in progress. Stand by until briefing completes.",
            fromAurora: true,
          ),
        );
      });
      
      // Auto-scroll after AURORA wait message
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_chatScrollController.hasClients) {
          _chatScrollController.animateTo(
            _chatScrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
      return;
    }

    // After briefing is finished: generate a canned assistant response.
    // (Later we can replace this with real model output.)
    setState(() {
      _isTyping = true;
      _sending = true;
    });

    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;
    setState(() {
      _messages.add(
        _ChatEntry(
          speaker: "AURORA",
          text: _generateAuroraReply(userMsg),
          fromAurora: true,
        ),
      );
      _isTyping = false;
      _sending = false;
    });

    // Auto-scroll after AURORA reply
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _generateAuroraReply(String question) {
    // simple heuristic / canned answers
    final q = question.toLowerCase();

    if (q.contains("fuel")) {
      return "Fuel is life support for descent. Use short burns to slow down, not full throttle. Your score improves if you land with fuel left.";
    }
    if (q.contains("crash") || q.contains("crashing")) {
      return "If you hit above safe speed, structure fails. Practice controlled vertical speed under 140 and keep your angle stable before touchdown.";
    }
    if (q.contains("win") || q.contains("beat") || q.contains("ai")) {
      return "To outperform the autonomous lander, you must land faster AND safer. Speed without control is failure. Control without speed is delay.";
    }
    if (q.contains("how") && q.contains("land")) {
      return "Rotate until thrust is pushing mostly upward, then burn to cancel vertical speed before touchdown. Gentle at the end.";
    }

    // default reply
    return "Stay focused on stable descent, fuel discipline, and pad accuracy. You're being evaluated on safety, not aggression.";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
              final h = constraints.maxHeight;
              final isShort = h < 700;

              // dynamic sizing
              final titleSize = isShort ? 22.0 : 28.0;
              final subFont = isShort ? 10.0 : 12.0;
              final bottomButtonVPad = isShort ? 12.0 : 16.0;
              final bottomButtonFont = isShort ? 14.0 : 16.0;
              final sidePadding = isShort ? 16.0 : 24.0;

              // ---- TOP PART (scrollable on short screens) ----
              final topSection = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // HEADER BAR
                  Padding(
                    padding: EdgeInsets.all(isShort ? 12.0 : 16.0),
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

                  // TITLE + SUBTITLE
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: sidePadding),
                    child: Column(
                      children: [
                        AuroraTitle(
                          text: 'Mission Briefing',
                          fontSize: titleSize,
                        ),
                        const SizedBox(height: 8),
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
                  SizedBox(height: isShort ? 12 : 16),

                  // CHAT WINDOW
                  Container(
                    height: isShort ? 260 : 320,
                    margin: EdgeInsets.symmetric(horizontal: sidePadding),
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
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ListView(
                      controller: _chatScrollController,
                      shrinkWrap: true,
                      children: [
                        for (final entry in _messages)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _ChatBubble(entry: entry),
                          ),
                        if (_isTyping) const _TypingIndicator(),
                      ],
                    ),
                  ),
                ],
              );

              // ---- INPUT + CTA SECTION (always pinned at bottom, safe w/ keyboard) ----
              final bottomSection = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // INPUT BAR
                  Container(
                    margin: EdgeInsets.fromLTRB(
                      sidePadding,
                      isShort ? 8 : 12,
                      sidePadding,
                      isShort ? 8 : 12,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x2200E0FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF00E0FF).withOpacity(0.6),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E0FF).withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: isShort ? 11 : 12,
                              color: Colors.white,
                              letterSpacing: 0.8,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Ask AURORA a question…',
                              hintStyle: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: isShort ? 11 : 12,
                                color: Colors.white.withOpacity(0.4),
                                letterSpacing: 0.8,
                              ),
                            ),
                            cursorColor: const Color(0xFF00E0FF),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: _sending ? null : _handleSend,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isShort ? 12 : 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF00E0FF),
                                  Color(0xFF00B8CC),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00E0FF).withOpacity(0.6),
                                  blurRadius: 12,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Text(
                              _sending ? '...' : 'SEND',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: isShort ? 10 : 12,
                                color: const Color(0xFF0A0F1A),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // BEGIN TRAINING
                  AnimatedOpacity(
                    opacity: _finishedBriefing ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: IgnorePointer(
                      ignoring: !_finishedBriefing,
                      child: GestureDetector(
                        onTap: () {
                          AuroraNav.pushFade(
                            context: context,
                            page: const TrainingSelectScreen(),
                          );
                        },
                        child: Container(
                          margin: EdgeInsets.fromLTRB(
                            sidePadding,
                            0,
                            sidePadding,
                            isShort ? 16 : 24,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: bottomButtonVPad,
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
                              'BEGIN TRAINING',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: bottomButtonFont,
                                color: const Color(0xFF0A0F1A),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );

              // Now assemble whole screen:
              // Short screens: top scrolls, bottom stays pinned + moves with keyboard.
              // Tall screens: no scroll wrapper needed.
              if (isShort) {
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: topSection,
                      ),
                    ),
                    bottomSection,
                  ],
                );
              } else {
                return Column(
                  children: [
                    Expanded(child: topSection),
                    bottomSection,
                  ],
                );
              }
            },
          ),
        ),
      ),
    );
  }
}

// A single chat entry in the log
class _ChatEntry {
  final String speaker;    // "AURORA" or "YOU"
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
    final isAurora = entry.fromAurora;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Speaker badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          margin: const EdgeInsets.only(right: 8, top: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isAurora
                  ? const Color(0xFF00E0FF)
                  : Colors.white.withOpacity(0.4),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isAurora
                        ? const Color(0xFF00E0FF)
                        : Colors.white70)
                    .withOpacity(0.4),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Text(
            entry.speaker,
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 10,
              color: isAurora
                  ? const Color(0xFF00E0FF)
                  : Colors.white70,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),

        // Message text
        Expanded(
          child: Text(
            entry.text,
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 13,
              color: Colors.white70,
              height: 1.4,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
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

    _opacityAnim = CurvedAnimation(
      parent: _blink,
      curve: Curves.easeInOut,
    );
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
            'AURORA is preparing…',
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
