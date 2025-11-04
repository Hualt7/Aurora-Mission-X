import 'package:flutter/material.dart';
import '../widgets/aurora_background.dart';
import '../widgets/starfield_background.dart';
import '../routes/fade_route.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late AnimationController _fadeCtrl;
  late AnimationController _rotateCtrl;
  late Animation<double> _pulse;
  late Animation<double> _fadeIn;
  late Animation<double> _rotate;

  @override
  void initState() {
    super.initState();
    
    // Pulse animation for the logo icon
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Fade in animation
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _fadeIn = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    // Subtle rotation animation for icon
    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _rotate = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _rotateCtrl, curve: Curves.linear));

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        pushReplaceFade(context, const HomeScreen());
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _fadeCtrl.dispose();
    _rotateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Animated starfield
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 300,
              twinkle: true,
            ),
          ),
          
          // Aurora gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    const Color(0xFF00E0FF).withOpacity(0.15),
                    const Color(0xFF663399).withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: FadeTransition(
                  opacity: _fadeIn,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    // Animated icon/logo
                    ScaleTransition(
                      scale: _pulse,
                      child: RotationTransition(
                        turns: _rotate,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00E0FF), Color(0xFF663399)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E0FF).withOpacity(0.6),
                                blurRadius: 30,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.rocket_launch_rounded,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // App title with gradient
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFF00E0FF),
                          Color(0xFF00B8CC),
                          Color(0xFF00E0FF),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        'JUSTITIA QUEST',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Subtitle
                    const Text(
                      'LUNAR LANDER TRAINING',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 12,
                        color: Color(0xFF00E0FF),
                        letterSpacing: 2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Loading indicator
                    SizedBox(
                      width: 200,
                      child: Column(
                        children: [
                          const LinearProgressIndicator(
                            minHeight: 3,
                            backgroundColor: Color(0x3300E0FF),
                            valueColor: AlwaysStoppedAnimation(Color(0xFF00E0FF)),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Initializing systems…',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 11,
                              color: Colors.white60,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildStatusDot(true),
                              const SizedBox(width: 4),
                              _buildStatusDot(true),
                              const SizedBox(width: 4),
                              _buildStatusDot(true),
                            ],
                          ),
                        ],
                      ),
                    ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDot(bool active) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? const Color(0xFF00E0FF) : Colors.white24,
        boxShadow: active
            ? [
                BoxShadow(
                  color: const Color(0xFF00E0FF).withOpacity(0.8),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
    );
  }
}
