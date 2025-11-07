import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../models/flight_recording.dart';
import '../models/mission_config.dart';
import '../data/missions.dart';

class ReplayGame extends FlameGame {
  ReplayGame({required this.recording});

  final FlightRecording recording;
  late final MissionConfig mission;

  // Replay state
  double _currentPlaybackTime = 0.0;
  int currentFrameIndex = 0;
  bool isPlaying = false;
  double playbackSpeed = 1.0;

  double get currentPlaybackTime => _currentPlaybackTime;

  // Notifiers for UI
  final ValueNotifier<double> progressNotifier = ValueNotifier(0.0);
  final ValueNotifier<Set<String>> currentInputsNotifier = ValueNotifier(<String>{});

  // Components
  late PositionComponent lander;
  late RectangleComponent landingPad;
  late TextComponent infoText;

  final double landingPadWidth = 80;
  final double landingPadHeight = 20;
  final double groundHeight = 60.0;
  final double uiControlHeight = 120.0;
  double groundY = 0;

  @override
  Future<void> onLoad() async {
    // Get mission config for this stage
    mission = missions[recording.stage - 1];

    // Calculate layout
    groundY = size.y - uiControlHeight - groundHeight;

    // Create lander (cyan with visible border)
    lander = RectangleComponent(
      position: Vector2.zero(),
      size: Vector2(40, 40),
      paint: ui.Paint()
        ..color = const Color(0xFF00E0FF)
        ..style = ui.PaintingStyle.fill,
    );
    add(lander);

    // Add border/outline for better visibility (as child of lander)
    final landerBorder = RectangleComponent(
      position: Vector2.zero(),
      size: Vector2(40, 40),
      paint: ui.Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    lander.add(landerBorder);

    // Create landing pad
    final double padX = mission.landingPadX != null
        ? (size.x * mission.landingPadX!) - landingPadWidth / 2
        : size.x / 2 - landingPadWidth / 2;

    final double padY = mission.landingPadY != null
        ? size.y * mission.landingPadY!
        : groundY - landingPadHeight;

    landingPad = RectangleComponent(
      position: Vector2(padX, padY),
      size: Vector2(landingPadWidth, landingPadHeight),
      paint: ui.Paint()
        ..shader = ui.Gradient.linear(
          const ui.Offset(0, 0),
          ui.Offset(0, landingPadHeight),
          const [
            Color(0xFF00E0FF), // cyan glow edge
            Color(0xFF003B47), // darker inner core
          ],
        ),
    );
    add(landingPad);

    // Info text
    infoText = TextComponent(
      text: '',
      position: Vector2(16, 16),
      textRenderer: TextPaint(
        style: const TextStyle(
          fontFamily: 'Orbitron',
          color: Color(0xFF00E0FF),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
    add(infoText);

    // Start at first frame
    if (recording.frames.isNotEmpty) {
      _applyFrame(recording.frames.first);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!isPlaying || recording.frames.isEmpty) return;

    // Advance time with playback speed
    _currentPlaybackTime += dt * playbackSpeed;

    // Find current frame
    while (currentFrameIndex < recording.frames.length - 1 &&
        recording.frames[currentFrameIndex + 1].timestamp <= _currentPlaybackTime) {
      currentFrameIndex++;
      _applyFrame(recording.frames[currentFrameIndex]);
    }

    // Update progress
    progressNotifier.value = _currentPlaybackTime / recording.duration;

    // Check if replay finished
    if (_currentPlaybackTime >= recording.duration) {
      isPlaying = false;
      _currentPlaybackTime = recording.duration;
      progressNotifier.value = 1.0;
    }

    // Update info text
    infoText.text = 'Frame: $currentFrameIndex / ${recording.frames.length}';
  }

  void _applyFrame(FlightFrame frame) {
    // Update lander position and rotation
    lander.position = frame.position.clone();
    lander.angle = frame.angle;

    // Update current inputs for UI
    final inputs = <String>{};
    if (frame.thrustPressed) inputs.add('thrust');
    if (frame.leftPressed) inputs.add('left');
    if (frame.rightPressed) inputs.add('right');
    currentInputsNotifier.value = inputs;
  }

  @override
  void render(ui.Canvas canvas) {
    // Background
    final bgPaint = ui.Paint()..color = const Color(0xFF000010);
    canvas.drawRect(ui.Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    // Ground
    final groundPaint = ui.Paint()..color = const Color(0xFF2B2B33);
    canvas.drawRect(
      ui.Rect.fromLTWH(0, groundY, size.x, groundHeight),
      groundPaint,
    );

    // Render components
    super.render(canvas);
  }

  void play() {
    isPlaying = true;
  }

  void pause() {
    isPlaying = false;
  }

  void restart() {
    _currentPlaybackTime = 0.0;
    currentFrameIndex = 0;
    progressNotifier.value = 0.0;
    if (recording.frames.isNotEmpty) {
      _applyFrame(recording.frames.first);
    }
    isPlaying = true;
  }

  void setPlaybackSpeed(double speed) {
    playbackSpeed = speed;
  }
}
