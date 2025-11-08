// lib/widgets/aurora_button.dart
import 'package:flutter/material.dart';
import '../theme/aurora_theme.dart';
import '../services/sfx_service.dart';

enum AuroraButtonStyle { filled, outline, disabled }

enum AuroraButtonSize { small, medium, large }

enum AuroraButtonVariant { primary, success, warning, danger, premium, gold }

class AuroraButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final VoidCallback? onTap;
  final AuroraButtonStyle style;
  final AuroraButtonVariant variant;

  /// Backward-compat: old code used `filled: true/false`.
  /// If provided, it overrides `style` (true = filled, false = outline).
  final bool? filled;

  final EdgeInsets? padding;
  final double? fontSize;
  final AuroraButtonSize size;
  final bool enableRipple;

  const AuroraButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.onTap,
    this.style = AuroraButtonStyle.filled,
    this.variant = AuroraButtonVariant.primary,
    this.filled, // <— legacy param is optional
    this.padding,
    this.fontSize,
    this.size = AuroraButtonSize.medium,
    this.enableRipple = true,
  });

  @override
  State<AuroraButton> createState() => _AuroraButtonState();
}

class _AuroraButtonState extends State<AuroraButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AuroraTheme.fastAnimation,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _animationController, curve: AuroraTheme.defaultCurve),
    );
    _glowAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _animationController, curve: AuroraTheme.defaultCurve),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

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

  // Get gradient and colors based on variant
  Gradient _getGradient() {
    switch (widget.variant) {
      case AuroraButtonVariant.primary:
        return AuroraTheme.buttonGradient;
      case AuroraButtonVariant.success:
        return AuroraTheme.successGradient;
      case AuroraButtonVariant.warning:
        return AuroraTheme.warningGradient;
      case AuroraButtonVariant.danger:
        return AuroraTheme.dangerGradient;
      case AuroraButtonVariant.premium:
        return AuroraTheme.premiumGradient;
      case AuroraButtonVariant.gold:
        return AuroraTheme.goldGradient;
    }
  }

  Color _getBorderColor() {
    switch (widget.variant) {
      case AuroraButtonVariant.primary:
        return AuroraTheme.cyan;
      case AuroraButtonVariant.success:
        return AuroraTheme.green;
      case AuroraButtonVariant.warning:
        return AuroraTheme.orange;
      case AuroraButtonVariant.danger:
        return AuroraTheme.red;
      case AuroraButtonVariant.premium:
        return AuroraTheme.purple;
      case AuroraButtonVariant.gold:
        return AuroraTheme.gold;
    }
  }

  List<BoxShadow> _getShadow(bool isFilled) {
    if (!_isEnabled) return [];

    final glowIntensity = _glowAnimation.value;
    switch (widget.variant) {
      case AuroraButtonVariant.primary:
        return [AuroraTheme.glowShadow(
          color: AuroraTheme.cyan,
          opacity: (isFilled ? 0.6 : 0.4) * glowIntensity,
          blurRadius: (isFilled ? 20 : 15) * glowIntensity,
          spreadRadius: (isFilled ? 2 : 1) * glowIntensity,
        )];
      case AuroraButtonVariant.success:
        return [AuroraTheme.glowShadow(
          color: AuroraTheme.green,
          opacity: (isFilled ? 0.6 : 0.4) * glowIntensity,
          blurRadius: (isFilled ? 20 : 15) * glowIntensity,
          spreadRadius: (isFilled ? 2 : 1) * glowIntensity,
        )];
      case AuroraButtonVariant.warning:
        return [AuroraTheme.glowShadow(
          color: AuroraTheme.orange,
          opacity: (isFilled ? 0.6 : 0.4) * glowIntensity,
          blurRadius: (isFilled ? 20 : 15) * glowIntensity,
          spreadRadius: (isFilled ? 2 : 1) * glowIntensity,
        )];
      case AuroraButtonVariant.danger:
        return [AuroraTheme.glowShadow(
          color: AuroraTheme.red,
          opacity: (isFilled ? 0.6 : 0.4) * glowIntensity,
          blurRadius: (isFilled ? 20 : 15) * glowIntensity,
          spreadRadius: (isFilled ? 2 : 1) * glowIntensity,
        )];
      case AuroraButtonVariant.premium:
        return [AuroraTheme.glowShadow(
          color: AuroraTheme.purple,
          opacity: (isFilled ? 0.6 : 0.4) * glowIntensity,
          blurRadius: (isFilled ? 20 : 15) * glowIntensity,
          spreadRadius: (isFilled ? 2 : 1) * glowIntensity,
        )];
      case AuroraButtonVariant.gold:
        return [AuroraTheme.glowShadow(
          color: AuroraTheme.gold,
          opacity: (isFilled ? 0.7 : 0.5) * glowIntensity,
          blurRadius: (isFilled ? 24 : 18) * glowIntensity,
          spreadRadius: (isFilled ? 3 : 2) * glowIntensity,
        )];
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

    return GestureDetector(
      onTapDown: isDisabled ? null : (_) {
        setState(() => _pressed = true);
        _animationController.forward();
        SFXService().lightHaptic();
      },
      onTapUp: isDisabled ? null : (_) {
        setState(() => _pressed = false);
        _animationController.reverse();
        _callback?.call();
      },
      onTapCancel: isDisabled ? null : () {
        setState(() => _pressed = false);
        _animationController.reverse();
      },
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          final decoration = BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: effectiveIsFilled && !isDisabled ? _getGradient() : null,
            border: effectiveIsFilled || isDisabled
                ? null
                : Border.all(
                    color: _getBorderColor(),
                    width: 2,
                  ),
            boxShadow: _getShadow(effectiveIsFilled),
            color: isDisabled
                ? Colors.grey.withOpacity(0.2)
                : (effectiveIsFilled ? null : Colors.transparent),
          );

          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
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
                          ? AuroraTheme.textDisabled
                          : (effectiveIsFilled ? Colors.white : _getBorderColor()),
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
                            ? AuroraTheme.textDisabled
                            : (effectiveIsFilled ? Colors.white : _getBorderColor()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
