import 'dart:ui';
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
  double currentTime = 0.0;
  int currentFrameIndex = 0;
  bool isPlaying = false;
  double playbackSpeed = 1.0;

  // Notifiers for UI
  final ValueNotifier<double> progressNotifier = ValueNotifier(0.0);
  final ValueNotifier<Set<String>> currentInputsNotifier = ValueNotifier({});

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

    // Create lander
    lander = RectangleComponent(
      position: Vector2.zero(),
      size: Vector2(40, 40),
      paint: Paint()..color = const Color(0xFFFFFFFF),
    );
    add(lander);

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
      paint: Paint()
        ..shader = Gradient.linear(
          const Offset(0, 0),
          Offset(0, landingPadHeight),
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
    currentTime += dt * playbackSpeed;

    // Find current frame
    while (currentFrameIndex < recording.frames.length - 1 &&
        recording.frames[currentFrameIndex + 1].timestamp <= currentTime) {
      currentFrameIndex++;
      _applyFrame(recording.frames[currentFrameIndex]);
    }

    // Update progress
    progressNotifier.value = currentTime / recording.duration;

    // Check if replay finished
    if (currentTime >= recording.duration) {
      isPlaying = false;
      currentTime = recording.duration;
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
  void render(Canvas canvas) {
    // Background
    final bgPaint = Paint()..color = const Color(0xFF000010);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    // Ground
    final groundPaint = Paint()..color = const Color(0xFF2B2B33);
    canvas.drawRect(
      Rect.fromLTWH(0, groundY, size.x, groundHeight),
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
    currentTime = 0.0;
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
