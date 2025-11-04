import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/training_snapshot.dart';
import '../widgets/starfield_background.dart';
import '../widgets/aurora_button.dart';
import '../ui/spacing.dart';
import 'rl_demo_screen.dart';

class AILearningShowcaseScreen extends StatefulWidget {
  const AILearningShowcaseScreen({super.key});

  @override
  State<AILearningShowcaseScreen> createState() => _AILearningShowcaseScreenState();
}

class _AILearningShowcaseScreenState extends State<AILearningShowcaseScreen> 
    with SingleTickerProviderStateMixin {
  
  List<TrainingSnapshot> _snapshots = [];
  int _currentSnapshotIndex = 0;
  bool _isPlaying = false;
  bool _isLoading = true;
  Timer? _playbackTimer;
  double _playbackSpeed = 1.0;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  @override
  void initState() {
    super.initState();
    _loadTrainingData();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }
  
  @override
  void dispose() {
    _playbackTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }
  
  Future<void> _loadTrainingData() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/training_data.json');
      final List<dynamic> jsonData = jsonDecode(jsonString);
      
      setState(() {
        _snapshots = jsonData.map((json) => TrainingSnapshot.fromJson(json)).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading training data: $e');
      setState(() => _isLoading = false);
    }
  }
  
  void _togglePlayback() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    
    if (_isPlaying) {
      _startPlayback();
    } else {
      _playbackTimer?.cancel();
    }
  }
  
  void _startPlayback() {
    _playbackTimer?.cancel();
    
    final intervalMs = (1000 / _playbackSpeed).round();
    _playbackTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      if (_currentSnapshotIndex < _snapshots.length - 1) {
        setState(() {
          _currentSnapshotIndex++;
        });
      } else {
        timer.cancel();
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }
  
  void _reset() {
    setState(() {
      _currentSnapshotIndex = 0;
      _isPlaying = false;
    });
    _playbackTimer?.cancel();
  }
  
  void _skipToEnd() {
    setState(() {
      _currentSnapshotIndex = _snapshots.length - 1;
      _isPlaying = false;
    });
    _playbackTimer?.cancel();
  }
  
  TrainingSnapshot? get _currentSnapshot {
    if (_snapshots.isEmpty || _currentSnapshotIndex >= _snapshots.length) {
      return null;
    }
    return _snapshots[_currentSnapshotIndex];
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Starfield background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 200,
              twinkle: true,
            ),
          ),
          
          // Content
          SafeArea(
            child: _isLoading
                ? _buildLoadingView()
                : _buildShowcaseView(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLoadingView() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            color: Color(0xFF00E0FF),
          ),
          SizedBox(height: 16),
          Text(
            'Loading AI Training Data...',
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildShowcaseView() {
    final snapshot = _currentSnapshot;
    if (snapshot == null) {
      return const Center(
        child: Text(
          'No training data available',
          style: TextStyle(color: Colors.white),
        ),
      );
    }
    
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              AuroraButton(
                label: '← BACK',
                onTap: () => Navigator.pop(context),
                filled: false,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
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
                      child: const Text(
                        '🤖 AURORA AI TRAINING',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Orbitron',
                          letterSpacing: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Watch AI Learn from Scratch',
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                        fontFamily: 'Orbitron',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 60),
            ],
          ),
        ),
        
        Gap.sm,
        
        // Main content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  children: [
                // Episode info card
                _buildEpisodeCard(snapshot),
                
                Gap.md,
                
                // Metrics grid
                _buildMetricsGrid(snapshot),
                
                Gap.md,
                
                // Progress visualization
                _buildProgressVisualization(snapshot),
                
                Gap.md,
                
                // Control buttons
                _buildControls(),
                
                Gap.md,
                
                // Insights card
                _buildInsightsCard(snapshot),

                Gap.md,

                // Interactive RL demo (mobile)
                _buildInteractiveDemoCallout(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildEpisodeCard(TrainingSnapshot snapshot) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x1100E0FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00E0FF).withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E0FF).withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Episode',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              Text(
                '${snapshot.episode} / 10,000',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 24,
                  color: Color(0xFF00E0FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          Gap.sm,
          
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: snapshot.episode / 10000,
              minHeight: 12,
              backgroundColor: Colors.white10,
              valueColor: const AlwaysStoppedAnimation(Color(0xFF00E0FF)),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMetricsGrid(TrainingSnapshot snapshot) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildMetricCard(
          'Success Rate',
          '${(snapshot.successRate * 100).toStringAsFixed(0)}%',
          snapshot.successRate >= 0.5 ? Colors.green : Colors.orange,
          Icons.check_circle,
        ),
        _buildMetricCard(
          'Avg Reward',
          snapshot.avgReward >= 0 
              ? '+${snapshot.avgReward.toStringAsFixed(0)}'
              : snapshot.avgReward.toStringAsFixed(0),
          snapshot.avgReward >= 0 ? Colors.green : Colors.red,
          Icons.star,
        ),
        _buildMetricCard(
          'Safe Landings',
          '${snapshot.totalSafeLandings}',
          Colors.cyan,
          Icons.flight_land,
        ),
        _buildMetricCard(
          'Crashes',
          '${snapshot.totalCrashes}',
          Colors.red,
          Icons.warning,
        ),
      ],
    );
  }
  
  Widget _buildMetricCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 20,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 11,
              color: Colors.white60,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildProgressVisualization(TrainingSnapshot snapshot) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x1100E0FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00E0FF).withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double maxBarWidth = math.min(constraints.maxWidth - 120, 480);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Learning Progress',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 16,
                  color: Color(0xFF00E0FF),
                  fontWeight: FontWeight.w600,
                ),
              ),
              
              Gap.md,
              
              ...List.generate(_snapshots.length, (index) {
                if (index > _currentSnapshotIndex) return const SizedBox.shrink();
                final s = _snapshots[index];
                final isCurrentSnapshot = index == _currentSnapshotIndex;
                final barWidth = (s.successRate.clamp(0.0, 1.0)) * maxBarWidth;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          'Ep ${s.episode}',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 10,
                            color: isCurrentSnapshot ? const Color(0xFF00E0FF) : Colors.white60,
                            fontWeight: isCurrentSnapshot ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: isCurrentSnapshot ? 16 : 12,
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                return Container(
                                  height: isCurrentSnapshot ? 16 : 12,
                                  width: barWidth,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        s.successRate < 0.3 ? Colors.red : 
                                        s.successRate < 0.6 ? Colors.orange :
                                        Colors.green,
                                        s.successRate < 0.3 ? Colors.red.shade700 : 
                                        s.successRate < 0.6 ? Colors.orange.shade700 :
                                        Colors.green.shade700,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: isCurrentSnapshot ? [
                                      BoxShadow(
                                        color: const Color(0xFF00E0FF).withOpacity(_pulseAnimation.value),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ] : null,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '${(s.successRate * 100).toInt()}%',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 10,
                            color: isCurrentSnapshot ? const Color(0xFF00E0FF) : Colors.white60,
                            fontWeight: isCurrentSnapshot ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
  
  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x1100E0FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00E0FF).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildControlButton(
                icon: _isPlaying ? Icons.pause : Icons.play_arrow,
                label: _isPlaying ? 'Pause' : 'Play',
                color: _isPlaying ? Colors.orange : Colors.green,
                onTap: _togglePlayback,
              ),
              _buildControlButton(
                icon: Icons.refresh,
                label: 'Reset',
                color: Colors.cyan,
                onTap: _reset,
              ),
              _buildControlButton(
                icon: Icons.skip_next,
                label: 'Skip to End',
                color: Colors.purple,
                onTap: _skipToEnd,
              ),
            ],
          ),
          
          Gap.sm,
          
          // Speed control
          Row(
            children: [
              const Text(
                'Speed:',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
              Expanded(
                child: Slider(
                  value: _playbackSpeed,
                  min: 0.5,
                  max: 5.0,
                  divisions: 9,
                  activeColor: const Color(0xFF00E0FF),
                  inactiveColor: Colors.white10,
                  onChanged: (value) {
                    setState(() {
                      _playbackSpeed = value;
                    });
                    if (_isPlaying) {
                      _startPlayback();
                    }
                  },
                ),
              ),
              Text(
                '${_playbackSpeed.toStringAsFixed(1)}x',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 12,
                  color: Color(0xFF00E0FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: color,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveDemoCallout() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x1115C3F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00E0FF).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.play_circle_fill, color: Color(0xFF00E0FF), size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Open Interactive RL Demo',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ),
          AuroraButton(
            label: 'OPEN',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RlDemoScreen()),
              );
            },
            style: AuroraButtonStyle.filled,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            fontSize: 12,
          ),
        ],
      ),
    );
  }
  
  Widget _buildInsightsCard(TrainingSnapshot snapshot) {
    String insight;
    IconData icon;
    Color color;
    
    if (snapshot.episode <= 500) {
      insight = 'AURORA is just starting out - lots of crashes as it explores randomly!';
      icon = Icons.psychology;
      color = Colors.red;
    } else if (snapshot.episode <= 2000) {
      insight = 'Learning the basics! AURORA is figuring out how to slow down.';
      icon = Icons.lightbulb;
      color = Colors.orange;
    } else if (snapshot.episode <= 5000) {
      insight = 'Real progress! Success rate is improving with better control.';
      icon = Icons.trending_up;
      color = Colors.yellow;
    } else if (snapshot.episode <= 7500) {
      insight = 'Getting consistent! AURORA is landing safely most of the time.';
      icon = Icons.check_circle;
      color = Colors.lightGreen;
    } else {
      insight = 'Mastery achieved! AURORA can land precisely with fuel to spare.';
      icon = Icons.star;
      color = Colors.green;
    }
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Insight',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 13,
                    color: Colors.white70,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

