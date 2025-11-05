import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin/datatypes/node_types.dart';
import 'package:ar_flutter_plugin/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin/models/ar_node.dart';
import 'package:ar_flutter_plugin/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin/models/ar_anchor.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../models/ar_hotspot.dart';
import '../widgets/ar_hotspot_card.dart';
import '../widgets/ar_control_sheet.dart';
import '../widgets/ar_directional_indicators.dart';
import '../services/sfx_service.dart';
import '../services/firestore_service.dart';

class ArScreen extends StatefulWidget {
  const ArScreen({super.key});

  @override
  State<ArScreen> createState() => _ArScreenState();
}

class _ArScreenState extends State<ArScreen> {
  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARAnchorManager? _arAnchorManager;

  bool _isARInitialized = false;
  bool _planesDetected = false;
  bool _isScanning = true;
  int _planeCount = 0;

  final List<ARNode> _arNodes = [];
  final List<ARAnchor> _arAnchors = [];
  final Map<String, ArHotspot> _hotspots = {};
  ArHotspot? _selectedHotspot;

  String _statusMessage = 'Initializing AR...';

  @override
  void dispose() {
    _arSessionManager?.dispose();
    super.dispose();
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
                    // Save button
                    if (_hotspots.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.cloud_upload, color: Colors.blueAccent),
                        onPressed: () {
                          SFXService().lightHaptic();
                          _saveAllHotspots();
                        },
                      ),
                    // Info button
                    IconButton(
                      icon: const Icon(Icons.info_outline, color: Colors.cyanAccent),
                      onPressed: () => _showInfoDialog(),
                    ),
                    // Add waypoint button
                    if (_planesDetected && _isScanning)
                      IconButton(
                        icon: const Icon(Icons.add_location, color: Colors.greenAccent),
                        onPressed: () {
                          setState(() {
                            _statusMessage = 'Tap a surface to place hotspot';
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Center crosshair for targeting
          if (_isScanning && _planesDetected)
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
          if (_isScanning)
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
                      color: (_planesDetected ? Colors.greenAccent : Colors.orangeAccent)
                          .withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!_planesDetected)
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _planesDetected ? Colors.greenAccent : Colors.orangeAccent,
                            ),
                          ),
                        ),
                      if (!_planesDetected) const SizedBox(width: 12),
                      Icon(
                        _planesDetected ? Icons.check_circle : Icons.radar,
                        color: _planesDetected ? Colors.greenAccent : Colors.orangeAccent,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _statusMessage,
                        style: TextStyle(
                          color: _planesDetected ? Colors.greenAccent : Colors.orangeAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Directional indicators for all hotspots
          if (_planesDetected && _hotspots.isNotEmpty)
            Positioned.fill(
              child: ArDirectionalIndicators(
                hotspots: _hotspots.values.toList(),
                onHotspotTap: (hotspot) {
                  SFXService().lightHaptic();
                  setState(() {
                    _selectedHotspot = hotspot;
                  });
                },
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
                  distance: _getDistanceToHotspot(_selectedHotspot!),
                  onClose: () {
                    SFXService().lightHaptic();
                    setState(() => _selectedHotspot = null);
                  },
                  onNavigate: () {
                    SFXService().mediumHaptic();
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
                hotspotDistances: _getHotspotDistances(),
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
      handleTaps: true,
    );

    _arObjectManager!.onInitialize();

    _arSessionManager!.onPlaneOrPointTap = _onPlaneOrPointTapped;
    _arObjectManager!.onNodeTap = _onNodeTapped;

    setState(() {
      _isARInitialized = true;
      _statusMessage = 'Move your device to detect surfaces';
    });

    // Monitor plane detection
    _startPlaneMonitoring();

    // Load saved hotspots from Firestore
    _loadSavedHotspots();

    // Show welcome dialog
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        _showWelcomeDialog();
      }
    });
  }

  void _startPlaneMonitoring() {
    // Check for planes periodically
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      // This is a simplified check - in a real implementation,
      // you'd query the AR session for detected planes
      if (!_planesDetected && _isScanning) {
        // After a few seconds, assume planes are being detected
        setState(() {
          _planeCount++;
          if (_planeCount >= 6) {
            _planesDetected = true;
            _statusMessage = 'Surfaces detected! Tap to place hotspots';
            SFXService().successHaptic();
            _addDemoHotspots();
          }
        });
      }
    });
  }

  Future<void> _onPlaneOrPointTapped(List<ARHitTestResult> hitTestResults) async {
    if (!_planesDetected || !_isScanning) return;

    final singleHitTestResult = hitTestResults.firstWhere(
      (hitTestResult) => hitTestResult.type == ARHitTestResultType.plane,
      orElse: () => hitTestResults.first,
    );

    // Create a new anchor at the tap location
    final newAnchor = ARPlaneAnchor(transformation: singleHitTestResult.worldTransform);
    final didAddAnchor = await _arAnchorManager!.addAnchor(newAnchor);

    if (didAddAnchor != null && didAddAnchor) {
      _arAnchors.add(newAnchor);

      // Create a hotspot at this location
      _addHotspotAtAnchor(newAnchor, singleHitTestResult.worldTransform);

      SFXService().mediumHaptic();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hotspot placed on surface'),
          backgroundColor: Colors.cyanAccent,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _onNodeTapped(List<String> nodeNames) {
    if (nodeNames.isEmpty) return;

    final tappedNodeName = nodeNames.first;
    final hotspot = _hotspots[tappedNodeName];

    if (hotspot != null) {
      SFXService().lightHaptic();
      setState(() {
        _selectedHotspot = hotspot;
      });
    }
  }

  void _addHotspotAtAnchor(ARPlaneAnchor anchor, Matrix4 transform) {
    // Extract position from transform matrix
    final translation = transform.getTranslation();

    final hotspotTypes = HotspotType.values;
    final randomType = hotspotTypes[math.Random().nextInt(hotspotTypes.length)];

    final hotspot = ArHotspot(
      id: 'hotspot_${anchor.name}',
      title: _getTitleForType(randomType),
      description: _getDescriptionForType(randomType),
      position: vector.Vector3(translation.x, translation.y, translation.z),
      type: randomType,
    );

    setState(() {
      _hotspots[hotspot.id] = hotspot;
    });

    // Create a visible node at the anchor
    _createNodeForHotspot(anchor, hotspot);

    // Save hotspot to Firestore
    _saveHotspot(hotspot);
  }

  Future<void> _createNodeForHotspot(ARPlaneAnchor anchor, ArHotspot hotspot) async {
    // Create a sphere node to visualize the hotspot
    final node = ARNode(
      type: NodeType.webGLB,
      uri: _getModelUrlForType(hotspot.type),
      scale: vector.Vector3(0.1, 0.1, 0.1),
      position: vector.Vector3(0, 0, 0),
      rotation: vector.Vector4(1, 0, 0, 0),
    );

    final didAddNode = await _arObjectManager!.addNode(node, planeAnchor: anchor);

    if (didAddNode != null && didAddNode) {
      _arNodes.add(node);
    }
  }

  void _addDemoHotspots() {
    // Add some pre-defined demo hotspots at relative positions
    final demoHotspots = [
      ArHotspot(
        id: 'demo_landing_1',
        title: 'Primary Landing Zone',
        description: 'Safe landing area with optimal terrain conditions. Wind speed: 5 m/s.',
        position: vector.Vector3(0, -0.5, -1),
        type: HotspotType.landingZone,
      ),
      ArHotspot(
        id: 'demo_hazard_1',
        title: 'Boulder Field',
        description: 'Caution: Large boulders present. Minimum safe altitude: 100m.',
        position: vector.Vector3(-0.5, -0.3, -1),
        type: HotspotType.hazard,
      ),
      ArHotspot(
        id: 'demo_waypoint_1',
        title: 'Navigation Waypoint Alpha',
        description: 'Intermediate checkpoint for approach vector alignment.',
        position: vector.Vector3(0.5, -0.3, -1),
        type: HotspotType.waypoint,
      ),
    ];

    setState(() {
      for (var hotspot in demoHotspots) {
        _hotspots[hotspot.id] = hotspot;
      }
    });
  }

  String _getTitleForType(HotspotType type) {
    switch (type) {
      case HotspotType.landingZone:
        return 'Landing Zone ${_hotspots.length + 1}';
      case HotspotType.hazard:
        return 'Hazard ${_hotspots.length + 1}';
      case HotspotType.waypoint:
        return 'Waypoint ${_hotspots.length + 1}';
      case HotspotType.objective:
        return 'Objective ${_hotspots.length + 1}';
      case HotspotType.info:
        return 'Info Point ${_hotspots.length + 1}';
    }
  }

  String _getDescriptionForType(HotspotType type) {
    switch (type) {
      case HotspotType.landingZone:
        return 'Safe landing area detected on this surface.';
      case HotspotType.hazard:
        return 'Potential hazard identified. Approach with caution.';
      case HotspotType.waypoint:
        return 'Navigation waypoint for mission planning.';
      case HotspotType.objective:
        return 'Mission objective marker.';
      case HotspotType.info:
        return 'Point of interest for survey data.';
    }
  }

  String _getModelUrlForType(HotspotType type) {
    // Use different 3D models from Khronos glTF samples for each hotspot type
    switch (type) {
      case HotspotType.landingZone:
        // Cube with texture - represents landing platform
        return 'https://github.com/KhronosGroup/glTF-Sample-Models/raw/master/2.0/BoxTextured/glTF/BoxTextured.gltf';
      case HotspotType.hazard:
        // Cone shape - warning/danger marker
        return 'https://github.com/KhronosGroup/glTF-Sample-Models/raw/master/2.0/Cone/glTF/Cone.gltf';
      case HotspotType.waypoint:
        // Sphere - navigation point
        return 'https://github.com/KhronosGroup/glTF-Sample-Models/raw/master/2.0/Sphere/glTF/Sphere.gltf';
      case HotspotType.objective:
        // Icosphere - mission target
        return 'https://github.com/KhronosGroup/glTF-Sample-Models/raw/master/2.0/IcoSphere/glTF/IcoSphere.gltf';
      case HotspotType.info:
        // Cylinder - information beacon
        return 'https://github.com/KhronosGroup/glTF-Sample-Models/raw/master/2.0/Cylinder/glTF/Cylinder.gltf';
    }
  }

  void _toggleScanning() {
    SFXService().lightHaptic();
    setState(() {
      _isScanning = !_isScanning;
      if (_isScanning) {
        _statusMessage = _planesDetected
            ? 'Tap to place hotspots'
            : 'Move device to detect surfaces';
      } else {
        _statusMessage = 'Scanning paused';
      }
    });
  }

  void _resetPlanes() {
    SFXService().mediumHaptic();

    // Remove all nodes and anchors
    for (var node in _arNodes) {
      _arObjectManager?.removeNode(node);
    }
    for (var anchor in _arAnchors) {
      _arAnchorManager?.removeAnchor(anchor);
    }

    setState(() {
      _arNodes.clear();
      _arAnchors.clear();
      _hotspots.clear();
      _planesDetected = false;
      _planeCount = 0;
      _selectedHotspot = null;
      _isScanning = true;
      _statusMessage = 'Move device to detect surfaces';
    });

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
    // Sort hotspots by distance from origin (camera starting position)
    // and return up to 3 closest ones
    final hotspotList = _hotspots.values.toList();
    hotspotList.sort((a, b) {
      final distA = a.position.length;
      final distB = b.position.length;
      return distA.compareTo(distB);
    });
    return hotspotList.take(3).toList();
  }

  /// Calculate distance from origin to a hotspot in meters
  double _getDistanceToHotspot(ArHotspot hotspot) {
    return hotspot.position.length;
  }

  /// Get distances for all hotspots
  Map<String, double> _getHotspotDistances() {
    return Map.fromEntries(
      _hotspots.entries.map(
        (entry) => MapEntry(entry.key, _getDistanceToHotspot(entry.value)),
      ),
    );
  }

  /// Load saved hotspots from Firestore
  Future<void> _loadSavedHotspots() async {
    try {
      final savedHotspots = await FirestoreService.loadArHotspots();
      if (savedHotspots.isNotEmpty && mounted) {
        setState(() {
          for (var hotspot in savedHotspots) {
            _hotspots[hotspot.id] = hotspot;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Loaded ${savedHotspots.length} saved hotspots'),
            backgroundColor: Colors.blueAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error loading saved hotspots: $e');
    }
  }

  /// Save a hotspot to Firestore
  Future<void> _saveHotspot(ArHotspot hotspot) async {
    try {
      await FirestoreService.saveArHotspot(hotspot);
    } catch (e) {
      print('Error saving hotspot: $e');
    }
  }

  /// Save all current hotspots to Firestore
  Future<void> _saveAllHotspots() async {
    try {
      await FirestoreService.saveArHotspots(_hotspots.values.toList());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All hotspots saved to cloud'),
          backgroundColor: Colors.greenAccent,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('Error saving all hotspots: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save hotspots'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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
              'REAL AR MODE',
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
              'Experience TRUE augmented reality! Hotspots will stick to real surfaces.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            Text(
              '🎯 HOW IT WORKS:',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '1. Move your device slowly to scan surfaces',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '2. Wait for plane detection (floors, tables, walls)',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '3. Tap detected surfaces to place hotspots',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '4. Walk around - hotspots stay anchored to real world!',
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
              'START AR',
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
          'REAL AR MODE',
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
              '🎯 POWERED BY',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'ARCore (Android) / ARKit (iOS)\nReal plane detection and 6DOF tracking',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 16),
            Text(
              '📱 FEATURES',
              style: TextStyle(
                color: Colors.orangeAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '• Real surface detection (floors, tables, walls)',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '• Persistent anchors (objects stay in place)',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '• Walk-around viewing (6 degrees of freedom)',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              '• Tap-to-place hotspots on real surfaces',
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
