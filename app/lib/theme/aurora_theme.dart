// lib/theme/aurora_theme.dart
import 'package:flutter/material.dart';

class AuroraTheme {
  // Brand cyan and companion
  static const cyan = Color(0xFF00E0FF);
  static const cyanSoft = Color(0xFF00B8CC);

  // Scene background gradient (dark space)
  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0A0F1A),
      Color(0xFF111827),
    ],
  );

  // Common button gradient (filled)
  static const buttonGradient = LinearGradient(
    colors: [cyan, cyanSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

