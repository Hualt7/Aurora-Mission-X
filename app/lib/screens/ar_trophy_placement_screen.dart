import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin/models/ar_node.dart';
import 'package:ar_flutter_plugin/models/ar_anchor.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../models/ar_trophy.dart';
import '../services/ar_trophy_service.dart';
import '../services/firestore_service.dart';
import '../theme/aurora_theme.dart';
import '../services/sfx_service.dart';

class ArTrophyPlacementScreen extends StatefulWidget {
  const ArTrophyPlacementScreen({super.key});

  @override
  State<ArTrophyPlacementScreen> createState() => _ArTrophyPlacementScreenState();
}

class _ArTrophyPlacementScreenState extends State<ArTrophyPlacementScreen> {
  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARAnchorManager? _arAnchorManager;

  bool _isInitialized = false;
  bool _planesDetected = false;
  List<ArTrophy> _availableTrophies = [];
  List<ArTrophy> _placedTrophies = [];
  ArTrophy? _selectedTrophy;
  bool _placementMode = false;

  final Map<String, ARNode> _trophyNodes = {};
  final Map<String, ARAnchor> _trophyAnchors = {};

  @override
  void initState() {
    super.initState();
    _loadTrophies();
  }

  Future<void> _loadTrophies() async {
    final userId = await FirestoreService.getCurrentUserId();
    if (userId == null) return;

    final trophies = await ArTrophyService.getUserTrophies(userId);
    final placed = await ArTrophyService.getPlacedTrophies(userId);

    setState(() {
      _availableTrophies = trophies.where((t) => !t.isPlaced).toList();
      _placedTrophies = placed;
    });

    // Load previously placed trophies
    _restorePlacedTrophies();
  }

  Future<void> _restorePlacedTrophies() async {
    if (_arAnchorManager == null || _arObjectManager == null) return;

    // Load anchor data from local storage
    final anchorData = await ArTrophyService.loadAnchorData();

    for (final trophy in _placedTrophies) {
      if (trophy.anchorId != null && anchorData.containsKey(trophy.anchorId)) {
        // In a real implementation, restore anchors using ARKit/ARCore APIs
        // This would involve recreating anchors from saved transformation matrices
      }
    }
  }

  @override
  void dispose() {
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
      handleTaps: true,
    );

    _arSessionManager!.onPlaneOrPointTap = (hitResults) async {
      if (_placementMode && _selectedTrophy != null && hitResults.isNotEmpty) {
        await _placeTrophy(hitResults.first);
      }
    };

    setState(() {
      _isInitialized = true;
    });

    _restorePlacedTrophies();
  }

  Future<void> _placeTrophy(dynamic hitResult) async {
    if (_selectedTrophy == null || _arAnchorManager == null || _arObjectManager == null) {
      return;
    }

    try {
      // Create anchor at hit position
      final anchor = ARPlaneAnchor(
        transformation: hitResult.worldTransform,
      );

      final success = await _arAnchorManager!.addAnchor(anchor);
      if (!success) {
        _showMessage('Failed to place trophy');
        return;
      }

      // Create visual node (in real implementation, you'd load a 3D model)
      // For now, we'll use a placeholder
      final node = ARNode(
        type: NodeType.webGLGL TF,
        uri: 'assets/models/trophy.gltf', // Would need actual trophy model
        scale: vector.Vector3(0.2, 0.2, 0.2),
        position: vector.Vector3(0, 0, 0),
      );

      await _arObjectManager!.addNode(node, planeAnchor: anchor);

      // Save trophy placement
      final position = {
        'x': hitResult.worldTransform.getColumn(3).x,
        'y': hitResult.worldTransform.getColumn(3).y,
        'z': hitResult.worldTransform.getColumn(3).z,
      };

      await ArTrophyService.updateTrophyPlacement(
        _selectedTrophy!.id,
        anchor.identifier ?? 'anchor_${DateTime.now().millisecondsSinceEpoch}',
        position,
      );

      // Save anchor data locally for persistence
      await ArTrophyService.saveAnchorData(
        anchor.identifier ?? '',
        {
          'transform': hitResult.worldTransform.storage.toList(),
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      setState(() {
        _trophyNodes[_selectedTrophy!.id] = node;
        _trophyAnchors[_selectedTrophy!.id] = anchor;
        _placedTrophies.add(_selectedTrophy!);
        _availableTrophies.remove(_selectedTrophy);
        _selectedTrophy = null;
        _placementMode = false;
      });

      SFXService().successHaptic();
      _showMessage('Trophy placed successfully!');
    } catch (e) {
      print('Error placing trophy: $e');
      _showMessage('Failed to place trophy');
    }
  }

  Future<void> _removeTrophy(ArTrophy trophy) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Trophy'),
        content: const Text('Remove this trophy from AR space?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // Remove node and anchor
      if (_trophyNodes.containsKey(trophy.id)) {
        await _arObjectManager?.removeNode(_trophyNodes[trophy.id]!);
        _trophyNodes.remove(trophy.id);
      }

      if (_trophyAnchors.containsKey(trophy.id)) {
        await _arAnchorManager?.removeAnchor(_trophyAnchors[trophy.id]!);
        _trophyAnchors.remove(trophy.id);
      }

      // Update database
      await ArTrophyService.removeTrophyPlacement(trophy.id);

      setState(() {
        _placedTrophies.remove(trophy);
        _availableTrophies.add(trophy);
      });

      SFXService().lightHaptic();
      _showMessage('Trophy removed');
    } catch (e) {
      print('Error removing trophy: $e');
      _showMessage('Failed to remove trophy');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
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
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'AR TROPHY ROOM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Orbitron',
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    if (_placedTrophies.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AuroraTheme.cyan.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AuroraTheme.cyan),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.emoji_events, color: AuroraTheme.cyan, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${_placedTrophies.length}',
                              style: const TextStyle(
                                color: AuroraTheme.cyan,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Placement instructions
          if (_placementMode && _selectedTrophy != null)
            Positioned(
              top: 100,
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
                      _selectedTrophy!.emoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedTrophy!.title,
                      style: const TextStyle(
                        color: AuroraTheme.cyan,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap a surface to place trophy',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

          // Trophy selection drawer
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 250),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.9),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border(top: BorderSide(color: AuroraTheme.cyan.withOpacity(0.3))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Your Trophies',
                          style: TextStyle(
                            color: AuroraTheme.cyan,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                        if (_placementMode)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _placementMode = false;
                                _selectedTrophy = null;
                              });
                            },
                            child: const Text('CANCEL'),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _availableTrophies.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.emoji_events_outlined, size: 48, color: Colors.white38),
                                SizedBox(height: 8),
                                Text(
                                  'No trophies available to place',
                                  style: TextStyle(color: Colors.white60),
                                ),
                                Text(
                                  'Complete missions to earn trophies!',
                                  style: TextStyle(color: Colors.white38, fontSize: 12),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _availableTrophies.length,
                            itemBuilder: (context, index) {
                              final trophy = _availableTrophies[index];
                              return _buildTrophyCard(trophy);
                            },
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

  Widget _buildTrophyCard(ArTrophy trophy) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Color(trophy.colorValue).withOpacity(0.5),
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Color(trophy.colorValue).withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              trophy.emoji,
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
        title: Text(
          trophy.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          trophy.description,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.place, color: AuroraTheme.cyan),
          onPressed: () {
            setState(() {
              _selectedTrophy = trophy;
              _placementMode = true;
            });
            SFXService().lightHaptic();
          },
        ),
      ),
    );
  }
}
