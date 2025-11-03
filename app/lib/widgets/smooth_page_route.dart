import 'package:flutter/material.dart';

/// Smooth page transition with multiple effects
class SmoothPageRoute extends PageRouteBuilder {
  final Widget page;
  final TransitionType type;
  
  SmoothPageRoute({
    required this.page,
    this.type = TransitionType.fadeScale,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 400),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            switch (type) {
              case TransitionType.fadeScale:
                return _buildFadeScaleTransition(animation, child);
              case TransitionType.slideUp:
                return _buildSlideUpTransition(animation, child);
              case TransitionType.slideFromRight:
                return _buildSlideFromRightTransition(animation, child);
              case TransitionType.glowFade:
                return _buildGlowFadeTransition(animation, child);
            }
          },
        );
  
  static Widget _buildFadeScaleTransition(Animation<double> animation, Widget child) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    
    return FadeTransition(
      opacity: curvedAnimation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.92, end: 1.0).animate(curvedAnimation),
        child: child,
      ),
    );
  }
  
  static Widget _buildSlideUpTransition(Animation<double> animation, Widget child) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.1),
        end: Offset.zero,
      ).animate(curvedAnimation),
      child: FadeTransition(
        opacity: curvedAnimation,
        child: child,
      ),
    );
  }
  
  static Widget _buildSlideFromRightTransition(Animation<double> animation, Widget child) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.3, 0),
        end: Offset.zero,
      ).animate(curvedAnimation),
      child: FadeTransition(
        opacity: curvedAnimation,
        child: child,
      ),
    );
  }
  
  static Widget _buildGlowFadeTransition(Animation<double> animation, Widget child) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    
    return FadeTransition(
      opacity: curvedAnimation,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E0FF).withOpacity(animation.value * 0.3),
              blurRadius: 40,
              spreadRadius: 20,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

enum TransitionType {
  fadeScale,
  slideUp,
  slideFromRight,
  glowFade,
}

