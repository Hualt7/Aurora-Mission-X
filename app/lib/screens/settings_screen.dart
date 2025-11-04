import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import '../services/settings_store.dart';
import '../services/settings_service.dart';
import '../services/progression_store.dart';
import '../widgets/starfield_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _useOnlineAI = false;
  final TextEditingController _apiKeyController = TextEditingController();
  bool _showApiKey = false;

  @override
  void initState() {
    super.initState();
    // Load current settings
    setState(() {
      _vibrationOnImpact = SettingsStore.enableHaptics;
      _sfxAudio = SettingsStore.enableSfx;
      _apiKeyController.text = SettingsStore.geminiApiKey;
    });
    _loadOnlineAISetting();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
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
      body: Stack(
        children: [
          // Animated starfield background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 120,
              twinkle: true,
            ),
          ),
          
          // Subtle cyan tint overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.8),
                  radius: 1.0,
                  colors: [
                    const Color(0x1100E0FF).withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          // Main content
          SafeArea(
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

                      // Section: AI Configuration (Gemini API Key)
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
                              'AI Configuration',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF00E0FF),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Gemini API Key',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 13,
                                color: Colors.white70,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _apiKeyController,
                              obscureText: !_showApiKey,
                              style: const TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 12,
                                color: Colors.white,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Enter your Gemini API key',
                                hintStyle: TextStyle(
                                  fontFamily: 'Orbitron',
                                  fontSize: 11,
                                  color: Colors.white.withOpacity(0.3),
                                ),
                                filled: true,
                                fillColor: Colors.black.withOpacity(0.3),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: const Color(0xFF00E0FF).withOpacity(0.3),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: const Color(0xFF00E0FF).withOpacity(0.3),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF00E0FF),
                                    width: 2,
                                  ),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _showApiKey ? Icons.visibility_off : Icons.visibility,
                                    color: const Color(0xFF00E0FF),
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _showApiKey = !_showApiKey;
                                    });
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () async {
                                  final key = _apiKeyController.text.trim();
                                  await SettingsStore.setGeminiApiKey(key);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          key.isEmpty
                                              ? 'API key cleared. Using default key.'
                                              : 'API key saved successfully!',
                                          style: const TextStyle(fontFamily: 'Orbitron'),
                                        ),
                                        backgroundColor: const Color(0xFF00E0FF),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00E0FF).withOpacity(0.2),
                                  foregroundColor: const Color(0xFF00E0FF),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: const BorderSide(
                                      color: Color(0xFF00E0FF),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Save API Key',
                                  style: TextStyle(
                                    fontFamily: 'Orbitron',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Get your free API key from ai.google.dev',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 10,
                                color: Colors.white.withOpacity(0.5),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),


                      // Section C: Progress & Data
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
                              'Progress & Data',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF00E0FF),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Reset Progress button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: const Color(0xFF1A1F2E),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(
                                          color: const Color(0xFF00E0FF).withOpacity(0.5),
                                          width: 1,
                                        ),
                                      ),
                                      title: const Text(
                                        'Reset All Progress?',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          color: Color(0xFF00E0FF),
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      content: const Text(
                                        'This will erase all your medals, scores, and attempts. This action cannot be undone.',
                                        style: TextStyle(
                                          fontFamily: 'Orbitron',
                                          color: Colors.white70,
                                          fontSize: 14,
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text(
                                            'CANCEL',
                                            style: TextStyle(
                                              fontFamily: 'Orbitron',
                                              color: Colors.white60,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () async {
                                            await ProgressionStore.resetAll();
                                            if (context.mounted) {
                                              Navigator.pop(context);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'All progress has been reset.',
                                                    style: TextStyle(fontFamily: 'Orbitron'),
                                                  ),
                                                  duration: Duration(seconds: 2),
                                                ),
                                              );
                                            }
                                          },
                                          child: const Text(
                                            'RESET',
                                            style: TextStyle(
                                              fontFamily: 'Orbitron',
                                              color: Colors.red,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.withOpacity(0.2),
                                  foregroundColor: Colors.red,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(
                                      color: Colors.red.withOpacity(0.5),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Reset All Progress',
                                  style: TextStyle(
                                    fontFamily: 'Orbitron',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Warning: This will erase all medals and stats',
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 11,
                                color: Colors.red.withOpacity(0.7),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Section D: About Device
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
        ],
      ),
    );
  }
}
