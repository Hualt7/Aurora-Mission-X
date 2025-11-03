import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Button with particle burst effect on tap
class ParticleButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool filled;
  final List<Color>? gradientColors;
  
  const ParticleButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.filled = false,
    this.gradientColors,
  });

  @override
  State<ParticleButton> createState() => _ParticleButtonState();
}

class _ParticleButtonState extends State<ParticleButton> 
    with SingleTickerProviderStateMixin {
  
  final List<_Particle> _particles = [];
  late AnimationController _particleController;
  bool _isPressed = false;
  
  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _particleController.addListener(() {
      setState(() {
        for (var particle in _particles) {
          particle.update();
        }
        _particles.removeWhere((p) => p.isDead);
      });
    });
  }
  
  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }
  
  void _spawnParticles(Offset position) {
    final colors = widget.gradientColors ?? [
      const Color(0xFF00E0FF),
      const Color(0xFF8A2BE2),
    ];
    
    final random = math.Random();
    for (int i = 0; i < 12; i++) {
      final angle = (i / 12) * 2 * math.pi;
      _particles.add(_Particle(
        x: position.dx,
        y: position.dy,
        vx: math.cos(angle) * (50 + random.nextDouble() * 30),
        vy: math.sin(angle) * (50 + random.nextDouble() * 30),
        color: colors[random.nextInt(colors.length)],
        size: 3 + random.nextDouble() * 4,
      ));
    }
    
    _particleController.forward(from: 0);
  }
  
  @override
  Widget build(BuildContext context) {
    final colors = widget.gradientColors ?? [
      const Color(0xFF00E0FF),
      const Color(0xFF8A2BE2),
    ];
    
    return GestureDetector(
      onTapDown: (details) {
        setState(() => _isPressed = true);
        HapticFeedback.lightImpact();
      },
      onTapUp: (details) {
        setState(() => _isPressed = false);
        HapticFeedback.mediumImpact();
        
        // Spawn particles at tap location
        final RenderBox box = context.findRenderObject() as RenderBox;
        final localPosition = box.globalToLocal(details.globalPosition);
        _spawnParticles(localPosition);
        
        widget.onTap();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
      },
      child: CustomPaint(
        painter: _ParticlePainter(_particles),
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeInOut,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            decoration: BoxDecoration(
              gradient: widget.filled
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: colors,
                    )
                  : null,
              color: widget.filled 
                  ? null 
                  : Colors.white.withOpacity(_isPressed ? 0.12 : 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                width: widget.filled ? 0 : 1.5,
                color: colors[0].withOpacity(_isPressed ? 0.8 : 0.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: colors[0].withOpacity(_isPressed ? 0.5 : 0.3),
                  blurRadius: _isPressed ? 28 : 18,
                  spreadRadius: _isPressed ? 3 : 0,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    color: widget.filled ? Colors.white : colors[0],
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 14,
                    color: widget.filled ? Colors.white : colors[0],
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Particle {
  double x, y, vx, vy;
  final Color color;
  final double size;
  double life = 1.0;
  bool isDead = false;
  
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
  });
  
  void update() {
    x += vx * 0.016; // ~60fps
    y += vy * 0.016;
    vy += 120 * 0.016; // gravity
    life -= 0.016 / 0.6; // fade over 600ms
    
    if (life <= 0) {
      isDead = true;
    }
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  
  _ParticlePainter(this.particles);
  
  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final paint = Paint()
        ..color = particle.color.withOpacity(particle.life)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(particle.x, particle.y),
        particle.size * particle.life,
        paint,
      );
    }
  }
  
  @override
  bool shouldRepaint(_ParticlePainter oldDelegate) => true;
}

