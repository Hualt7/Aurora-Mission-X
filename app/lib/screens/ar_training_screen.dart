import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../models/ar_trophy.dart';
import '../theme/aurora_theme.dart';
import '../services/sfx_service.dart';

class ArTrainingScreen extends StatefulWidget {
  const ArTrainingScreen({super.key});

  @override
  State<ArTrainingScreen> createState() => _ArTrainingScreenState();
}

class _ArTrainingScreenState extends State<ArTrainingScreen> {
  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARAnchorManager? _arAnchorManager;

  bool _isInitialized = false;
  bool _planesDetected = false;
  int _currentCheckpoint = 0;
  bool _courseStarted = false;
  final List<ArTrainingCheckpoint> _checkpoints = [];

  Timer? _distanceCheckTimer;
  vector.Vector3? _devicePosition;

  @override
  void initState() {
    super.initState();
    _initializeCheckpoints();
  }

  void _initializeCheckpoints() {
    // Predefined training course - checkpoints in a circle pattern
    final radius = 2.0;
    for (int i = 0; i < 5; i++) {
      final angle = (i / 5) * 2 * 3.14159;
      final x = radius * vector.cos(angle);
      final z = radius * vector.sin(angle);

      _checkpoints.add(
        ArTrainingCheckpoint(
          id: 'checkpoint_$i',
          title: 'Checkpoint ${i + 1}',
          instruction: i == 0
              ? 'Welcome! Walk to the first checkpoint'
              : i == 4
                  ? 'Final checkpoint! Complete the course!'
                  : 'Keep going! Navigate to checkpoint ${i + 1}',
          position: vector.Vector3(x, 0.5, z),
          order: i,
        ),
      );
    }
  }

  @override
  void dispose() {
    _distanceCheckTimer?.cancel();
    _arSessionManager?.dispose();
    super.dispose();
  }

  void _onARViewCreated(
    ARSessionManager arSessionManager,
    ARObjectManager arObjectManager,
    ARAnchorManager arAnchorManager,
    ARLocationManager arLocationManager,
  ) {
    _arSessionManager = arSessionManager;
    _arObjectManager = arObjectManager;
    _arAnchorManager = arAnchorManager;

    _arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      showWorldOrigin: false,
      handleTaps: false,
    );

    _arSessionManager!.onPlaneOrPointTap = (hitResults) async {
      if (!_courseStarted && hitResults.isNotEmpty) {
        _startCourse(hitResults.first);
      }
    };

    setState(() {
      _isInitialized = true;
    });

    // Start checking distance to checkpoints
    _distanceCheckTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _checkCheckpointProximity();
    });
  }

  Future<void> _startCourse(dynamic hitResult) async {
    setState(() {
      _courseStarted = true;
    });

    // Place all checkpoints relative to the tap point
    // In a real implementation, you'd use AR anchors and nodes
    SFXService().lightHaptic();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Training course started! Navigate to all checkpoints'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _checkCheckpointProximity() {
    if (!_courseStarted || _currentCheckpoint >= _checkpoints.length) return;

    // In a real implementation, you'd get the actual device position from ARKit/ARCore
    // For now, we'll simulate progress
    // _devicePosition would come from AR tracking

    // Simulated checkpoint completion logic
    // In production, calculate actual distance between device and checkpoint
  }

  void _completeCheckpoint() {
    if (_currentCheckpoint >= _checkpoints.length) return;

    setState(() {
      _checkpoints[_currentCheckpoint] = _checkpoints[_currentCheckpoint].copyWith(
        isCompleted: true,
      );
      _currentCheckpoint++;
    });

    SFXService().mediumHaptic();

    if (_currentCheckpoint >= _checkpoints.length) {
      _completeCourse();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Checkpoint complete! ${_checkpoints.length - _currentCheckpoint} remaining'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _completeCourse() {
    SFXService().successHaptic();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Course Complete!'),
        content: const Text(
          'Congratulations! You\'ve completed the AR training course.\n\n'
          'You\'ve earned a training trophy!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('FINISH'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // AR View
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
          ),

          // Top bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.black.withOpacity(0),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'AR TRAINING COURSE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Orbitron',
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                    if (_courseStarted)
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AuroraTheme.cyan.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AuroraTheme.cyan),
                        ),
                        child: Text(
                          'Checkpoint $_currentCheckpoint/${_checkpoints.length}',
                          style: const TextStyle(
                            color: AuroraTheme.cyan,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Current instruction
          if (_courseStarted && _currentCheckpoint < _checkpoints.length)
            Positioned(
              bottom: 200,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AuroraTheme.cyan.withOpacity(0.5)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _checkpoints[_currentCheckpoint].title,
                      style: const TextStyle(
                        color: AuroraTheme.cyan,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Orbitron',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _checkpoints[_currentCheckpoint].instruction,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

          // Start instructions
          if (!_courseStarted)
            Positioned(
              bottom: 100,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AuroraTheme.cyan),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.touch_app,
                      color: AuroraTheme.cyan,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tap a surface to place training course',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Walk around to detect surfaces, then tap to start',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

          // Checkpoint list (bottom sheet style)
          if (_courseStarted)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 150),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.9),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  border: Border(top: BorderSide(color: AuroraTheme.cyan.withOpacity(0.3))),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Checkpoints',
                      style: TextStyle(
                        color: AuroraTheme.cyan,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Orbitron',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _checkpoints.length,
                        itemBuilder: (context, index) {
                          final checkpoint = _checkpoints[index];
                          final isCurrent = index == _currentCheckpoint;
                          return Container(
                            width: 80,
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: checkpoint.isCompleted
                                  ? Colors.greenAccent.withOpacity(0.2)
                                  : isCurrent
                                      ? AuroraTheme.cyan.withOpacity(0.2)
                                      : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: checkpoint.isCompleted
                                    ? Colors.greenAccent
                                    : isCurrent
                                        ? AuroraTheme.cyan
                                        : Colors.white24,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  checkpoint.isCompleted
                                      ? Icons.check_circle
                                      : isCurrent
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                  color: checkpoint.isCompleted
                                      ? Colors.greenAccent
                                      : isCurrent
                                          ? AuroraTheme.cyan
                                          : Colors.white38,
                                  size: 32,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    color: checkpoint.isCompleted
                                        ? Colors.greenAccent
                                        : isCurrent
                                            ? AuroraTheme.cyan
                                            : Colors.white38,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Debug button to simulate checkpoint completion
          if (_courseStarted && _currentCheckpoint < _checkpoints.length)
            Positioned(
              bottom: 160,
              right: 16,
              child: FloatingActionButton(
                onPressed: _completeCheckpoint,
                backgroundColor: AuroraTheme.cyan,
                child: const Icon(Icons.check, color: Colors.black),
              ),
            ),
        ],
      ),
    );
  }
}
