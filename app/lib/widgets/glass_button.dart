import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Modern glass morphism button with haptic feedback and smooth animations
class GlassButton extends StatefulWidget {
  final String? label;
  final Widget? child;
  final IconData? icon;
  final bool filled;
  final EdgeInsets? padding;
  final List<Color>? gradientColors;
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
  
  @override
  Widget build(BuildContext context) {
    final colors = widget.gradientColors ?? [
      const Color(0xFF00E0FF),
      const Color(0xFF8A2BE2),
    ];
    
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
                    : Colors.white.withOpacity(_isPressed ? 0.08 : 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  width: widget.filled ? 0 : 1.5,
                  color: colors[0].withOpacity(_isPressed ? 0.8 : 0.4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors[0].withOpacity(_glowAnimation.value * 0.4),
                    blurRadius: _isPressed ? 24 : 16,
                    spreadRadius: _isPressed ? 2 : 0,
                  ),
                  if (widget.filled)
                    BoxShadow(
                      color: colors[1].withOpacity(_glowAnimation.value * 0.3),
                      blurRadius: 20,
                      spreadRadius: -4,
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

