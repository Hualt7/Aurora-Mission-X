import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../theme/aurora_theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/glass_button.dart';
import '../models/flight_recording.dart';
import '../game/replay_game.dart';

class ReplayViewerScreen extends StatefulWidget {
  final FlightRecording recording;

  const ReplayViewerScreen({super.key, required this.recording});

  @override
  State<ReplayViewerScreen> createState() => _ReplayViewerScreenState();
}

class _ReplayViewerScreenState extends State<ReplayViewerScreen> {
  late final ReplayGame game;
  bool _isPlaying = false;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    game = ReplayGame(recording: widget.recording);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Game view
          GameWidget(game: game),

          // Overlay controls
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: AuroraTheme.cyan),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'REPLAY - Stage ${widget.recording.stage}',
                              style: const TextStyle(
                                color: AuroraTheme.cyan,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              widget.recording.successful ? '✅ SUCCESS' : '❌ FAILED',
                              style: TextStyle(
                                color: widget.recording.successful
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Input overlay display
                _buildInputOverlay(),

                // Playback controls
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      // Play/Pause and speed controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            icon: Icon(
                              _isPlaying ? Icons.pause : Icons.play_arrow,
                              color: AuroraTheme.cyan,
                              size: 32,
                            ),
                            onPressed: () {
                              setState(() {
                                _isPlaying = !_isPlaying;
                                if (_isPlaying) {
                                  game.play();
                                } else {
                                  game.pause();
                                }
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.replay, color: AuroraTheme.cyan, size: 28),
                            onPressed: () {
                              game.restart();
                              setState(() => _isPlaying = true);
                            },
                          ),
                          // Speed selector
                          DropdownButton<double>(
                            value: _playbackSpeed,
                            dropdownColor: const Color(0xFF0A0F1A),
                            style: const TextStyle(
                              color: AuroraTheme.cyan,
                              fontSize: 14,
                            ),
                            items: const [
                              DropdownMenuItem(value: 0.5, child: Text('0.5x')),
                              DropdownMenuItem(value: 1.0, child: Text('1.0x')),
                              DropdownMenuItem(value: 1.5, child: Text('1.5x')),
                              DropdownMenuItem(value: 2.0, child: Text('2.0x')),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _playbackSpeed = value);
                                game.setPlaybackSpeed(value);
                              }
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Progress indicator
                      ValueListenableBuilder<double>(
                        valueListenable: game.progressNotifier,
                        builder: (context, progress, child) {
                          return Column(
                            children: [
                              LinearProgressIndicator(
                                value: progress,
                                backgroundColor: Colors.white.withOpacity(0.1),
                                valueColor: const AlwaysStoppedAnimation<Color>(AuroraTheme.cyan),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(progress * 100).toStringAsFixed(0)}% - ${(game.currentTime).toStringAsFixed(1)}s / ${widget.recording.duration.toStringAsFixed(1)}s',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputOverlay() {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: game.currentInputsNotifier,
      builder: (context, inputs, child) {
        if (inputs.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AuroraTheme.cyan.withOpacity(0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (inputs.contains('left'))
                _buildInputIndicator('⬅️ LEFT', Colors.orangeAccent),
              if (inputs.contains('left') && inputs.length > 1) const SizedBox(width: 12),
              if (inputs.contains('thrust'))
                _buildInputIndicator('🔥 THRUST', Colors.cyanAccent),
              if (inputs.contains('thrust') && inputs.contains('right')) const SizedBox(width: 12),
              if (inputs.contains('right'))
                _buildInputIndicator('➡️ RIGHT', Colors.orangeAccent),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInputIndicator(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
