import 'package:flutter/material.dart';
import '../widgets/aurora_button.dart';
import '../ui/spacing.dart';
import '../services/leaderboard_store.dart';
import '../models/leaderboard_entry.dart';

/// Dialog for saving a score to the leaderboard
class SaveScoreDialog extends StatefulWidget {
  final int stage;
  final double timeSeconds;
  final double landingSpeed;
  final double fuelRemaining;
  final VoidCallback? onSaved;

  const SaveScoreDialog({
    super.key,
    required this.stage,
    required this.timeSeconds,
    required this.landingSpeed,
    required this.fuelRemaining,
    this.onSaved,
  });

  @override
  State<SaveScoreDialog> createState() => _SaveScoreDialogState();
}

class _SaveScoreDialogState extends State<SaveScoreDialog> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Pre-fill with saved player name if available
    final savedName = LeaderboardStore.getPlayerName();
    if (savedName != null) {
      _nameController.text = savedName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _formatTime(double seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toStringAsFixed(3).padLeft(6, '0')}';
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final playerName = _nameController.text.trim();
      
      // Save player name for future use
      await LeaderboardStore.savePlayerName(playerName);

      // Create leaderboard entry
      final entry = LeaderboardEntry(
        playerName: playerName,
        stage: widget.stage,
        timeSeconds: widget.timeSeconds,
        landingSpeed: widget.landingSpeed,
        fuelRemaining: widget.fuelRemaining,
        timestamp: DateTime.now(),
        id: '${DateTime.now().millisecondsSinceEpoch}_${playerName.hashCode}',
      );

      // Add to leaderboard
      final madeLeaderboard = await LeaderboardStore.addEntry(entry);

      if (!mounted) return;

      // Get rank if made leaderboard
      final rank = madeLeaderboard 
          ? LeaderboardStore.getEntryRank(widget.stage, entry.id)
          : null;

      // Close dialog and show success message
      Navigator.of(context).pop();
      
      if (madeLeaderboard && rank != null) {
        _showSuccessSnackbar(rank);
      }

      widget.onSaved?.call();
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to save score: $e';
        _isSaving = false;
      });
    }
  }

  void _showSuccessSnackbar(int rank) {
    final rankText = _getRankText(rank);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '🏆 Score saved! You\'re ranked $rankText on Stage ${widget.stage}',
          style: const TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 13,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: const Color(0xFF00E0FF).withOpacity(0.9),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _getRankText(int rank) {
    if (rank == 1) return '1st';
    if (rank == 2) return '2nd';
    if (rank == 3) return '3rd';
    return '${rank}th';
  }

  void _handleSkip() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xE60A0F1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF00E0FF).withOpacity(0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E0FF).withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              const Text(
                '🏁 SAVE YOUR TIME',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Orbitron',
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              Gap.sm,

              // Stage info
              Text(
                'Stage ${widget.stage}',
                style: const TextStyle(
                  color: Color(0xFF00E0FF),
                  fontSize: 14,
                  fontFamily: 'Orbitron',
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w500,
                ),
              ),

              Gap.md,

              // Performance stats box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF00E0FF).withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    // Time (most important)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '⏱️ Time:',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                        Text(
                          _formatTime(widget.timeSeconds),
                          style: const TextStyle(
                            color: Color(0xFF00E0FF),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Orbitron',
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Landing speed
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '🎯 Landing:',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                        Text(
                          '${widget.landingSpeed.toStringAsFixed(1)} m/s',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Fuel remaining
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '⛽ Fuel:',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                        Text(
                          '${widget.fuelRemaining.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Gap.md,

              // Name input field
              TextFormField(
                controller: _nameController,
                enabled: !_isSaving,
                maxLength: 20,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'Orbitron',
                  letterSpacing: 0.5,
                ),
                decoration: InputDecoration(
                  labelText: 'Your Name',
                  labelStyle: TextStyle(
                    color: const Color(0xFF00E0FF).withOpacity(0.7),
                    fontFamily: 'Orbitron',
                    fontSize: 13,
                  ),
                  hintText: 'Enter your pilot name',
                  hintStyle: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontFamily: 'Orbitron',
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: const Color(0xFF00E0FF).withOpacity(0.3),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: const Color(0xFF00E0FF).withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Color(0xFF00E0FF),
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Colors.redAccent,
                    ),
                  ),
                  counterStyle: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontFamily: 'Orbitron',
                    fontSize: 10,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),

              Gap.sm,

              // Error message
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 11,
                      fontFamily: 'Orbitron',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: Opacity(
                      opacity: _isSaving ? 0.5 : 1.0,
                      child: AuroraButton(
                        label: 'SKIP',
                        onTap: _isSaving ? () {} : _handleSkip,
                        filled: false,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Opacity(
                      opacity: _isSaving ? 0.5 : 1.0,
                      child: AuroraButton(
                        label: _isSaving ? 'SAVING...' : 'SAVE SCORE',
                        onTap: _isSaving ? () {} : _handleSave,
                        filled: true,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

