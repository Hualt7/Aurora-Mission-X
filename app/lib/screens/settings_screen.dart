import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import '../services/settings_store.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _showHudOverlay = true;
  bool _lowGraphicsMode = false;
  bool _useOnlineAI = false;
  
  @override
  void initState() {
    super.initState();
    // Load current settings
    setState(() {
      _vibrationOnImpact = SettingsStore.enableHaptics;
      _sfxAudio = SettingsStore.enableSfx;
    });
    _loadOnlineAISetting();
  }
  
  Future<void> _loadOnlineAISetting() async {
    final value = await SettingsService.getUseOnlineAI();
    if (mounted) {
      setState(() {
        _useOnlineAI = value;
      });
    }
  }
  
  bool _vibrationOnImpact = true;
  bool _sfxAudio = true;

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
              // BACK button row at the top
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x660A0F1A),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back,
                              color: Color(0xFF00E0FF),
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'BACK',
                              style: TextStyle(
                                color: Color(0xFF00E0FF),
                                fontFamily: 'Orbitron',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Header: Settings title with cyan gradient
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Color(0xFF00E0FF),
                      Color(0xFF00B8CC),
                      Color(0xFF00E0FF),
                    ],
                  ).createShader(bounds),
                  child: const Text(
                    'Settings',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Configure your training experience',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 12,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 24),

              // Scrollable content with settings cards
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section A: Gameplay
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x1100E0FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.5),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.3),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Gameplay',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF00E0FF),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Show HUD Overlay
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Show HUD Overlay',
                                  style: TextStyle(
                                    fontFamily: 'Orbitron',
                                    fontSize: 13,
                                    color: Colors.white70,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Switch(
                                  value: _showHudOverlay,
                                  onChanged: (value) {
                                    setState(() {
                                      _showHudOverlay = value;
                                    });
                                  },
                                  activeColor: const Color(0xFF00E0FF),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Vibration on Impact
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Vibration on Impact',
                                  style: TextStyle(
                                    fontFamily: 'Orbitron',
                                    fontSize: 13,
                                    color: Colors.white70,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Switch(
                                  value: _vibrationOnImpact,
                                  onChanged: (value) async {
                                    setState(() {
                                      _vibrationOnImpact = value;
                                    });
                                    await SettingsStore.setHaptics(value);
                                  },
                                  activeColor: const Color(0xFF00E0FF),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // SFX / Thruster Audio
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'SFX / Thruster Audio',
                                  style: TextStyle(
                                    fontFamily: 'Orbitron',
                                    fontSize: 13,
                                    color: Colors.white70,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Switch(
                                  value: _sfxAudio,
                                  onChanged: (value) async {
                                    setState(() {
                                      _sfxAudio = value;
                                    });
                                    await SettingsStore.setSfx(value);
                                  },
                                  activeColor: const Color(0xFF00E0FF),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Online AI (Gemini) toggle
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Use Online AI (Gemini)',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 13,
                                          color: Colors.white70,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'AURORA uses online AI when enabled',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 11,
                                          color: Colors.white.withOpacity(0.5),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: _useOnlineAI,
                                  onChanged: (value) async {
                                    setState(() {
                                      _useOnlineAI = value;
                                    });
                                    await SettingsService.setUseOnlineAI(value);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            value
                                                ? 'Online AI enabled (if API key is set).'
                                                : 'Online AI disabled. Using offline hints.',
                                          ),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  },
                                  activeColor: const Color(0xFF00E0FF),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Test Vibration button
                            Align(
                              alignment: Alignment.centerLeft,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (await Vibration.hasVibrator() ?? false) {
                                    await Vibration.vibrate(duration: 80);
                                  }
                                },
                                child: const Text('Test Vibration'),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Section B: Visual
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x1100E0FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.5),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.3),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Visual',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF00E0FF),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Low Graphics Mode
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Low Graphics Mode',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 13,
                                          color: Colors.white70,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Better battery, less glow',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          fontSize: 11,
                                          color: Colors.white.withOpacity(0.5),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: _lowGraphicsMode,
                                  onChanged: (value) {
                                    setState(() {
                                      _lowGraphicsMode = value;
                                    });
                                  },
                                  activeColor: const Color(0xFF00E0FF),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Color Theme
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Color Theme',
                                  style: TextStyle(
                                    fontFamily: 'Orbitron',
                                    fontSize: 13,
                                    color: Colors.white70,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x2200E0FF),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(
                                        0xFF00E0FF,
                                      ).withOpacity(0.5),
                                      width: 1,
                                    ),
                                  ),
                                  child: const Text(
                                    'AURORA',
                                    style: TextStyle(
                                      fontFamily: 'Orbitron',
                                      fontSize: 11,
                                      color: Color(0xFF00E0FF),
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Section C: About Device
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x1100E0FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E0FF).withOpacity(0.5),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E0FF).withOpacity(0.3),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'About Device',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF00E0FF),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Device: Android Training Unit',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 12,
                                color: Colors.white70,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Build: Prototype Alpha',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 12,
                                color: Colors.white70,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Version: 0.1.0',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 12,
                                color: Colors.white70,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Footer padding
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
