import 'package:flutter/material.dart';

/// Control split modes for co-op gameplay
enum CoopControlSplit {
  thrustAndRotation,    // P1: Thrust, P2: Rotation (left/right)
  leftAndRight,         // P1: Thrust + left rotation, P2: Thrust + right rotation
  alternatingTurns,     // Players alternate control every N seconds
}

/// Configuration for co-op mode
class CoopConfig {
  final CoopControlSplit controlSplit;
  final String player1Name;
  final String player2Name;
  final Color player1Color;
  final Color player2Color;
  final double? turnDuration; // For alternating turns mode (seconds)

  const CoopConfig({
    this.controlSplit = CoopControlSplit.thrustAndRotation,
    this.player1Name = 'Player 1',
    this.player2Name = 'Player 2',
    this.player1Color = const Color(0xFF00E0FF),
    this.player2Color = const Color(0xFFFF1493),
    this.turnDuration,
  });

  /// Get control description for each player
  String getPlayer1Controls() {
    switch (controlSplit) {
      case CoopControlSplit.thrustAndRotation:
        return 'Thrust Only';
      case CoopControlSplit.leftAndRight:
        return 'Thrust + Left';
      case CoopControlSplit.alternatingTurns:
        return 'Full Control (${turnDuration}s turns)';
    }
  }

  String getPlayer2Controls() {
    switch (controlSplit) {
      case CoopControlSplit.thrustAndRotation:
        return 'Rotation Only';
      case CoopControlSplit.leftAndRight:
        return 'Thrust + Right';
      case CoopControlSplit.alternatingTurns:
        return 'Full Control (${turnDuration}s turns)';
    }
  }

  static String getControlSplitName(CoopControlSplit split) {
    switch (split) {
      case CoopControlSplit.thrustAndRotation:
        return 'Thrust & Rotation Split';
      case CoopControlSplit.leftAndRight:
        return 'Left & Right Split';
      case CoopControlSplit.alternatingTurns:
        return 'Alternating Turns';
    }
  }

  static String getControlSplitDescription(CoopControlSplit split) {
    switch (split) {
      case CoopControlSplit.thrustAndRotation:
        return 'Player 1 controls thrust, Player 2 controls rotation. Requires coordination!';
      case CoopControlSplit.leftAndRight:
        return 'Player 1 has thrust + left rotation, Player 2 has thrust + right rotation.';
      case CoopControlSplit.alternatingTurns:
        return 'Players take turns controlling the lander every few seconds.';
    }
  }

  CoopConfig copyWith({
    CoopControlSplit? controlSplit,
    String? player1Name,
    String? player2Name,
    Color? player1Color,
    Color? player2Color,
    double? turnDuration,
  }) {
    return CoopConfig(
      controlSplit: controlSplit ?? this.controlSplit,
      player1Name: player1Name ?? this.player1Name,
      player2Name: player2Name ?? this.player2Name,
      player1Color: player1Color ?? this.player1Color,
      player2Color: player2Color ?? this.player2Color,
      turnDuration: turnDuration ?? this.turnDuration,
    );
  }
}

/// Active player for alternating turns mode
enum ActivePlayer {
  player1,
  player2,
}
