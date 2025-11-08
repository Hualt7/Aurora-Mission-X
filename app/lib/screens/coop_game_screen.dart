import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/lander_game.dart';
import '../models/mission_config.dart';
import '../models/coop_config.dart';
import '../theme/aurora_theme.dart';

class CoopGameScreen extends StatefulWidget {
  final MissionConfig mission;
  final CoopConfig coopConfig;

  const CoopGameScreen({
    super.key,
    required this.mission,
    required this.coopConfig,
  });

  @override
  State<CoopGameScreen> createState() => _CoopGameScreenState();
}

class _CoopGameScreenState extends State<CoopGameScreen> {
  late final LanderGame _game;

  @override
  void initState() {
    super.initState();
    _game = LanderGame(
      mission: widget.mission,
      coopConfig: widget.coopConfig,
      onMissionEnd: _handleMissionEnd,
      onMissionReset: _handleMissionReset,
    );
  }

  void _handleMissionEnd() {
    // Handle mission completion
    if (mounted) {
      setState(() {});
    }
  }

  void _handleMissionReset() {
    // Handle mission reset
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Game widget
            GameWidget(game: _game),

            // Player indicators overlay
            if (widget.coopConfig.controlSplit == CoopControlSplit.alternatingTurns)
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _game.activePlayer == ActivePlayer.player1
                          ? widget.coopConfig.player1Color.withOpacity(0.8)
                          : widget.coopConfig.player2Color.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      _game.activePlayer == ActivePlayer.player1
                          ? '${widget.coopConfig.player1Name}\'s Turn'
                          : '${widget.coopConfig.player2Name}\'s Turn',
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

            // Control panels
            _buildControlPanels(),

            // Retry/Exit buttons (shown when game ends)
            if (_game.gameEnded)
              Positioned(
                bottom: 200,
                left: 0,
                right: 0,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          _game.resetMission();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AuroraTheme.cyan,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 24,
                          ),
                        ),
                        child: const Text(
                          'RETRY',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[800],
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 24,
                          ),
                        ),
                        child: const Text(
                          'EXIT',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlPanels() {
    switch (widget.coopConfig.controlSplit) {
      case CoopControlSplit.thrustAndRotation:
        return _buildThrustAndRotationControls();
      case CoopControlSplit.leftAndRight:
        return _buildLeftAndRightControls();
      case CoopControlSplit.alternatingTurns:
        return _buildAlternatingControls();
    }
  }

  Widget _buildThrustAndRotationControls() {
    return Column(
      children: [
        // Spacer to push controls to bottom
        const Spacer(),

        // Player 1 (Thrust) - Bottom Center
        Padding(
          padding: const EdgeInsets.only(bottom: 80),
          child: _buildPlayerPanel(
            playerNumber: 1,
            color: widget.coopConfig.player1Color,
            label: widget.coopConfig.player1Name,
            controls: _buildThrustButton(isPlayer1: true),
          ),
        ),

        // Player 2 (Rotation) - Bottom
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: _buildPlayerPanel(
            playerNumber: 2,
            color: widget.coopConfig.player2Color,
            label: widget.coopConfig.player2Name,
            controls: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildRotationButton(isLeft: true, isPlayer1: false),
                const SizedBox(width: 20),
                _buildRotationButton(isLeft: false, isPlayer1: false),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeftAndRightControls() {
    return Row(
      children: [
        // Player 1 (Left + Thrust) - Bottom Left
        Expanded(
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _buildPlayerPanel(
                playerNumber: 1,
                color: widget.coopConfig.player1Color,
                label: widget.coopConfig.player1Name,
                controls: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildThrustButton(isPlayer1: true),
                    const SizedBox(height: 12),
                    _buildRotationButton(isLeft: true, isPlayer1: true),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Player 2 (Right + Thrust) - Bottom Right
        Expanded(
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _buildPlayerPanel(
                playerNumber: 2,
                color: widget.coopConfig.player2Color,
                label: widget.coopConfig.player2Name,
                controls: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildThrustButton(isPlayer1: false),
                    const SizedBox(height: 12),
                    _buildRotationButton(isLeft: false, isPlayer1: false),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAlternatingControls() {
    // Both players have full controls, but only one is active at a time
    return Row(
      children: [
        // Player 1 - Bottom Left
        Expanded(
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Opacity(
                opacity: _game.activePlayer == ActivePlayer.player1 ? 1.0 : 0.3,
                child: _buildPlayerPanel(
                  playerNumber: 1,
                  color: widget.coopConfig.player1Color,
                  label: widget.coopConfig.player1Name,
                  controls: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildRotationButton(isLeft: true, isPlayer1: true),
                      const SizedBox(width: 12),
                      _buildThrustButton(isPlayer1: true),
                      const SizedBox(width: 12),
                      _buildRotationButton(isLeft: false, isPlayer1: true),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Player 2 - Bottom Right
        Expanded(
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Opacity(
                opacity: _game.activePlayer == ActivePlayer.player2 ? 1.0 : 0.3,
                child: _buildPlayerPanel(
                  playerNumber: 2,
                  color: widget.coopConfig.player2Color,
                  label: widget.coopConfig.player2Name,
                  controls: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildRotationButton(isLeft: true, isPlayer1: false),
                      const SizedBox(width: 12),
                      _buildThrustButton(isPlayer1: false),
                      const SizedBox(width: 12),
                      _buildRotationButton(isLeft: false, isPlayer1: false),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerPanel({
    required int playerNumber,
    required Color color,
    required String label,
    required Widget controls,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Player label
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: 2),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Controls
        controls,
      ],
    );
  }

  Widget _buildThrustButton({required bool isPlayer1}) {
    return Listener(
      onPointerDown: (_) {
        if (isPlayer1) {
          _game.player1ThrustPressed = true;
        } else {
          _game.player2ThrustPressed = true;
        }
      },
      onPointerUp: (_) {
        if (isPlayer1) {
          _game.player1ThrustPressed = false;
        } else {
          _game.player2ThrustPressed = false;
        }
      },
      onPointerCancel: (_) {
        if (isPlayer1) {
          _game.player1ThrustPressed = false;
        } else {
          _game.player2ThrustPressed = false;
        }
      },
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: const Color(0xFF00E0FF).withOpacity(0.3),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF00E0FF), width: 3),
        ),
        child: const Icon(
          Icons.arrow_upward,
          color: Color(0xFF00E0FF),
          size: 36,
        ),
      ),
    );
  }

  Widget _buildRotationButton({required bool isLeft, required bool isPlayer1}) {
    return Listener(
      onPointerDown: (_) {
        if (isPlayer1) {
          if (isLeft) {
            _game.player1LeftPressed = true;
          } else {
            _game.player1RightPressed = true;
          }
        } else {
          if (isLeft) {
            _game.player2LeftPressed = true;
          } else {
            _game.player2RightPressed = true;
          }
        }
      },
      onPointerUp: (_) {
        if (isPlayer1) {
          if (isLeft) {
            _game.player1LeftPressed = false;
          } else {
            _game.player1RightPressed = false;
          }
        } else {
          if (isLeft) {
            _game.player2LeftPressed = false;
          } else {
            _game.player2RightPressed = false;
          }
        }
      },
      onPointerCancel: (_) {
        if (isPlayer1) {
          if (isLeft) {
            _game.player1LeftPressed = false;
          } else {
            _game.player1RightPressed = false;
          }
        } else {
          if (isLeft) {
            _game.player2LeftPressed = false;
          } else {
            _game.player2RightPressed = false;
          }
        }
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(
          isLeft ? Icons.rotate_left : Icons.rotate_right,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}
