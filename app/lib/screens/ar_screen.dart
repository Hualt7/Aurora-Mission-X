import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../models/ar_hotspot.dart';
import '../widgets/ar_hotspot_card.dart';
import '../widgets/ar_control_sheet.dart';
import '../services/sfx_service.dart';

class ArScreen extends StatefulWidget {
  const ArScreen({super.key});

  @override
  State<ArScreen> createState() => _ArScreenState();
}

class _ArScreenState extends State<ArScreen> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _planesDetected = false;
  bool _isScanning = true;
  final List<ArHotspot> _hotspots = [];
  ArHotspot? _selectedHotspot;
  
  // Motion tracking
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  double _deviceTilt = 0.0;
  double _deviceRotation = 0.0;
  
  // Simulated plane detection
  Timer? _planeDetectionTimer;
  int _scanProgress = 0;
  
  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _initializeSensors();
    _initializeDemoHotspots();
    _startPlaneDetection();
    
    // Show welcome dialog after a short delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        _showWelcomeDialog();
      }
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _accelerometerSubscription?.cancel();
    _gyroscopeSubscription?.cancel();
    _planeDetectionTimer?.cancel();
    super.dispose();
  }
  
  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _showError('No cameras available');
        return;
      }
      
      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      
      await _cameraController!.initialize();
      
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      _showError('Camera initialization failed: $e');
    }
  }
  
  void _initializeSensors() {
    // Track device orientation using accelerometer
    _accelerometerSubscription = accelerometerEventStream().listen(
      (AccelerometerEvent event) {
        setState(() {
          _deviceTilt = math.atan2(event.y, event.z) * 180 / math.pi;
        });
      },
    );
    
    // Track device rotation using gyroscope
    _gyroscopeSubscription = gyroscopeEventStream().listen(
      (GyroscopeEvent event) {
        setState(() {
          _deviceRotation += event.z * 0.1;
        });
      },
    );
  }
  
  void _startPlaneDetection() {
    _planeDetectionTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (timer) {
        if (!_isScanning) return;

        setState(() {
          _scanProgress += 10;
          if (_scanProgress >= 100 && !_planesDetected) {
            _planesDetected = true;
            _planeDetectionTimer?.cancel();
            SFXService().successHaptic();
          }
        });
      },
    );
  }
  
  /// Initialize demo hotspots for testing
  void _initializeDemoHotspots() {
    _hotspots.addAll([
      ArHotspot(
        id: 'landing_1',
        title: 'Primary Landing Zone',
        description: 'Safe landing area with optimal terrain conditions. '
            'Wind speed: 5 m/s. Surface: flat bedrock.',
        position: vector.Vector3(0, -1, -2),
        type: HotspotType.landingZone,
      ),
      ArHotspot(
        id: 'hazard_1',
        title: 'Boulder Field',
        description: 'Caution: Large boulders present. Avoid landing in this area. '
            'Minimum safe altitude: 100m.',
        position: vector.Vector3(-2, 0.5, -2),
        type: HotspotType.hazard,
      ),
      ArHotspot(
        id: 'waypoint_1',
        title: 'Navigation Waypoint Alpha',
        description: 'Intermediate checkpoint for approach vector alignment. '
            'Altitude: 500m.',
        position: vector.Vector3(2, 0.5, -2),
        type: HotspotType.waypoint,
      ),
      ArHotspot(
        id: 'objective_1',
        title: 'Mission Objective',
        description: 'Primary mission target. Deploy payload at this location. '
            'Precision required: ±2m.',
        position: vector.Vector3(0, 1.5, -3),
        type: HotspotType.objective,
      ),
      ArHotspot(
        id: 'info_1',
        title: 'Geological Survey Point',
        description: 'Area of scientific interest. Surface composition: '
            '60% basalt, 40% regolith.',
        position: vector.Vector3(1.5, -0.5, -2.5),
        type: HotspotType.info,
      ),
    ]);
  }

  void _addHotspotAtScreenCenter() {
    final newHotspot = ArHotspot(
      id: 'hotspot_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Custom Waypoint',
      description: 'User-defined point of interest',
      position: vector.Vector3(
        (_deviceRotation / 100).clamp(-2, 2),
        (_deviceTilt / 100).clamp(-2, 2),
        -2.5,
      ),
      type: HotspotType.waypoint,
    );

    setState(() {
      _hotspots.add(newHotspot);
    });

    SFXService().mediumHaptic();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Waypoint added at current position'),
        backgroundColor: Colors.cyanAccent,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _toggleScanning() {
    SFXService().lightHaptic();

    setState(() {
      _isScanning = !_isScanning;
    });

    if (_isScanning && !_planesDetected) {
      _scanProgress = 0;
      _startPlaneDetection();
    } else if (!_isScanning) {
      _planeDetectionTimer?.cancel();
    }
  }

  void _resetPlanes() {
    SFXService().mediumHaptic();

    setState(() {
      _planesDetected = false;
      _selectedHotspot = null;
      _scanProgress = 0;
      _isScanning = true;
    });

    _startPlaneDetection();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('AR environment reset'),
        backgroundColor: Colors.orangeAccent,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  List<ArHotspot> _getNearbyHotspots() {
    // In a real implementation, this would calculate distance from camera
    // For now, return up to 3 hotspots
    return _hotspots.take(3).toList();
  }
  
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildHotspotOverlay() {
    if (!_planesDetected || !_isCameraInitialized) return const SizedBox();

    return Stack(
      children: _hotspots.map((hotspot) {
        
        // Calculate position based on device orientation and hotspot position
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        
        // Improved 3D projection to 2D screen with better distribution
        final x = (screenWidth / 2) + (hotspot.position.x * 80) - (_deviceRotation * 3);
        final y = (screenHeight / 2) - (hotspot.position.y * 100) + (_deviceTilt * 2);
        
        return Positioned(
          left: x.clamp(20, screenWidth - 80),
          top: y.clamp(150, screenHeight - 350),
          child: GestureDetector(
            onTap: () {
              SFXService().lightHaptic();
              setState(() {
                _selectedHotspot = hotspot;
              });
            },
            child: _buildHotspotMarker(hotspot),
          ),
        );
      }).toList(),
    );
  }
  
  Widget _buildHotspotMarker(ArHotspot hotspot) {
    return Column(
      children: [
        // Pulsing marker
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.8, end: 1.2),
          duration: const Duration(seconds: 2),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(hotspot.type.colorValue).withOpacity(0.3),
                  border: Border.all(
                    color: Color(hotspot.type.colorValue),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(hotspot.type.colorValue).withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  _getIconForType(hotspot.type),
                  color: Color(hotspot.type.colorValue),
                  size: 30,
                ),
              ),
            );
          },
          onEnd: () {
            // Restart animation
            if (mounted) {
              setState(() {});
            }
          },
        ),
        const SizedBox(height: 8),
        // Label
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Color(hotspot.type.colorValue).withOpacity(0.5),
              width: 1,
            ),
          ),
          child: Text(
            hotspot.title,
            style: TextStyle(
              color: Color(hotspot.type.colorValue),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
  
  IconData _getIconForType(HotspotType type) {
    switch (type) {
      case HotspotType.landingZone:
        return Icons.flight_land;
      case HotspotType.hazard:
        return Icons.warning;
      case HotspotType.waypoint:
        return Icons.place;
      case HotspotType.objective:
        return Icons.star;
      case HotspotType.info:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Camera View
          if (_isCameraInitialized && _cameraController != null)
            SizedBox.expand(
              child: CameraPreview(_cameraController!),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF001122), Color(0xFF000033), Color(0xFF000011)],
                ),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.cyanAccent,
                ),
              ),
            ),
          
          // AR Hotspot overlays
          _buildHotspotOverlay(),
          
          // Top bar with title and back button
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
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'AR MODE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Orbitron',
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    // Info button
                    IconButton(
                      icon: const Icon(Icons.info_outline, color: Colors.cyanAccent),
                      onPressed: () => _showInfoDialog(),
                    ),
                    // Add waypoint button
                    if (_planesDetected)
                      IconButton(
                        icon: const Icon(Icons.add_location, color: Colors.greenAccent),
                        onPressed: _addHotspotAtScreenCenter,
                      ),
                  ],
                ),
              ),
            ),
          ),
          
          // Center crosshair for targeting
          if (_isScanning)
            Center(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.cyanAccent.withOpacity(0.6),
                    width: 2,
                  ),
                ),
                child: Stack(
                  children: [
                    // Horizontal line
                    Center(
                      child: Container(
                        width: 40,
                        height: 2,
                        color: Colors.cyanAccent.withOpacity(0.6),
                      ),
                    ),
                    // Vertical line
                    Center(
                      child: Container(
                        width: 2,
                        height: 40,
                        color: Colors.cyanAccent.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          // Status text
          if (!_planesDetected && _isScanning)
            Positioned(
              top: 120,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.orangeAccent.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          value: _scanProgress / 100,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.orangeAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Analyzing terrain... ${_scanProgress}%',
                        style: const TextStyle(
                          color: Colors.orangeAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          
          // Selected hotspot card
          if (_selectedHotspot != null)
            Positioned(
              bottom: 280,
              left: 8,
              right: 8,
              top: 120,
              child: Align(
                alignment: Alignment.center,
                child: ArHotspotCard(
                  hotspot: _selectedHotspot!,
                  onClose: () {
                    SFXService().lightHaptic();
                    setState(() => _selectedHotspot = null);
                  },
                  onNavigate: () {
                    SFXService().mediumHaptic();
                    // Navigate to hotspot functionality
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Navigating to ${_selectedHotspot!.title}'),
                        backgroundColor: Colors.cyanAccent.withOpacity(0.9),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ),
            ),
          
          // Control sheet
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: ArControlSheet(
                planesDetected: _planesDetected,
                hotspotCount: _hotspots.length,
                nearbyHotspots: _getNearbyHotspots(),
                isScanning: _isScanning,
                onToggleScanning: _toggleScanning,
                onResetPlanes: _resetPlanes,
                onHotspotSelected: (hotspot) {
                  setState(() {
                    _selectedHotspot = hotspot;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showWelcomeDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black.withOpacity(0.95),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.cyanAccent, width: 2),
        ),
        title: const Column(
          children: [
            Icon(
              Icons.explore,
              color: Colors.cyanAccent,
              size: 48,
            ),
            SizedBox(height: 12),
            Text(
              'MISSION RECON MODE',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontFamily: 'Orbitron',
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AR Mode lets you scout your landing site before the mission!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            Text(
              '🎯 WHAT YOU\'LL SEE:',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '• Landing zones (safe areas)',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '• Hazards to avoid (boulders, craters)',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '• Mission objectives & waypoints',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '• Geological points of interest',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 16),
            Text(
              '📱 HOW IT WORKS:',
              style: TextStyle(
                color: Colors.orangeAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Tilt and rotate your phone to look around the virtual terrain. Hotspots will move in 3D space as if they\'re really there!',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              backgroundColor: Colors.cyanAccent.withOpacity(0.2),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'START RECON',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black.withOpacity(0.9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.cyanAccent, width: 1),
        ),
        title: const Text(
          'AR MODE HELP',
          style: TextStyle(
            color: Colors.cyanAccent,
            fontFamily: 'Orbitron',
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🎯 PURPOSE',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Scout your lunar landing site before the mission. Identify safe zones, hazards, and objectives.',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 16),
            Text(
              '📱 CONTROLS',
              style: TextStyle(
                color: Colors.orangeAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '• Tilt/rotate phone to look around',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '• Tap hotspot markers for details',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '• Use + button to mark waypoints',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '• Select from nearby list below',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'GOT IT',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
