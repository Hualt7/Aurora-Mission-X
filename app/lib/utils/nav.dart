import 'package:flutter/material.dart';

/// AuroraNav: centralized helpers for animated navigation.
/// Used for smooth fade/slide transitions between screens.
class AuroraNav {
  static Future<T?> pushFade<T>({
    required BuildContext context,
    required Widget page,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: page,
          );
        },
      ),
    );
  }

  static Future<T?> pushSlideUp<T>({
    required BuildContext context,
    required Widget page,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (context, animation, secondaryAnimation) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0.0, 0.08), // slightly below
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ));

          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(
              opacity: animation,
              child: page,
            ),
          );
        },
      ),
    );
  }

  static void pop(BuildContext context) {
    Navigator.of(context).pop();
  }
}

