// lib/widgets/aurora_card.dart
import 'package:flutter/material.dart';
import '../theme/aurora_theme.dart';

/// Modern glassmorphism card with glow effects
class AuroraCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? glowColor;
  final double? borderRadius;
  final bool enableGlow;
  final Gradient? gradient;
  final VoidCallback? onTap;

  const AuroraCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.glowColor,
    this.borderRadius,
    this.enableGlow = true,
    this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveGlowColor = glowColor ?? AuroraTheme.cyan;
    final effectiveBorderRadius = borderRadius ?? 16;

    return Container(
      margin: margin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(effectiveBorderRadius),
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: gradient,
              color: gradient == null
                  ? AuroraTheme.backgroundLight.withOpacity(0.3)
                  : null,
              borderRadius: BorderRadius.circular(effectiveBorderRadius),
              border: Border.all(
                color: effectiveGlowColor.withOpacity(0.3),
                width: 1,
              ),
              boxShadow: enableGlow
                  ? [
                      AuroraTheme.glowShadow(
                        color: effectiveGlowColor,
                        opacity: 0.2,
                        blurRadius: 16,
                        spreadRadius: 0,
                      ),
                    ]
                  : null,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Animated card that pulses glow on hover/press
class AnimatedAuroraCard extends StatefulWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? glowColor;
  final double? borderRadius;
  final VoidCallback? onTap;

  const AnimatedAuroraCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.glowColor,
    this.borderRadius,
    this.onTap,
  });

  @override
  State<AnimatedAuroraCard> createState() => _AnimatedAuroraCardState();
}

class _AnimatedAuroraCardState extends State<AnimatedAuroraCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AuroraTheme.normalAnimation,
      vsync: this,
    );
    _glowAnimation = Tween<double>(begin: 0.2, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: AuroraTheme.smoothCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveGlowColor = widget.glowColor ?? AuroraTheme.cyan;
    final effectiveBorderRadius = widget.borderRadius ?? 16;

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _controller.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _controller.reverse();
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Container(
              margin: widget.margin,
              padding: widget.padding ?? const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AuroraTheme.backgroundLight.withOpacity(0.3),
                borderRadius: BorderRadius.circular(effectiveBorderRadius),
                border: Border.all(
                  color: effectiveGlowColor.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [
                  AuroraTheme.glowShadow(
                    color: effectiveGlowColor,
                    opacity: _glowAnimation.value,
                    blurRadius: 20,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: widget.child,
            );
          },
        ),
      ),
    );
  }
}

/// Info card with icon and text
class InfoCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onTap;

  const InfoCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveIconColor = iconColor ?? AuroraTheme.cyan;

    return AuroraCard(
      glowColor: effectiveIconColor,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  effectiveIconColor.withOpacity(0.2),
                  effectiveIconColor.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: effectiveIconColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AuroraTheme.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 12,
                      color: AuroraTheme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.arrow_forward_ios,
              color: effectiveIconColor.withOpacity(0.5),
              size: 16,
            ),
        ],
      ),
    );
  }
}

/// Stat card with number and label
class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final Color? accentColor;
  final bool showTrend;
  final double? trendValue;

  const StatCard({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.accentColor,
    this.showTrend = false,
    this.trendValue,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = accentColor ?? AuroraTheme.cyan;
    final isPositiveTrend = trendValue != null && trendValue! > 0;

    return AuroraCard(
      glowColor: effectiveColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            Icon(
              icon,
              color: effectiveColor,
              size: 32,
            ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: effectiveColor,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 12,
                    color: AuroraTheme.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (showTrend && trendValue != null) ...[
                Icon(
                  isPositiveTrend ? Icons.trending_up : Icons.trending_down,
                  color: isPositiveTrend ? AuroraTheme.green : AuroraTheme.red,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '${trendValue!.abs().toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isPositiveTrend ? AuroraTheme.green : AuroraTheme.red,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
