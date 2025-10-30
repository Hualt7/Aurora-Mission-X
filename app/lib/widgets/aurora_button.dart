import 'package:flutter/material.dart';

class AuroraButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled; // true = gradient filled, false = outlined
  final EdgeInsets padding;

  const AuroraButton({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = true,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
  });

  @override
  Widget build(BuildContext context) {
    final gradient = const LinearGradient(
      colors: [Color(0xFF00E0FF), Color(0xFF00B8CC)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final child = Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Orbitron',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: filled ? Colors.black : const Color(0xFF00E0FF),
        letterSpacing: 1.2,
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: filled ? gradient : null,
          border: filled ? null : Border.all(color: const Color(0xFF00E0FF), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E0FF).withOpacity(0.45),
              blurRadius: 16,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
          color: filled ? null : const Color(0x1100E0FF),
        ),
        child: child,
      ),
    );
  }
}
