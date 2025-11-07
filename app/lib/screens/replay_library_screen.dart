import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/flight_recording.dart';
import '../services/progression_store.dart';
import '../widgets/starfield_background.dart';
import '../widgets/aurora_button.dart';
import '../theme/aurora_theme.dart';
import 'replay_viewer_screen.dart';
import 'stats_dashboard_screen.dart';

class ReplayLibraryScreen extends StatefulWidget {
  const ReplayLibraryScreen({super.key});

  @override
  State<ReplayLibraryScreen> createState() => _ReplayLibraryScreenState();
}

class _ReplayLibraryScreenState extends State<ReplayLibraryScreen> {
  Map<int, List<FlightRecording>> _allReplays = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReplays();
  }

  Future<void> _loadReplays() async {
    await ProgressionStore.load();
    setState(() {
      _allReplays = ProgressionStore.getAllReplays();
      _isLoading = false;
    });
  }

  Future<void> _deleteReplay(int stage, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0A0F1A),
        title: const Text(
          'Delete Replay?',
          style: TextStyle(
            fontFamily: 'Orbitron',
            color: AuroraTheme.cyan,
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this replay?',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ProgressionStore.deleteReplay(stage, index);
      _loadReplays();
    }
  }

  Future<void> _deleteAllReplaysForStage(int stage) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0A0F1A),
        title: const Text(
          'Delete All Replays?',
          style: TextStyle(
            fontFamily: 'Orbitron',
            color: AuroraTheme.cyan,
          ),
        ),
        content: Text(
          'Are you sure you want to delete all replays for Stage $stage?',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE ALL'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ProgressionStore.deleteAllReplaysForStage(stage);
      _loadReplays();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 200,
              twinkle: true,
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: AuroraTheme.cyan),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'REPLAY LIBRARY',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          color: AuroraTheme.cyan,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),

                // Loading or Content
                if (_isLoading)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AuroraTheme.cyan,
                      ),
                    ),
                  )
                else if (_allReplays.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.play_circle_outline,
                            size: 80,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Replays Yet',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Complete missions to save replays',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: _buildReplayList(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildReplayList() {
    final widgets = <Widget>[];
    final sortedStages = _allReplays.keys.toList()..sort();

    for (final stage in sortedStages) {
      final replays = _allReplays[stage]!;
      if (replays.isEmpty) continue;

      // Stage header
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Text(
                'STAGE $stage',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  color: AuroraTheme.cyan,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              if (replays.length > 1)
                TextButton.icon(
                  onPressed: () => _deleteAllReplaysForStage(stage),
                  icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                  label: const Text(
                    'Delete All',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      );

      // Replay cards
      for (int i = 0; i < replays.length; i++) {
        final replay = replays[i];
        widgets.add(_buildReplayCard(replay, stage, i));
        widgets.add(const SizedBox(height: 12));
      }
    }

    return widgets;
  }

  Widget _buildReplayCard(FlightRecording replay, int stage, int index) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');
    final successColor = replay.successful ? Colors.green : Colors.red;
    final successIcon = replay.successful ? Icons.check_circle : Icons.cancel;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1A).withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: successColor.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: successColor.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Icon(successIcon, color: successColor, size: 24),
              const SizedBox(width: 8),
              Text(
                replay.successful ? 'SUCCESSFUL' : 'FAILED',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: successColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => _deleteReplay(stage, index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Info
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Score: ${replay.finalScore.toInt()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Duration: ${replay.duration.toStringAsFixed(1)}s',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      dateFormat.format(replay.recordedAt),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: AuroraButton(
                  label: 'WATCH',
                  icon: Icons.play_arrow,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReplayViewerScreen(recording: replay),
                      ),
                    );
                  },
                  filled: true,
                  size: AuroraButtonSize.small,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AuroraButton(
                  label: 'STATS',
                  icon: Icons.bar_chart,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StatsDashboardScreen(recording: replay),
                      ),
                    );
                  },
                  filled: false,
                  size: AuroraButtonSize.small,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
