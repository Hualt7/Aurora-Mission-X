// lib/widgets/aurora_button.dart
import 'package:flutter/material.dart';
import '../theme/aurora_theme.dart';
import '../services/sfx_service.dart';

enum AuroraButtonStyle { filled, outline, disabled }

enum AuroraButtonSize { small, medium, large }

class AuroraButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final VoidCallback? onTap;
  final AuroraButtonStyle style;

  /// Backward-compat: old code used `filled: true/false`.
  /// If provided, it overrides `style` (true = filled, false = outline).
  final bool? filled;

  final EdgeInsets? padding;
  final double? fontSize;
  final AuroraButtonSize size;

  const AuroraButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.onTap,
    this.style = AuroraButtonStyle.filled,
    this.filled, // <— legacy param is optional
    this.padding,
    this.fontSize,
    this.size = AuroraButtonSize.medium,
  });

  @override
  State<AuroraButton> createState() => _AuroraButtonState();
}

class _AuroraButtonState extends State<AuroraButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  VoidCallback? get _callback => widget.onPressed ?? widget.onTap;

  bool get _isEnabled =>
      widget.style != AuroraButtonStyle.disabled && _callback != null;

  EdgeInsets _paddingForSize(AuroraButtonSize size) {
    switch (size) {
      case AuroraButtonSize.small:
        return const EdgeInsets.symmetric(vertical: 12, horizontal: 28);
      case AuroraButtonSize.medium:
        return const EdgeInsets.symmetric(vertical: 16, horizontal: 40);
      case AuroraButtonSize.large:
        return const EdgeInsets.symmetric(vertical: 20, horizontal: 48);
    }
  }

  double _fontSizeForSize(AuroraButtonSize size) {
    switch (size) {
      case AuroraButtonSize.small:
        return 14;
      case AuroraButtonSize.medium:
        return 16;
      case AuroraButtonSize.large:
        return 18;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Map legacy `filled:` to style if present
    final effectiveIsFilled = widget.filled ?? (widget.style == AuroraButtonStyle.filled);
    final isDisabled = !_isEnabled;
    final effectivePadding = widget.padding ?? _paddingForSize(widget.size);
    final effectiveFontSize = widget.fontSize ?? _fontSizeForSize(widget.size);
    final hasIcon = widget.icon != null;
    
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
        _callback?.call();
      },
      onTapCancel: isDisabled ? null : () => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        scale: _pressed ? 0.96 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: effectivePadding,
          decoration: decoration,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasIcon) ...[
                Icon(
                  widget.icon,
                  size: effectiveFontSize + 2,
                  color: isDisabled
                      ? Colors.grey
                      : (effectiveIsFilled ? Colors.white : AuroraTheme.cyan),
                ),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: effectiveFontSize,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: isDisabled
                        ? Colors.grey
                        : (effectiveIsFilled ? Colors.white : AuroraTheme.cyan),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
