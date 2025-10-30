import 'package:flutter/material.dart';

class FadeRoute<T> extends PageRouteBuilder<T> {
  FadeRoute({required Widget page})
    : super(
        transitionDuration: const Duration(milliseconds: 350),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (context, animation, secondary, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      );
}

// Helper to push with fade (keeps callsites clean)
Future<T?> pushFade<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(FadeRoute<T>(page: page));
}

// Helper to replace with fade
Future<T?> pushReplaceFade<T>(BuildContext context, Widget page) {
  return Navigator.of(context).pushReplacement<T, T>(FadeRoute<T>(page: page));
}
