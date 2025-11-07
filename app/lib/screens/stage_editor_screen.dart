import 'package:flutter/material.dart';
import '../models/mission_config.dart';
import '../models/custom_mission.dart';
import '../services/custom_mission_service.dart';
import '../services/firestore_service.dart';
import '../theme/aurora_theme.dart';
import '../widgets/aurora_button.dart';
import 'game_screen.dart';
import '../routes/fade_route.dart';

class StageEditorScreen extends StatefulWidget {
  final CustomMission? existingMission; // For editing

  const StageEditorScreen({super.key, this.existingMission});

  @override
  State<StageEditorScreen> createState() => _StageEditorScreenState();
}

class _StageEditorScreenState extends State<StageEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Mission parameters
  double _gravity = 200.0;
  double _startingFuel = 100.0;
  double _windX = 0.0;
  bool _nightMode = false;
  bool _hazardsEnabled = false;
  double _maxLandingSpeed = 140.0;
  double _maxTimeSeconds = 30.0;

  // Position parameters
  double? _startX;
  double? _startY;
  double? _landingPadX;
  double? _landingPadY;

  // Moving pad
  bool _movingPad = false;
  double _movingPadSpeed = 50.0;
  double _movingPadRange = 100.0;

  bool _isPublic = true;
  List<String> _tags = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingMission != null) {
      _loadExistingMission();
    }
  }

  void _loadExistingMission() {
    final mission = widget.existingMission!;
    _titleController.text = mission.title;
    _descriptionController.text = mission.description;
    _gravity = mission.config.gravity;
    _startingFuel = mission.config.startingFuel;
    _windX = mission.config.windX;
    _nightMode = mission.config.nightMode;
    _hazardsEnabled = mission.config.hazardsEnabled;
    _maxLandingSpeed = mission.config.maxLandingSpeed;
    _maxTimeSeconds = mission.config.maxTimeSeconds;
    _startX = mission.config.startX;
    _startY = mission.config.startY;
    _landingPadX = mission.config.landingPadX;
    _landingPadY = mission.config.landingPadY;
    _movingPad = mission.config.movingPad;
    _movingPadSpeed = mission.config.movingPadSpeed;
    _movingPadRange = mission.config.movingPadRange;
    _isPublic = mission.isPublic;
    _tags = List.from(mission.tags);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveMission() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final userId = await FirestoreService.getCurrentUserId();
    final userName = await FirestoreService.getCurrentUserName();

    if (userId == null || userName == null) {
      _showMessage('Please sign in to save missions');
      setState(() => _saving = false);
      return;
    }

    final config = MissionConfig(
      stage: 99, // Custom missions use stage 99
      title: _titleController.text,
      objective: _descriptionController.text,
      gravity: _gravity,
      startingFuel: _startingFuel,
      windX: _windX,
      nightMode: _nightMode,
      hazardsEnabled: _hazardsEnabled,
      maxLandingSpeed: _maxLandingSpeed,
      maxTimeSeconds: _maxTimeSeconds,
      startX: _startX,
      startY: _startY,
      landingPadX: _landingPadX,
      landingPadY: _landingPadY,
      movingPad: _movingPad,
      movingPadSpeed: _movingPadSpeed,
      movingPadRange: _movingPadRange,
    );

    final customMission = CustomMission(
      id: widget.existingMission?.id ?? '',
      creatorId: userId,
      creatorName: userName,
      title: _titleController.text,
      description: _descriptionController.text,
      config: config,
      createdAt: widget.existingMission?.createdAt ?? DateTime.now(),
      tags: _tags,
      isPublic: _isPublic,
    );

    final missionId = await CustomMissionService.saveMission(customMission);

    setState(() => _saving = false);

    if (missionId != null) {
      _showMessage('Mission saved successfully!');
      Navigator.pop(context, true);
    } else {
      _showMessage('Failed to save mission');
    }
  }

  void _testMission() {
    final config = MissionConfig(
      stage: 99,
      title: _titleController.text.isEmpty ? 'Test Mission' : _titleController.text,
      objective: _descriptionController.text.isEmpty ? 'Test your creation!' : _descriptionController.text,
      gravity: _gravity,
      startingFuel: _startingFuel,
      windX: _windX,
      nightMode: _nightMode,
      hazardsEnabled: _hazardsEnabled,
      maxLandingSpeed: _maxLandingSpeed,
      maxTimeSeconds: _maxTimeSeconds,
      startX: _startX,
      startY: _startY,
      landingPadX: _landingPadX,
      landingPadY: _landingPadY,
      movingPad: _movingPad,
      movingPadSpeed: _movingPadSpeed,
      movingPadRange: _movingPadRange,
    );

    Navigator.push(
      context,
      FadeRoute(page: GameScreen(mission: config)),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A0F1A), Color(0xFF111827)],
          ),
        ),
        child: SafeArea(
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
                    const Text(
                      'STAGE EDITOR',
                      style: TextStyle(
                        color: AuroraTheme.cyan,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Orbitron',
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.play_arrow, color: Colors.greenAccent),
                      onPressed: _testMission,
                      tooltip: 'Test Mission',
                    ),
                  ],
                ),
              ),

              // Form
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSection('Basic Info', [
                          TextFormField(
                            controller: _titleController,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration('Mission Title'),
                            validator: (value) =>
                                value?.isEmpty ?? true ? 'Required' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _descriptionController,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration('Description'),
                            maxLines: 3,
                            validator: (value) =>
                                value?.isEmpty ?? true ? 'Required' : null,
                          ),
                        ]),

                        _buildSection('Physics', [
                          _buildSlider('Gravity', _gravity, 50, 400, (value) {
                            setState(() => _gravity = value);
                          }),
                          _buildSlider('Starting Fuel', _startingFuel, 20, 500, (value) {
                            setState(() => _startingFuel = value);
                          }),
                          _buildSlider('Wind Force', _windX, -100, 100, (value) {
                            setState(() => _windX = value);
                          }),
                        ]),

                        _buildSection('Difficulty', [
                          _buildSlider('Max Landing Speed', _maxLandingSpeed, 50, 200, (value) {
                            setState(() => _maxLandingSpeed = value);
                          }),
                          _buildSlider('Time Limit (seconds)', _maxTimeSeconds, 10, 120, (value) {
                            setState(() => _maxTimeSeconds = value);
                          }),
                        ]),

                        _buildSection('Environment', [
                          SwitchListTile(
                            title: const Text('Night Mode', style: TextStyle(color: Colors.white)),
                            value: _nightMode,
                            onChanged: (value) => setState(() => _nightMode = value),
                            activeColor: AuroraTheme.cyan,
                          ),
                          SwitchListTile(
                            title: const Text('Hazards Enabled', style: TextStyle(color: Colors.white)),
                            value: _hazardsEnabled,
                            onChanged: (value) => setState(() => _hazardsEnabled = value),
                            activeColor: AuroraTheme.cyan,
                          ),
                        ]),

                        _buildSection('Positioning (Optional)', [
                          _buildNullableSlider('Start X Position', _startX, 0.1, 0.9, (value) {
                            setState(() => _startX = value);
                          }),
                          _buildNullableSlider('Start Y Position', _startY, 0.1, 0.9, (value) {
                            setState(() => _startY = value);
                          }),
                          _buildNullableSlider('Landing Pad X', _landingPadX, 0.1, 0.9, (value) {
                            setState(() => _landingPadX = value);
                          }),
                          _buildNullableSlider('Landing Pad Y', _landingPadY, 0.1, 0.9, (value) {
                            setState(() => _landingPadY = value);
                          }),
                          const Text(
                            'Leave empty for default center position',
                            style: TextStyle(color: Colors.white60, fontSize: 12),
                          ),
                        ]),

                        _buildSection('Moving Pad', [
                          SwitchListTile(
                            title: const Text('Enable Moving Pad', style: TextStyle(color: Colors.white)),
                            value: _movingPad,
                            onChanged: (value) => setState(() => _movingPad = value),
                            activeColor: AuroraTheme.cyan,
                          ),
                          if (_movingPad) ...[
                            _buildSlider('Movement Speed', _movingPadSpeed, 10, 150, (value) {
                              setState(() => _movingPadSpeed = value);
                            }),
                            _buildSlider('Movement Range', _movingPadRange, 50, 300, (value) {
                              setState(() => _movingPadRange = value);
                            }),
                          ],
                        ]),

                        _buildSection('Sharing', [
                          SwitchListTile(
                            title: const Text('Make Public', style: TextStyle(color: Colors.white)),
                            subtitle: const Text(
                              'Allow other players to discover and play',
                              style: TextStyle(color: Colors.white60, fontSize: 12),
                            ),
                            value: _isPublic,
                            onChanged: (value) => setState(() => _isPublic = value),
                            activeColor: AuroraTheme.cyan,
                          ),
                        ]),

                        const SizedBox(height: 24),

                        // Action buttons
                        Row(
                          children: [
                            Expanded(
                              child: AuroraButton(
                                label: 'TEST',
                                onTap: _testMission,
                                style: AuroraButtonStyle.outline,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: AuroraButton(
                                label: _saving ? 'SAVING...' : 'SAVE MISSION',
                                onTap: _saving ? null : _saveMission,
                                style: AuroraButtonStyle.filled,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AuroraTheme.cyan,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Orbitron',
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70)),
            Text(
              value.toStringAsFixed(0),
              style: const TextStyle(
                color: AuroraTheme.cyan,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: AuroraTheme.cyan,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildNullableSlider(
    String label,
    double? value,
    double min,
    double max,
    Function(double?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70)),
            Row(
              children: [
                if (value != null)
                  Text(
                    value.toStringAsFixed(2),
                    style: const TextStyle(
                      color: AuroraTheme.cyan,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    value == null ? Icons.add_circle_outline : Icons.clear,
                    color: AuroraTheme.cyan,
                    size: 20,
                  ),
                  onPressed: () {
                    if (value == null) {
                      onChanged((min + max) / 2);
                    } else {
                      onChanged(null);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
        if (value != null)
          Slider(
            value: value,
            min: min,
            max: max,
            activeColor: AuroraTheme.cyan,
            onChanged: onChanged,
          ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AuroraTheme.cyan),
      ),
      errorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.redAccent),
      ),
    );
  }
}
