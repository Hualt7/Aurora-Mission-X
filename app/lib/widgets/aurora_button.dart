// lib/widgets/aurora_button.dart
import 'package:flutter/material.dart';
import '../theme/aurora_theme.dart';
import '../services/sfx_service.dart';

enum AuroraButtonStyle { filled, outline, disabled }

class AuroraButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final AuroraButtonStyle style;

  /// Backward-compat: old code used `filled: true/false`.
  /// If provided, it overrides `style` (true = filled, false = outline).
  final bool? filled;

  final EdgeInsets padding;
  final double fontSize;

  const AuroraButton({
    super.key,
    required this.label,
    required this.onTap,
    this.style = AuroraButtonStyle.filled,
    this.filled, // <— legacy param is optional
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
    this.fontSize = 16,
  });

  @override
  State<AuroraButton> createState() => _AuroraButtonState();
}

class _AuroraButtonState extends State<AuroraButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    // Map legacy `filled:` to style if present
    final effectiveIsFilled = widget.filled ?? (widget.style == AuroraButtonStyle.filled);
    final isDisabled = widget.style == AuroraButtonStyle.disabled;
    
    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      gradient: effectiveIsFilled && !isDisabled ? AuroraTheme.buttonGradient : null,
      border: effectiveIsFilled || isDisabled
          ? null
          : Border.all(
              color: AuroraTheme.cyan,
              width: 2,
            ),
      boxShadow: isDisabled
          ? []
          : [
              BoxShadow(
                color: AuroraTheme.cyan.withOpacity(effectiveIsFilled ? 0.6 : 0.4),
                blurRadius: effectiveIsFilled ? 20 : 15,
                spreadRadius: effectiveIsFilled ? 2 : 1,
              ),
            ],
      color: isDisabled 
          ? Colors.grey.withOpacity(0.2)
          : (effectiveIsFilled ? null : Colors.transparent),
    );

    return GestureDetector(
      onTapDown: isDisabled ? null : (_) {
        setState(() => _pressed = true);
        SFXService().lightHaptic(); // Add haptic feedback on press
      },
      onTapUp: isDisabled ? null : (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: isDisabled ? null : () => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        scale: _pressed ? 0.96 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: widget.padding,
          decoration: decoration,
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: isDisabled 
                  ? Colors.grey
                  : (effectiveIsFilled ? Colors.white : AuroraTheme.cyan),
            ),
          ),
        ),
      ),
    );
  }
}
