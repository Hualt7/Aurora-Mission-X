import 'package:flutter/material.dart';
import '../models/coop_config.dart';
import '../models/mission_config.dart';
import '../data/missions.dart';
import '../routes/fade_route.dart';
import '../widgets/starfield_background.dart';
import '../widgets/glass_button.dart';
import '../theme/aurora_theme.dart';
import '../ui/spacing.dart';
import 'coop_game_screen.dart';

class CoopSetupScreen extends StatefulWidget {
  const CoopSetupScreen({super.key});

  @override
  State<CoopSetupScreen> createState() => _CoopSetupScreenState();
}

class _CoopSetupScreenState extends State<CoopSetupScreen> {
  CoopControlSplit _selectedSplit = CoopControlSplit.thrustAndRotation;
  int _selectedStage = 1;
  String _player1Name = 'Player 1';
  String _player2Name = 'Player 2';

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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: AuroraTheme.cyan),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'CO-OP MODE',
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

                  Gap.lg,

                  // Scrollable content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Description
                          Text(
                            'Team up with a friend! Coordinate your controls to land safely together.',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          Gap.lg,

                          // Control Split Selection
                          _buildSectionHeader('Control Split'),
                          Gap.sm,
                          ...CoopControlSplit.values.map((split) =>
                              _buildControlSplitOption(split)),

                          Gap.lg,

                          // Stage Selection
                          _buildSectionHeader('Stage'),
                          Gap.sm,
                          _buildStageSelector(),

                          Gap.lg,

                          // Player Names
                          _buildSectionHeader('Player Names'),
                          Gap.sm,
                          _buildNameInput(
                            label: 'Player 1',
                            value: _player1Name,
                            color: const Color(0xFF00E0FF),
                            onChanged: (value) => setState(() => _player1Name = value),
                          ),
                          Gap.sm,
                          _buildNameInput(
                            label: 'Player 2',
                            value: _player2Name,
                            color: const Color(0xFFFF1493),
                            onChanged: (value) => setState(() => _player2Name = value),
                          ),

                          Gap.xl,

                          // Start button
                          GlassButton(
                            label: 'START CO-OP MISSION',
                            icon: Icons.rocket_launch,
                            filled: true,
                            gradientColors: const [
                              Color(0xFF00E0FF),
                              Color(0xFFFF1493),
                            ],
                            onTap: _startCoopMission,
                          ),

                          Gap.lg,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'Orbitron',
        color: AuroraTheme.cyan,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildControlSplitOption(CoopControlSplit split) {
    final isSelected = _selectedSplit == split;

    return GestureDetector(
      onTap: () => setState(() => _selectedSplit = split),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0F1A).withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AuroraTheme.cyan
                : Colors.white.withOpacity(0.2),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AuroraTheme.cyan.withOpacity(0.3),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Radio indicator
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AuroraTheme.cyan : Colors.white54,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: AuroraTheme.cyan,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    CoopConfig.getControlSplitName(split),
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      color: isSelected ? AuroraTheme.cyan : Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CoopConfig.getControlSplitDescription(split),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1A).withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Stage:',
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: Colors.white,
              fontSize: 15,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                color: AuroraTheme.cyan,
                onPressed: _selectedStage > 1
                    ? () => setState(() => _selectedStage--)
                    : null,
              ),
              Container(
                width: 60,
                alignment: Alignment.center,
                child: Text(
                  _selectedStage.toString(),
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    color: AuroraTheme.cyan,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                color: AuroraTheme.cyan,
                onPressed: _selectedStage < 14
                    ? () => setState(() => _selectedStage++)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNameInput({
    required String label,
    required String value,
    required Color color,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1A).withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Text(
            '$label:',
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: value)
                ..selection = TextSelection.fromPosition(
                  TextPosition(offset: value.length),
                ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: onChanged,
              maxLength: 15,
              buildCounter: (context,
                      {required currentLength, required isFocused, maxLength}) =>
                  null,
            ),
          ),
        ],
      ),
    );
  }

  void _startCoopMission() {
    // Get mission config for selected stage
    final mission = getMissionForStage(_selectedStage);

    // Create co-op config
    final coopConfig = CoopConfig(
      controlSplit: _selectedSplit,
      player1Name: _player1Name.isEmpty ? 'Player 1' : _player1Name,
      player2Name: _player2Name.isEmpty ? 'Player 2' : _player2Name,
      turnDuration: _selectedSplit == CoopControlSplit.alternatingTurns ? 10.0 : null,
    );

    // Navigate to co-op game screen
    pushFade(
      context,
      CoopGameScreen(
        mission: mission,
        coopConfig: coopConfig,
      ),
    );
  }
}
