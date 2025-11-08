// lib/theme/aurora_theme.dart
import 'package:flutter/material.dart';

class AuroraTheme {
  // ==================== PRIMARY COLORS ====================
  // Brand cyan (primary)
  static const cyan = Color(0xFF00E0FF);
  static const cyanSoft = Color(0xFF00B8CC);
  static const cyanDark = Color(0xFF0099B3);

  // ==================== ACCENT COLORS ====================
  // Purple accent (mystery, AI, premium features)
  static const purple = Color(0xFF8A2BE2);
  static const purpleSoft = Color(0xFFB565FF);
  static const purpleDark = Color(0xFF6B1DB8);

  // Green accent (success, safe landing, achievements)
  static const green = Color(0xFF00FF88);
  static const greenSoft = Color(0xFF33FFAA);
  static const greenDark = Color(0xFF00CC6A);

  // Orange accent (warning, hazards, alerts)
  static const orange = Color(0xFFFF6B35);
  static const orangeSoft = Color(0xFFFF8C61);
  static const orangeDark = Color(0xFFCC5429);

  // Red accent (danger, crash, errors)
  static const red = Color(0xFFFF2D55);
  static const redSoft = Color(0xFFFF5C7A);
  static const redDark = Color(0xFFCC2444);

  // Gold accent (medals, premium, achievements)
  static const gold = Color(0xFFFFD700);
  static const goldSoft = Color(0xFFFFE44D);
  static const goldDark = Color(0xFFCCAC00);

  // ==================== BACKGROUND COLORS ====================
  // Deep space backgrounds
  static const backgroundDark = Color(0xFF0A0F1A);
  static const backgroundMedium = Color(0xFF111827);
  static const backgroundLight = Color(0xFF1F2937);

  // Glass/frosted surfaces
  static const glassDark = Color(0x33FFFFFF);
  static const glassMedium = Color(0x4DFFFFFF);
  static const glassLight = Color(0x66FFFFFF);

  // ==================== TEXT COLORS ====================
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB3B3B3);
  static const textTertiary = Color(0xFF808080);
  static const textDisabled = Color(0xFF4D4D4D);

  // ==================== GRADIENTS ====================
  // Scene background gradient (dark space)
  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundDark, backgroundMedium],
  );

  // Primary button gradient (cyan)
  static const buttonGradient = LinearGradient(
    colors: [cyan, cyanSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Success button gradient (green)
  static const successGradient = LinearGradient(
    colors: [green, greenSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Warning button gradient (orange)
  static const warningGradient = LinearGradient(
    colors: [orange, orangeSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Danger button gradient (red)
  static const dangerGradient = LinearGradient(
    colors: [red, redSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Premium button gradient (purple)
  static const premiumGradient = LinearGradient(
    colors: [purple, purpleSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Gold button gradient (achievements)
  static const goldGradient = LinearGradient(
    colors: [gold, goldSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Cosmic gradient (for special effects)
  static const cosmicGradient = LinearGradient(
    colors: [cyan, purple, pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Aurora gradient (for backgrounds)
  static const auroraGradient = LinearGradient(
    colors: [cyan, purple, green],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ==================== ADDITIONAL COLORS ====================
  static const pink = Color(0xFFFF1493);
  static const blue = Color(0xFF1E90FF);
  static const teal = Color(0xFF00CED1);

  // ==================== SHADOWS ====================
  static BoxShadow glowShadow({
    required Color color,
    double opacity = 0.5,
    double blurRadius = 20,
    double spreadRadius = 2,
  }) {
    return BoxShadow(
      color: color.withOpacity(opacity),
      blurRadius: blurRadius,
      spreadRadius: spreadRadius,
    );
  }

  static List<BoxShadow> get cardShadow => [
    glowShadow(color: cyan, opacity: 0.2, blurRadius: 16, spreadRadius: 0),
  ];

  static List<BoxShadow> get buttonShadow => [
    glowShadow(color: cyan, opacity: 0.5, blurRadius: 20, spreadRadius: 2),
  ];

  static List<BoxShadow> get successShadow => [
    glowShadow(color: green, opacity: 0.5, blurRadius: 20, spreadRadius: 2),
  ];

  static List<BoxShadow> get warningShadow => [
    glowShadow(color: orange, opacity: 0.5, blurRadius: 20, spreadRadius: 2),
  ];

  static List<BoxShadow> get dangerShadow => [
    glowShadow(color: red, opacity: 0.5, blurRadius: 20, spreadRadius: 2),
  ];

  // ==================== ANIMATIONS ====================
  static const Duration fastAnimation = Duration(milliseconds: 150);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  static const Curve defaultCurve = Curves.easeInOut;
  static const Curve bounceCurve = Curves.elasticOut;
  static const Curve smoothCurve = Curves.easeOutCubic;
}

