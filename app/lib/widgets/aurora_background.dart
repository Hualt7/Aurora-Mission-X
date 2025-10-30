import 'package:flutter/material.dart';

/// Subtle animated gradient that drifts slowly to feel "alive".
class AuroraBackground extends StatefulWidget {
  final Widget child;
  const AuroraBackground({super.key, required this.child});

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _shift;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
    _shift = Tween<double>(
      begin: -0.2,
      end: 0.2,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shift,
      builder: (_, __) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(0, -1 + _shift.value),
              end: Alignment(0, 1 + _shift.value),
              colors: const [
                Color(0xFF0A0F1A),
                Color(0xFF111827),
                Color(0xFF0A0F1A),
              ],
              stops: const [0.0, 0.6, 1.0],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}
