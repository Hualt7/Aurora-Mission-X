import 'package:flutter/material.dart';
import '../widgets/aurora_title.dart';
import '../widgets/aurora_button.dart';

class TrainingSelectScreen extends StatefulWidget {
  const TrainingSelectScreen({super.key});

  @override
  State<TrainingSelectScreen> createState() => _TrainingSelectScreenState();
}

class _TrainingSelectScreenState extends State<TrainingSelectScreen> {
  final List<Map<String, dynamic>> _missions = [
    {
      'stage': 1,
      'title': 'Basic Descent',
      'description': 'Learn to control thrust and slow your fall',
      'difficulty': 1,
    },
    {
      'stage': 2,
      'title': 'Rotation Control',
      'description': 'Keep the lander upright while descending',
      'difficulty': 1,
    },
    {
      'stage': 3,
      'title': 'Precision Pad Landing',
      'description': 'Touch down on the target zone',
      'difficulty': 2,
    },
    {
      'stage': 4,
      'title': 'Low Fuel Survival',
      'description': 'Land with limited fuel',
      'difficulty': 2,
    },
    {
      'stage': 5,
      'title': 'Hazard Dodge',
      'description': 'Avoid rocks and debris while landing',
      'difficulty': 3,
    },
    {
      'stage': 6,
      'title': 'Wind Drift Compensation',
      'description': 'Fight side push to stay on target',
      'difficulty': 3,
    },
    {
      'stage': 7,
      'title': 'Night Landing',
      'description': 'Land in low visibility',
      'difficulty': 3,
    },
  ];

  String _getDifficultyDots(int difficulty) {
    return '●' * difficulty + '○' * (3 - difficulty);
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
              // Header with back button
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

              // Title and subtitle
              const AuroraTitle(
                text: 'Training Program',
                fontSize: 28,
              ),
              const SizedBox(height: 8),
              const Text(
                'Complete each stage to unlock AI Challenge Mode',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 12,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 24),

              // Mission cards list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _missions.length,
                  itemBuilder: (context, index) {
                    final mission = _missions[index];
                    return _MissionCard(
                      stage: mission['stage'] as int,
                      title: mission['title'] as String,
                      description: mission['description'] as String,
                      difficulty: mission['difficulty'] as int,
                      difficultyDots: _getDifficultyDots(
                        mission['difficulty'] as int,
                      ),
                      onStart: () {
                        Navigator.pushNamed(context, '/game');
                      },
                    );
                  },
                ),
              ),

              // Footer
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // cannot be const because of .withOpacity()
                    Text(
                      'Created by Team AURORA UAE (Husain & Hoor)',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.4),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),

                    // also cannot use white40, we fake it with opacity
                    Text(
                      'Powered by Flutter + Flame',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.4),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissionCard extends StatefulWidget {
  final int stage;
  final String title;
  final String description;
  final int difficulty;
  final String difficultyDots;
  final VoidCallback onStart;

  const _MissionCard({
    required this.stage,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.difficultyDots,
    required this.onStart,
  });

  @override
  State<_MissionCard> createState() => _MissionCardState();
}

class _MissionCardState extends State<_MissionCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        final glowOpacity = _isHovered ? _glowAnimation.value : 0.3;

        return GestureDetector(
          onTapDown: (_) => setState(() => _isHovered = true),
          onTapUp: (_) => setState(() => _isHovered = false),
          onTapCancel: () => setState(() => _isHovered = false),
          child: Container(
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
                  color: const Color(0xFF00E0FF).withOpacity(glowOpacity),
                  blurRadius: _isHovered ? 16 : 8,
                  spreadRadius: _isHovered ? 2 : 0,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stage + title row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Stage ',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 12,
                            color: Colors.white60,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          '${widget.stage}',
                          style: const TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 12,
                            color: Colors.white60,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 18,
                            color: Color(0xFF00E0FF),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      widget.difficultyDots,
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 14,
                        color: Color(0xFF00E0FF),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Description
                Text(
                  widget.description,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 13,
                    color: Colors.white70,
                    letterSpacing: 0.5,
                  ),
                ),

                const SizedBox(height: 12),

                // START button
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: widget.onStart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x2200E0FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF00E0FF).withOpacity(0.6),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00E0FF).withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const Text(
                        'START',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 14,
                          color: Color(0xFF00E0FF),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
