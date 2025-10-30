import 'package:flutter/material.dart';

class AuroraTitle extends StatefulWidget {
  final String text;
  final double fontSize;
  final TextAlign? textAlign;
  final EdgeInsets? padding;

  const AuroraTitle({
    super.key,
    required this.text,
    this.fontSize = 36,
    this.textAlign,
    this.padding,
  });

  @override
  State<AuroraTitle> createState() => _AuroraTitleState();
}

class _AuroraTitleState extends State<AuroraTitle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _animation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Padding(
          padding: widget.padding ?? EdgeInsets.zero,
          child: ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                colors: const [
                  Color(0xFF00E0FF), // cyan
                  Color(0xFF0099FF), // blue
                  Color(0xFFAA55FF), // purple
                  Color(0xFF00E0FF), // back to cyan
                ],
                stops: [
                  0.0,
                  0.3 + (_animation.value * 0.16),
                  0.6 + (_animation.value * 0.16),
                  1.0,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds);
            },
            child: Text(
              widget.text,
              textAlign: widget.textAlign ?? TextAlign.center,
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: widget.fontSize,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 2,
                shadows: [
                  Shadow(
                    color: const Color(0xFF00E0FF).withOpacity(0.4),
                    blurRadius: 12,
                  ),
                  Shadow(
                    color: const Color(0xFF00E0FF).withOpacity(0.24),
                    blurRadius: 24,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
