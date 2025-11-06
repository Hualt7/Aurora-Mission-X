import 'package:flutter/material.dart';
import '../theme/aurora_theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/glass_button.dart';
import '../models/practice_config.dart';
import '../models/mission_config.dart';
import '../data/missions.dart';
import 'game_screen.dart';

class PracticeModeScreen extends StatefulWidget {
  const PracticeModeScreen({super.key});

  @override
  State<PracticeModeScreen> createState() => _PracticeModeScreenState();
}

class _PracticeModeScreenState extends State<PracticeModeScreen> {
  double _gravityMultiplier = 1.0;
  double _windMultiplier = 1.0;
  bool _unlimitedFuel = false;
  bool _invincibilityMode = false;
  int _selectedStage = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AuroraBackground(),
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
                      Text(
                        'PRACTICE MODE',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AuroraTheme.cyan,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                      ),
                    ],
                  ),
                ),

                // Settings Panel
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Stage Selection
                        _buildSectionTitle('SELECT STAGE'),
                        const SizedBox(height: 12),
                        _buildStageSelector(),
                        const SizedBox(height: 24),

                        // Gravity Control
                        _buildSectionTitle('GRAVITY'),
                        _buildSlider(
                          value: _gravityMultiplier,
                          min: 0.5,
                          max: 2.0,
                          label: '${(_gravityMultiplier * 100).toInt()}%',
                          onChanged: (v) => setState(() => _gravityMultiplier = v),
                        ),
                        const SizedBox(height: 16),

                        // Wind Control
                        _buildSectionTitle('WIND'),
                        _buildSlider(
                          value: _windMultiplier,
                          min: -1.0,
                          max: 2.0,
                          label: _windMultiplier == 0
                              ? 'OFF'
                              : '${(_windMultiplier * 100).toInt()}%',
                          onChanged: (v) => setState(() => _windMultiplier = v),
                        ),
                        const SizedBox(height: 16),

                        // Toggle Switches
                        _buildSectionTitle('OPTIONS'),
                        const SizedBox(height: 12),
                        _buildToggle(
                          'Unlimited Fuel',
                          _unlimitedFuel,
                          (v) => setState(() => _unlimitedFuel = v),
                        ),
                        const SizedBox(height: 8),
                        _buildToggle(
                          'Invincibility Mode',
                          _invincibilityMode,
                          (v) => setState(() => _invincibilityMode = v),
                        ),
                        const SizedBox(height: 24),

                        // Preset Buttons
                        _buildSectionTitle('PRESETS'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _buildPresetButton('EASY', PracticeConfig.easy)),
                            const SizedBox(width: 8),
                            Expanded(child: _buildPresetButton('STANDARD', PracticeConfig.standard)),
                            const SizedBox(width: 8),
                            Expanded(child: _buildPresetButton('HARD', PracticeConfig.hard)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildPresetButton('SANDBOX', PracticeConfig.sandbox),
                        const SizedBox(height: 32),

                        // Launch Button
                        GlassButton(
                          onPressed: _launchPractice,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Text(
                              'LAUNCH PRACTICE',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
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
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AuroraTheme.cyan,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildStageSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            'Stage $_selectedStage: ${missions[_selectedStage - 1].title}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Slider(
            value: _selectedStage.toDouble(),
            min: 1,
            max: missions.length.toDouble(),
            divisions: missions.length - 1,
            activeColor: AuroraTheme.cyan,
            inactiveColor: AuroraTheme.cyan.withOpacity(0.3),
            onChanged: (v) => setState(() => _selectedStage = v.toInt()),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider({
    required double value,
    required double min,
    required double max,
    required String label,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            activeColor: AuroraTheme.cyan,
            inactiveColor: AuroraTheme.cyan.withOpacity(0.3),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildToggle(String label, bool value, ValueChanged<bool> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          Switch(
            value: value,
            activeColor: AuroraTheme.cyan,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildPresetButton(String label, PracticeConfig preset) {
    return GlassButton(
      onPressed: () => _applyPreset(preset),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  void _applyPreset(PracticeConfig preset) {
    setState(() {
      _gravityMultiplier = preset.gravityMultiplier;
      _windMultiplier = preset.windMultiplier;
      _unlimitedFuel = preset.unlimitedFuel;
      _invincibilityMode = preset.invincibilityMode;
    });
  }

  void _launchPractice() {
    final config = PracticeConfig(
      gravityMultiplier: _gravityMultiplier,
      windMultiplier: _windMultiplier,
      unlimitedFuel: _unlimitedFuel,
      invincibilityMode: _invincibilityMode,
    );

    final mission = missions[_selectedStage - 1];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(
          mission: mission,
          practiceConfig: config,
        ),
      ),
    );
  }
}
