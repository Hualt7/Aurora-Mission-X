import 'package:flutter/material.dart';
import '../services/system_failure_manager.dart';

/// System Failure Overlay Widget
/// Displays active system failures during gameplay
/// Shows warnings, countdowns, and failure effects
class SystemFailureOverlay extends StatelessWidget {
  final List<SystemFailure> failures;

  const SystemFailureOverlay({
    super.key,
    required this.failures,
  });

  @override
  Widget build(BuildContext context) {
    if (failures.isEmpty) return const SizedBox.shrink();

    return Positioned(
      top: 120, // Below HUD
      left: 16,
      right: 16,
      child: Column(
        children: failures.map((failure) => _buildFailureCard(failure)).toList(),
      ),
    );
  }

  Widget _buildFailureCard(SystemFailure failure) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: failure.severityColor,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: failure.severityColor.withOpacity(0.5),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          // Warning Icon
          Icon(
            failure.icon,
            color: failure.severityColor,
            size: 24,
          ),
          const SizedBox(width: 12),

          // Failure Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        failure.description.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: failure.severityColor,
                          letterSpacing: 0.8,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Countdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: failure.severityColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${failure.timeRemaining.toStringAsFixed(1)}s',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: failure.severityColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  failure.effect,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 9,
                    color: Colors.white70,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact failure indicator for minimal UI
class CompactFailureIndicator extends StatelessWidget {
  final List<SystemFailure> failures;

  const CompactFailureIndicator({
    super.key,
    required this.failures,
  });

  @override
  Widget build(BuildContext context) {
    if (failures.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: failures.map((failure) {
        return Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: failure.severityColor.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: failure.severityColor,
              width: 2,
            ),
          ),
          child: Icon(
            failure.icon,
            color: failure.severityColor,
            size: 16,
          ),
        );
      }).toList(),
    );
  }
}

/// Failure warning flash effect
class FailureWarningFlash extends StatefulWidget {
  final SystemFailure failure;
  final VoidCallback onComplete;

  const FailureWarningFlash({
    super.key,
    required this.failure,
    required this.onComplete,
  });

  @override
  State<FailureWarningFlash> createState() => _FailureWarningFlashState();
}

class _FailureWarningFlashState extends State<FailureWarningFlash>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: widget.failure.severityColor.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: widget.failure.severityColor,
              blurRadius: 30,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber,
              color: Colors.white,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              '⚠️ SYSTEM FAILURE ⚠️',
              style: const TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              widget.failure.description,
              style: const TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 14,
                color: Colors.white,
                letterSpacing: 1,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
