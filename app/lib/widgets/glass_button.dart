import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/aurora_theme.dart';

enum GlassButtonVariant { primary, success, warning, danger, premium, gold }

/// Modern glass morphism button with haptic feedback and smooth animations
class GlassButton extends StatefulWidget {
  final String? label;
  final Widget? child;
  final IconData? icon;
  final bool filled;
  final EdgeInsets? padding;
  final List<Color>? gradientColors;
  final GlassButtonVariant variant;
  final VoidCallback? onPressed;
  final VoidCallback? onTap;
  
  const GlassButton({
    super.key,
    this.label,
    this.child,
    this.icon,
    this.filled = false,
    this.padding,
    this.gradientColors,
    this.variant = GlassButtonVariant.primary,
    this.onPressed,
    this.onTap,
  }) : assert(label != null || child != null, 'Provide either a label or a child');

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> 
    with SingleTickerProviderStateMixin {
  
  bool _isPressed = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    
    _glowAnimation = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  VoidCallback? get _callback => widget.onPressed ?? widget.onTap;

  bool get _isEnabled => _callback != null;

  void _handleTapDown(TapDownDetails details) {
    if (!_isEnabled) return;
    HapticFeedback.lightImpact();
    setState(() => _isPressed = true);
    _controller.forward();
  }
  
  void _handleTapUp(TapUpDetails details) {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
    _controller.reverse();
    HapticFeedback.mediumImpact();
    _callback?.call();
  }
  
  void _handleTapCancel() {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
    _controller.reverse();
  }
  
  List<Color> _getGradientColors() {
    if (widget.gradientColors != null) return widget.gradientColors!;

    switch (widget.variant) {
      case GlassButtonVariant.primary:
        return [AuroraTheme.cyan, AuroraTheme.cyanSoft];
      case GlassButtonVariant.success:
        return [AuroraTheme.green, AuroraTheme.greenSoft];
      case GlassButtonVariant.warning:
        return [AuroraTheme.orange, AuroraTheme.orangeSoft];
      case GlassButtonVariant.danger:
        return [AuroraTheme.red, AuroraTheme.redSoft];
      case GlassButtonVariant.premium:
        return [AuroraTheme.purple, AuroraTheme.purpleSoft];
      case GlassButtonVariant.gold:
        return [AuroraTheme.gold, AuroraTheme.goldSoft];
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getGradientColors();
    
    return GestureDetector(
      onTapDown: _isEnabled ? _handleTapDown : null,
      onTapUp: _isEnabled ? _handleTapUp : null,
      onTapCancel: _isEnabled ? _handleTapCancel : null,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              padding: widget.padding ?? const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 32,
              ),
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
                    : AuroraTheme.backgroundLight.withOpacity(_isPressed ? 0.3 : 0.2),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  width: widget.filled ? 0 : 2,
                  color: colors[0].withOpacity(_isPressed ? 0.9 : 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors[0].withOpacity(_glowAnimation.value * 0.5),
                    blurRadius: (_isPressed ? 28 : 20) * _glowAnimation.value,
                    spreadRadius: (_isPressed ? 3 : 1) * _glowAnimation.value,
                  ),
                  if (widget.filled)
                    BoxShadow(
                      color: colors[1].withOpacity(_glowAnimation.value * 0.4),
                      blurRadius: 24,
                      spreadRadius: -2,
                    ),
                ],
              ),
              child: widget.child ?? Row(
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
                  Flexible(
                    child: Text(
                      widget.label ?? '',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 14,
                        color: widget.filled ? Colors.white : colors[0],
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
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

