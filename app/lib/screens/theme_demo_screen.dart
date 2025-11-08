// lib/screens/theme_demo_screen.dart
import 'package:flutter/material.dart';
import '../theme/aurora_theme.dart';
import '../widgets/aurora_button.dart';
import '../widgets/glass_button.dart';
import '../widgets/aurora_card.dart';
import '../widgets/shimmer_effect.dart';

/// Demo screen to showcase all new theme components
class ThemeDemoScreen extends StatefulWidget {
  const ThemeDemoScreen({super.key});

  @override
  State<ThemeDemoScreen> createState() => _ThemeDemoScreenState();
}

class _ThemeDemoScreenState extends State<ThemeDemoScreen> {
  bool _showSkeleton = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuroraTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: AuroraTheme.backgroundMedium,
        title: const Text(
          'THEME DEMO',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AuroraTheme.backgroundGradient,
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // HEADER
            const Text(
              '🎨 NEW DESIGN SYSTEM',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AuroraTheme.cyan,
                letterSpacing: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap components to test interactions',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 12,
                color: AuroraTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // SECTION: Aurora Buttons - Filled
            _buildSectionTitle('Aurora Buttons - Filled'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                AuroraButton(
                  label: 'PRIMARY',
                  variant: AuroraButtonVariant.primary,
                  filled: true,
                  size: AuroraButtonSize.small,
                  onPressed: () => _showSnackBar('Primary button pressed!'),
                ),
                AuroraButton(
                  label: 'SUCCESS',
                  variant: AuroraButtonVariant.success,
                  filled: true,
                  size: AuroraButtonSize.small,
                  onPressed: () => _showSnackBar('Success button pressed!'),
                ),
                AuroraButton(
                  label: 'WARNING',
                  variant: AuroraButtonVariant.warning,
                  filled: true,
                  size: AuroraButtonSize.small,
                  onPressed: () => _showSnackBar('Warning button pressed!'),
                ),
                AuroraButton(
                  label: 'DANGER',
                  variant: AuroraButtonVariant.danger,
                  filled: true,
                  size: AuroraButtonSize.small,
                  onPressed: () => _showSnackBar('Danger button pressed!'),
                ),
                AuroraButton(
                  label: 'PREMIUM',
                  variant: AuroraButtonVariant.premium,
                  filled: true,
                  size: AuroraButtonSize.small,
                  onPressed: () => _showSnackBar('Premium button pressed!'),
                ),
                AuroraButton(
                  label: 'GOLD',
                  variant: AuroraButtonVariant.gold,
                  filled: true,
                  size: AuroraButtonSize.small,
                  onPressed: () => _showSnackBar('Gold button pressed!'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // SECTION: Aurora Buttons - Outline
            _buildSectionTitle('Aurora Buttons - Outline'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                AuroraButton(
                  label: 'PRIMARY',
                  variant: AuroraButtonVariant.primary,
                  filled: false,
                  size: AuroraButtonSize.small,
                  onPressed: () => _showSnackBar('Primary outline pressed!'),
                ),
                AuroraButton(
                  label: 'SUCCESS',
                  variant: AuroraButtonVariant.success,
                  filled: false,
                  size: AuroraButtonSize.small,
                  onPressed: () => _showSnackBar('Success outline pressed!'),
                ),
                AuroraButton(
                  label: 'WARNING',
                  variant: AuroraButtonVariant.warning,
                  filled: false,
                  size: AuroraButtonSize.small,
                  onPressed: () => _showSnackBar('Warning outline pressed!'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // SECTION: Glass Buttons
            _buildSectionTitle('Glass Buttons'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                GlassButton(
                  label: 'GLASS PRIMARY',
                  variant: GlassButtonVariant.primary,
                  filled: true,
                  onPressed: () => _showSnackBar('Glass primary pressed!'),
                ),
                GlassButton(
                  label: 'GLASS SUCCESS',
                  variant: GlassButtonVariant.success,
                  filled: false,
                  onPressed: () => _showSnackBar('Glass success pressed!'),
                ),
                GlassButton(
                  label: 'GLASS PREMIUM',
                  variant: GlassButtonVariant.premium,
                  filled: true,
                  icon: Icons.star,
                  onPressed: () => _showSnackBar('Glass premium pressed!'),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // SECTION: Stat Cards
            _buildSectionTitle('Stat Cards'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    value: '42',
                    label: 'Missions',
                    icon: Icons.rocket_launch,
                    accentColor: AuroraTheme.cyan,
                    showTrend: true,
                    trendValue: 12.5,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    value: '98%',
                    label: 'Success',
                    icon: Icons.check_circle,
                    accentColor: AuroraTheme.green,
                    showTrend: true,
                    trendValue: 5.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    value: '1,234',
                    label: 'Points',
                    icon: Icons.stars,
                    accentColor: AuroraTheme.gold,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    value: '7',
                    label: 'Crashes',
                    icon: Icons.warning,
                    accentColor: AuroraTheme.orange,
                    showTrend: true,
                    trendValue: -15.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // SECTION: Info Cards
            _buildSectionTitle('Info Cards'),
            const SizedBox(height: 16),
            InfoCard(
              title: 'AI Training Mode',
              subtitle: 'Learn from advanced AI pilots',
              icon: Icons.psychology,
              iconColor: AuroraTheme.purple,
              onTap: () => _showSnackBar('AI Training tapped!'),
            ),
            const SizedBox(height: 12),
            InfoCard(
              title: 'Multiplayer Challenge',
              subtitle: 'Race against other players',
              icon: Icons.groups,
              iconColor: AuroraTheme.cyan,
              onTap: () => _showSnackBar('Multiplayer tapped!'),
            ),
            const SizedBox(height: 12),
            InfoCard(
              title: 'Achievements',
              subtitle: '15 unlocked, 8 remaining',
              icon: Icons.emoji_events,
              iconColor: AuroraTheme.gold,
              onTap: () => _showSnackBar('Achievements tapped!'),
            ),
            const SizedBox(height: 32),

            // SECTION: Regular Cards
            _buildSectionTitle('Aurora Cards'),
            const SizedBox(height: 16),
            AuroraCard(
              glowColor: AuroraTheme.cyan,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MISSION BRIEFING',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AuroraTheme.cyan,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Land safely on the designated pad while avoiding hazards. Maintain low vertical speed for successful touchdown.',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 12,
                      color: AuroraTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AuroraButton(
                    label: 'START MISSION',
                    variant: AuroraButtonVariant.success,
                    filled: true,
                    size: AuroraButtonSize.small,
                    onPressed: () => _showSnackBar('Mission started!'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AnimatedAuroraCard(
              glowColor: AuroraTheme.purple,
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: AuroraTheme.purple, size: 32),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ANIMATED CARD',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AuroraTheme.purple,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Hover to see glow animation',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 11,
                            color: AuroraTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // SECTION: Loading States
            _buildSectionTitle('Loading States'),
            const SizedBox(height: 16),
            AuroraButton(
              label: _showSkeleton ? 'HIDE SKELETON' : 'SHOW SKELETON',
              variant: AuroraButtonVariant.warning,
              filled: false,
              size: AuroraButtonSize.small,
              onPressed: () => setState(() => _showSkeleton = !_showSkeleton),
            ),
            const SizedBox(height: 16),
            if (_showSkeleton) ...[
              const SkeletonBox(height: 100, borderRadius: 16),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Expanded(child: SkeletonBox(height: 80)),
                  SizedBox(width: 12),
                  Expanded(child: SkeletonBox(height: 80)),
                ],
              ),
            ],
            const SizedBox(height: 32),

            // SECTION: Pulsing Effects
            _buildSectionTitle('Pulsing Glow'),
            const SizedBox(height: 16),
            PulseGlow(
              glowColor: AuroraTheme.cyan,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AuroraTheme.backgroundLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AuroraTheme.cyan.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_active, color: AuroraTheme.cyan),
                    SizedBox(width: 12),
                    Text(
                      'PULSING NOTIFICATION',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AuroraTheme.cyan,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // SECTION: Color Palette
            _buildSectionTitle('Color Palette'),
            const SizedBox(height: 16),
            _buildColorPalette(),
            const SizedBox(height: 32),

            // Back button
            Center(
              child: AuroraButton(
                label: 'BACK TO HOME',
                variant: AuroraButtonVariant.primary,
                filled: false,
                icon: Icons.arrow_back,
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'Orbitron',
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AuroraTheme.textSecondary,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildColorPalette() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildColorChip('Cyan', AuroraTheme.cyan),
        _buildColorChip('Purple', AuroraTheme.purple),
        _buildColorChip('Green', AuroraTheme.green),
        _buildColorChip('Orange', AuroraTheme.orange),
        _buildColorChip('Red', AuroraTheme.red),
        _buildColorChip('Gold', AuroraTheme.gold),
        _buildColorChip('Pink', AuroraTheme.pink),
        _buildColorChip('Blue', AuroraTheme.blue),
        _buildColorChip('Teal', AuroraTheme.teal),
      ],
    );
  }

  Widget _buildColorChip(String name, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            name,
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AuroraTheme.backgroundMedium,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AuroraTheme.cyan, width: 1),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}
