import 'package:flame/components.dart';
import '../models/flight_recording.dart';

/// Component that records flight data for replay
class FlightRecorder extends Component {
  FlightRecorder({
    required this.stage,
    required this.playerName,
    this.recordingInterval = 0.05, // Record at 20 FPS
  });

  final int stage;
  final String playerName;
  final double recordingInterval;

  bool _isRecording = false;
  double _elapsedTime = 0.0;
  double _lastRecordTime = 0.0;
  final List<FlightFrame> _frames = [];

  DateTime? _startTime;
  bool _successful = false;
  double _finalScore = 0.0;

  bool get isRecording => _isRecording;
  int get frameCount => _frames.length;

  /// Start recording
  void startRecording() {
    _isRecording = true;
    _elapsedTime = 0.0;
    _lastRecordTime = 0.0;
    _frames.clear();
    _startTime = DateTime.now();
    _successful = false;
    _finalScore = 0.0;
  }

  /// Stop recording and finalize
  void stopRecording({required bool successful, required double finalScore}) {
    _isRecording = false;
    _successful = successful;
    _finalScore = finalScore;
  }

  /// Record a frame
  void recordFrame({
    required Vector2 position,
    required Vector2 velocity,
    required double angle,
    required double fuel,
    required bool thrustPressed,
    required bool leftPressed,
    required bool rightPressed,
  }) {
    if (!_isRecording) return;

    _frames.add(FlightFrame(
      timestamp: _elapsedTime,
      position: position.clone(),
      velocity: velocity.clone(),
      angle: angle,
      fuel: fuel,
      thrustPressed: thrustPressed,
      leftPressed: leftPressed,
      rightPressed: rightPressed,
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_isRecording) {
      _elapsedTime += dt;
    }
  }

  /// Get the completed recording
  FlightRecording? getRecording() {
    if (_frames.isEmpty || _startTime == null) return null;

    return FlightRecording(
      stage: stage,
      recordedAt: _startTime!,
      duration: _elapsedTime,
      frames: List.from(_frames),
      successful: _successful,
      finalScore: _finalScore,
      playerName: playerName,
    );
  }

  /// Clear recorded data
  void clear() {
    _frames.clear();
    _elapsedTime = 0.0;
    _lastRecordTime = 0.0;
    _isRecording = false;
  }

  /// Check if it's time to record a new frame
  bool shouldRecordFrame() {
    if (!_isRecording) return false;
    if (_elapsedTime - _lastRecordTime >= recordingInterval) {
      _lastRecordTime = _elapsedTime;
      return true;
    }
    return false;
  }
}
