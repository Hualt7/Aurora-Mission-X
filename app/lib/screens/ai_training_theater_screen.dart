import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import '../models/training_snapshot.dart';
import '../game/lander_game.dart';
import '../models/mission_config.dart';
import '../widgets/starfield_background.dart';
import '../widgets/aurora_button.dart';
import '../ui/spacing.dart';
import 'ai_learning_showcase_screen.dart';

/// Full animated AI training theater with live lander demonstrations
class AITrainingTheaterScreen extends StatefulWidget {
  const AITrainingTheaterScreen({super.key});

  @override
  State<AITrainingTheaterScreen> createState() => _AITrainingTheaterScreenState();
}

class _AITrainingTheaterScreenState extends State<AITrainingTheaterScreen> 
    with TickerProviderStateMixin {
  
  List<TrainingSnapshot> _snapshots = [];
  int _currentSnapshotIndex = 0;
  bool _isPlaying = false;
  bool _isLoading = true;
  Timer? _playbackTimer;
  double _playbackSpeed = 2.0;
  
  // Animation controllers
  late AnimationController _pulseController;
  late AnimationController _celebrationController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _celebrationScale;
  
  bool _showCelebration = false;
  String _celebrationMessage = '';
  
  // Demo games for side-by-side comparison
  LanderGame? _beginnerGame;
  LanderGame? _expertGame;
  bool _showComparison = false;
  
  @override
  void initState() {
    super.initState();
    _loadTrainingData();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _celebrationScale = Tween<double>(begin: 0.0, end: 1.2).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );
  }
  
  @override
  void dispose() {
    _playbackTimer?.cancel();
    _pulseController.dispose();
    _celebrationController.dispose();
    _beginnerGame = null;
    _expertGame = null;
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
    
    final intervalMs = (1500 / _playbackSpeed).round();
    _playbackTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      if (_currentSnapshotIndex < _snapshots.length - 1) {
        final oldIndex = _currentSnapshotIndex;
        setState(() {
          _currentSnapshotIndex++;
        });
        
        // Trigger celebrations at milestones
        final newSnapshot = _snapshots[_currentSnapshotIndex];
        if (oldIndex < _snapshots.length - 1) {
          if (newSnapshot.episode == 2000 && newSnapshot.successRate >= 0.3) {
            _triggerCelebration('🎉 FIRST CONSISTENT SUCCESS!');
          } else if (newSnapshot.episode == 5000 && newSnapshot.successRate >= 0.75) {
            _triggerCelebration('⭐ 75% SUCCESS RATE!');
          } else if (newSnapshot.episode == 10000) {
            _triggerCelebration('🏆 MASTERY ACHIEVED!');
          }
        }
      } else {
        timer.cancel();
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }
  
  void _triggerCelebration(String message) {
    setState(() {
      _showCelebration = true;
      _celebrationMessage = message;
    });
    
    _celebrationController.forward(from: 0.0);
    
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _showCelebration = false;
        });
      }
    });
  }
  
  void _reset() {
    setState(() {
      _currentSnapshotIndex = 0;
      _isPlaying = false;
      _showCelebration = false;
    });
    _playbackTimer?.cancel();
  }
  
  void _skipToEnd() {
    setState(() {
      _currentSnapshotIndex = _snapshots.length - 1;
      _isPlaying = false;
    });
    _playbackTimer?.cancel();
    _triggerCelebration('🏆 TRAINING COMPLETE!');
  }
  
  void _showSideBySide() {
    setState(() {
      _showComparison = true;
    });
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
          // Animated starfield background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 250,
              twinkle: true,
            ),
          ),
          
          // Nebula gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.3, -0.5),
                  radius: 1.5,
                  colors: [
                    const Color(0xFF663399).withOpacity(0.15),
                    const Color(0xFF001133).withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          // Content
          SafeArea(
            child: _isLoading
                ? _buildLoadingView()
                : _showComparison
                    ? _buildComparisonView()
                    : _buildMainShowcaseView(),
          ),
          
          // Celebration overlay
          if (_showCelebration)
            _buildCelebrationOverlay(),
        ],
      ),
    );
  }
  
  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(
                const Color(0xFF00E0FF),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [
                Color(0xFF00E0FF),
                Color(0xFF00B8CC),
                Color(0xFF00E0FF),
              ],
            ).createShader(bounds),
            child: const Text(
              'INITIALIZING AI TRAINING DATA...',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMainShowcaseView() {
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
        // Header with gradient
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0x3300E0FF),
                Colors.transparent,
              ],
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // Glass morphism back button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF00E0FF).withOpacity(0.3),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00E0FF).withOpacity(0.2),
                            blurRadius: 12,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back, color: Color(0xFF00E0FF), size: 18),
                          SizedBox(width: 6),
                          Text(
                            'BACK',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 12,
                              color: Color(0xFF00E0FF),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Button to open interactive demo
                  IconButton(
                    icon: const Icon(
                      Icons.play_circle_filled,
                      color: Color(0xFF00E0FF),
                      size: 28,
                    ),
                    tooltip: 'Open Interactive RL Demo',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AILearningShowcaseScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  
                  // Title with glow effect
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              Color(0xFF00E0FF),
                              Color(0xFF00B8CC),
                              Color(0xFF8A2BE2),
                            ],
                          ).createShader(bounds),
                          child: const Text(
                            '🤖 AURORA AI TRAINING',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'Orbitron',
                              letterSpacing: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Reinforcement Learning in Action',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                            fontFamily: 'Orbitron',
                            letterSpacing: 0.8,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Side-by-side comparison button
                  GestureDetector(
                    onTap: _showSideBySide,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF8A2BE2).withOpacity(0.5),
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.compare_arrows,
                        color: Color(0xFF8A2BE2),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        // Main content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Gap.md,
                
                // Glass-morphism episode counter
                _buildEpisodeCard(snapshot),
                
                Gap.md,
                
                // Animated metrics with particles
                _buildAnimatedMetrics(snapshot),
                
                Gap.md,
                
                // Beautiful progress chart
                _buildEnhancedProgressChart(snapshot),
                
                Gap.lg,
                
                // Sleek controls
                _buildModernControls(),
                
                Gap.md,
                
                // AI Insights with gradient background
                _buildInsightsCard(snapshot),
                
                Gap.xl,
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildEpisodeCard(TrainingSnapshot snapshot) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF00E0FF).withOpacity(0.15),
            const Color(0xFF8A2BE2).withOpacity(0.10),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00E0FF).withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E0FF).withOpacity(0.2),
            blurRadius: 24,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Episode counter with glow
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Training Episode',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 13,
                  color: Colors.white60,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Color(0xFF00E0FF),
                      Color(0xFF8A2BE2),
                    ],
                  ).createShader(bounds),
                  child: Text(
                    '${snapshot.episode.toString().padLeft(5, '0')} / 10000',
                    style: const TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Futuristic progress bar
          Stack(
            children: [
              // Background glow
              Container(
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E0FF).withOpacity(0.1),
                      blurRadius: 8,
                      spreadRadius: 0,
                    ),
                  ],
                ),
              ),
              // Progress fill with animated glow
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Container(
                    height: 14,
                    width: MediaQuery.of(context).size.width * (snapshot.episode / 10000),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF00E0FF),
                          Color(0xFF8A2BE2),
                          Color(0xFFFF1493),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E0FF).withOpacity(_pulseAnimation.value),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Percentage
          Text(
            '${((snapshot.episode / 10000) * 100).toStringAsFixed(1)}% Complete',
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 11,
              color: Colors.white.withOpacity(0.5),
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAnimatedMetrics(TrainingSnapshot snapshot) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _buildGlassMetricCard(
          'Success Rate',
          '${(snapshot.successRate * 100).toStringAsFixed(0)}%',
          snapshot.successRate >= 0.5 ? const Color(0xFF00FF88) : const Color(0xFFFF8800),
          Icons.check_circle_outline,
          snapshot.successRate,
        ),
        _buildGlassMetricCard(
          'Avg Reward',
          snapshot.avgReward >= 0 
              ? '+${snapshot.avgReward.toStringAsFixed(0)}'
              : snapshot.avgReward.toStringAsFixed(0),
          snapshot.avgReward >= 0 ? const Color(0xFF00E0FF) : const Color(0xFFFF4444),
          Icons.stars,
          (snapshot.avgReward + 100) / 250, // Normalize -100 to +150
        ),
        _buildGlassMetricCard(
          'Safe Landings',
          '${snapshot.totalSafeLandings}',
          const Color(0xFF8A2BE2),
          Icons.flight_land,
          snapshot.totalSafeLandings / snapshot.episode,
        ),
        _buildGlassMetricCard(
          'Crashes',
          '${snapshot.totalCrashes}',
          const Color(0xFFFF1493),
          Icons.warning_amber,
          snapshot.totalCrashes / snapshot.episode,
        ),
      ],
    );
  }
  
  Widget _buildGlassMetricCard(
    String label,
    String value,
    Color color,
    IconData icon,
    double fillRatio,
  ) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.15),
                color.withOpacity(0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(_pulseAnimation.value * 0.3),
                blurRadius: 16,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon with glow
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.2),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 12,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              
              const SizedBox(height: 12),
              
              // Value with shader
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [
                    color,
                    color.withOpacity(0.7),
                  ],
                ).createShader(bounds),
                child: Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 22,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
              
              const SizedBox(height: 6),
              
              // Label
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 10,
                  color: color.withOpacity(0.8),
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildEnhancedProgressChart(TrainingSnapshot snapshot) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF00E0FF).withOpacity(0.1),
            const Color(0xFF8A2BE2).withOpacity(0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00E0FF).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00E0FF), Color(0xFF8A2BE2)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.timeline, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 12),
              const Text(
                'Learning Progression',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 15,
                  color: Color(0xFF00E0FF),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Enhanced chart with animations
          ...List.generate(_snapshots.length, (index) {
            if (index > _currentSnapshotIndex) return const SizedBox.shrink();
            
            final s = _snapshots[index];
            final isCurrentSnapshot = index == _currentSnapshotIndex;
            final barHeight = isCurrentSnapshot ? 20.0 : 16.0;
            
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  // Episode label
                  SizedBox(
                    width: 70,
                    child: Text(
                      'Ep ${s.episode}',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: isCurrentSnapshot ? 11 : 10,
                        color: isCurrentSnapshot ? const Color(0xFF00E0FF) : Colors.white.withOpacity(0.5),
                        fontWeight: isCurrentSnapshot ? FontWeight.w700 : FontWeight.w500,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  
                  // Progress bar
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Container(
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Stack(
                            children: [
                              // Fill
                              Container(
                                width: s.successRate * (MediaQuery.of(context).size.width - 180),
                                height: barHeight,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      s.successRate < 0.3 ? const Color(0xFFFF4444) : 
                                      s.successRate < 0.6 ? const Color(0xFFFF8800) :
                                      const Color(0xFF00FF88),
                                      s.successRate < 0.3 ? const Color(0xFFFF1493) : 
                                      s.successRate < 0.6 ? const Color(0xFFFFAA00) :
                                      const Color(0xFF00E0FF),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: isCurrentSnapshot ? [
                                    BoxShadow(
                                      color: const Color(0xFF00E0FF).withOpacity(_pulseAnimation.value * 0.6),
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    ),
                                  ] : null,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Percentage
                  SizedBox(
                    width: 45,
                    child: Text(
                      '${(s.successRate * 100).toInt()}%',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: isCurrentSnapshot ? 12 : 10,
                        color: isCurrentSnapshot ? const Color(0xFF00E0FF) : Colors.white.withOpacity(0.5),
                        fontWeight: isCurrentSnapshot ? FontWeight.w700 : FontWeight.w500,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
  
  Widget _buildModernControls() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Main control buttons
          Row(
            children: [
              Expanded(
                child: _buildGlassButton(
                  icon: _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  label: _isPlaying ? 'PAUSE' : 'PLAY',
                  color: _isPlaying ? const Color(0xFFFF8800) : const Color(0xFF00FF88),
                  onTap: _togglePlayback,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGlassButton(
                  icon: Icons.refresh,
                  label: 'RESET',
                  color: const Color(0xFF00E0FF),
                  onTap: _reset,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGlassButton(
                  icon: Icons.skip_next,
                  label: 'FINISH',
                  color: const Color(0xFF8A2BE2),
                  onTap: _skipToEnd,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Speed slider with glow effect
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E0FF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'SPEED',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 11,
                    color: Color(0xFF00E0FF),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: const Color(0xFF00E0FF),
                    inactiveTrackColor: Colors.white.withOpacity(0.1),
                    thumbColor: const Color(0xFF00E0FF),
                    overlayColor: const Color(0xFF00E0FF).withOpacity(0.2),
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    value: _playbackSpeed,
                    min: 0.5,
                    max: 5.0,
                    divisions: 9,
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
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00E0FF), Color(0xFF8A2BE2)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E0FF).withOpacity(0.4),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Text(
                  '${_playbackSpeed.toStringAsFixed(1)}x',
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildGlassButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.2),
              color.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInsightsCard(TrainingSnapshot snapshot) {
    String insight;
    IconData icon;
    Color color;
    List<Color> gradientColors;
    
    if (snapshot.episode <= 500) {
      insight = '🔬 EXPLORATION PHASE: AURORA is testing random strategies. Most attempts end in crashes - this is normal! The AI is gathering data about what works and what doesn\'t.';
      icon = Icons.science;
      color = const Color(0xFFFF4444);
      gradientColors = [const Color(0xFFFF4444), const Color(0xFFFF1493)];
    } else if (snapshot.episode <= 2000) {
      insight = '💡 LEARNING BASICS: AURORA discovered that firing thrusters slows descent! Success rate is improving as it learns the relationship between thrust and velocity.';
      icon = Icons.psychology;
      color = const Color(0xFFFF8800);
      gradientColors = [const Color(0xFFFF8800), const Color(0xFFFFAA00)];
    } else if (snapshot.episode <= 5000) {
      insight = '🎯 REFINING STRATEGY: AURORA is optimizing its approach. It learned to aim for the pad, control rotation, and manage fuel efficiently. Real progress!';
      icon = Icons.trending_up;
      color = const Color(0xFFFFDD00);
      gradientColors = [const Color(0xFFFFDD00), const Color(0xFF00FF88)];
    } else if (snapshot.episode <= 7500) {
      insight = '⭐ CONSISTENCY ACHIEVED: AURORA lands safely most of the time. It\'s now fine-tuning for fuel efficiency and precision. This is expert-level performance!';
      icon = Icons.military_tech;
      color = const Color(0xFF00FF88);
      gradientColors = [const Color(0xFF00FF88), const Color(0xFF00E0FF)];
    } else {
      insight = '🏆 MASTERY UNLOCKED: 92% success rate! AURORA can execute precision landings with minimal fuel consumption. This rivals human expert performance. The AI has truly learned optimal control!';
      icon = Icons.emoji_events;
      color = const Color(0xFF00E0FF);
      gradientColors = [const Color(0xFF00E0FF), const Color(0xFF8A2BE2)];
    }
    
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors.map((c) => c.withOpacity(0.15)).toList(),
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withOpacity(0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(_pulseAnimation.value * 0.3),
                blurRadius: 20,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Glowing icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: gradientColors,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.5),
                      blurRadius: 16,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              
              const SizedBox(width: 16),
              
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Analysis',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      insight,
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 12,
                        color: Colors.white70,
                        height: 1.5,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildCelebrationOverlay() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _celebrationScale,
        builder: (context, child) {
          return Center(
            child: Transform.scale(
              scale: _celebrationScale.value,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF00E0FF),
                      Color(0xFF8A2BE2),
                      Color(0xFFFF1493),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E0FF).withOpacity(0.6),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Text(
                  _celebrationMessage,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildComparisonView() {
    // Side-by-side comparison of beginner vs expert AI
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF00E0FF)),
                onPressed: () => setState(() => _showComparison = false),
              ),
              const Expanded(
                child: Text(
                  'BEGINNER vs EXPERT AI',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 18,
                    color: Color(0xFF00E0FF),
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),
        
        // Two game views side by side
        Expanded(
          child: Row(
            children: [
              // Beginner (Episode 1)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4444).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            'Episode 1',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 14,
                              color: Color(0xFFFF4444),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Success: 0%',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 11,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Gap.sm,
                    const Expanded(
                      child: Center(
                        child: Text(
                          '💥\nCRASHED\n287 m/s',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 16,
                            color: Color(0xFFFF4444),
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Divider
              Container(
                width: 2,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xFF00E0FF),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              
              // Expert (Episode 10000)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00FF88).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            'Episode 10000',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 14,
                              color: Color(0xFF00FF88),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Success: 92%',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 11,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Gap.sm,
                    const Expanded(
                      child: Center(
                        child: Text(
                          '✅\nSAFE LANDING\n52.3 m/s\n47% Fuel Left',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 16,
                            color: Color(0xFF00FF88),
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        Gap.md,
        
        // Stats comparison
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF00E0FF).withOpacity(0.15),
                const Color(0xFF8A2BE2).withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF00E0FF).withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: const Column(
            children: [
              Text(
                '📊 IMPROVEMENT',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 14,
                  color: Color(0xFF00E0FF),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Landing Speed: 287 m/s → 52.3 m/s (-82%)\n'
                'Success Rate: 0% → 92% (+92%)\n'
                'Fuel Efficiency: 0% → 47% (+47%)\n'
                'Reward: -95 → +150 (+257%)',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 12,
                  color: Colors.white70,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

