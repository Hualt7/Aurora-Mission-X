import 'package:flutter/material.dart';
import '../models/lander_skin.dart';
import '../services/progression_store.dart';
import '../widgets/starfield_background.dart';
import '../theme/aurora_theme.dart';

class SkinsScreen extends StatefulWidget {
  const SkinsScreen({super.key});

  @override
  State<SkinsScreen> createState() => _SkinsScreenState();
}

class _SkinsScreenState extends State<SkinsScreen> {
  Map<LanderSkinType, SkinUnlockData> _skins = {};
  LanderSkinType _selectedSkin = LanderSkinType.default_;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSkins();
  }

  Future<void> _loadSkins() async {
    await ProgressionStore.load();
    setState(() {
      _skins = ProgressionStore.getAllSkins();
      _selectedSkin = ProgressionStore.getSelectedSkin();
      _isLoading = false;
    });
  }

  Future<void> _selectSkin(LanderSkinType type) async {
    final skinData = _skins[type]!;
    if (!skinData.unlocked) {
      // Show unlock requirement
      final skin = LanderSkin.getSkin(type);
      _showUnlockDialog(skin);
      return;
    }

    await ProgressionStore.selectSkin(type);
    setState(() {
      _selectedSkin = type;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🎨 ${LanderSkin.getSkin(type).name} skin selected!',
            style: const TextStyle(fontFamily: 'Orbitron'),
          ),
          backgroundColor: AuroraTheme.cyan,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showUnlockDialog(LanderSkin skin) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0F1A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock,
                color: Colors.white54,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                skin.name,
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Unlock requirement:',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                skin.unlockCondition,
                style: const TextStyle(
                  color: AuroraTheme.cyan,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'OK',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final unlockedCount = _skins.values.where((s) => s.unlocked).length;
    final totalCount = LanderSkin.skins.length;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 200,
              twinkle: true,
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: AuroraTheme.cyan),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'LANDER SKINS',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          color: AuroraTheme.cyan,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),

                // Progress summary
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0F1A).withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AuroraTheme.cyan.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn('Unlocked', unlockedCount.toString(), AuroraTheme.cyan),
                        _buildStatColumn('Total', totalCount.toString(), Colors.white70),
                        _buildStatColumn(
                          'Collection',
                          '${(unlockedCount / totalCount * 100).toStringAsFixed(0)}%',
                          const Color(0xFFFFD700),
                        ),
                      ],
                    ),
                  ),
                ),

                // Skins grid
                if (_isLoading)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AuroraTheme.cyan,
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: LanderSkin.skins.length,
                      itemBuilder: (context, index) {
                        final skin = LanderSkin.skins[index];
                        final skinData = _skins[skin.type]!;
                        final isSelected = skin.type == _selectedSkin;
                        return _buildSkinCard(skin, skinData, isSelected);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Orbitron',
            color: color,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSkinCard(LanderSkin skin, SkinUnlockData skinData, bool isSelected) {
    final isUnlocked = skinData.unlocked;

    return GestureDetector(
      onTap: () => _selectSkin(skin.type),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0A0F1A).withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AuroraTheme.cyan
                : isUnlocked
                    ? skin.primaryColor.withOpacity(0.5)
                    : Colors.white.withOpacity(0.1),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AuroraTheme.cyan.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ]
              : isUnlocked
                  ? [
                      BoxShadow(
                        color: skin.primaryColor.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Lander preview
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isUnlocked ? skin.primaryColor.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Simplified lander icon
                  Icon(
                    Icons.rocket,
                    size: 40,
                    color: isUnlocked ? skin.primaryColor : Colors.white.withOpacity(0.3),
                  ),
                  // Lock overlay if locked
                  if (!isUnlocked)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock,
                        color: Colors.white54,
                        size: 32,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Skin name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                skin.name,
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: isUnlocked ? skin.primaryColor : Colors.white54,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 4),

            // Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                skin.description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Selected indicator
            if (isSelected) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AuroraTheme.cyan,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'EQUIPPED',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
