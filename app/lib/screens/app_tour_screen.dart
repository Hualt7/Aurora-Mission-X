import 'package:flutter/material.dart';
import '../models/app_tour_step.dart';
import '../widgets/app_tour_overlay.dart';
import '../widgets/aurora_background.dart';
import '../widgets/starfield_background.dart';
import '../widgets/aurora_title.dart';
import '../widgets/glass_button.dart';
import '../services/progression_store.dart';
import '../routes/fade_route.dart';
import '../ui/spacing.dart';

/// Manages the app tour walkthrough experience
class AppTourScreen extends StatefulWidget {
  final bool isReplay; // true if user is replaying the tour from settings

  const AppTourScreen({super.key, this.isReplay = false});

  @override
  State<AppTourScreen> createState() => _AppTourScreenState();
}

class _AppTourScreenState extends State<AppTourScreen> {
  int _currentStepIndex = 0;
  int _currentSectionIndex = 0;

  // Define all tour sections and their steps
  final List<TourSection> _tourSections = [
    TourSection(
      name: 'Home',
      steps: AppTourStep.getHomeSteps(),
    ),
    // We'll show these sections as text descriptions since navigating
    // to actual screens would be complex and might confuse users
    TourSection(
      name: 'Training',
      steps: AppTourStep.getTrainingSelectSteps(),
    ),
    TourSection(
      name: 'Stage Brief',
      steps: AppTourStep.getStageBriefSteps(),
    ),
    TourSection(
      name: 'Performance',
      steps: AppTourStep.getPerformanceAnalysisSteps(),
    ),
    TourSection(
      name: 'Landing Sites',
      steps: AppTourStep.getLandingSiteSteps(),
    ),
    TourSection(
      name: 'AR Mode',
      steps: AppTourStep.getArModeSteps(),
    ),
    TourSection(
      name: 'Achievements',
      steps: AppTourStep.getAchievementsSteps(),
    ),
    TourSection(
      name: 'Settings',
      steps: AppTourStep.getSettingsSteps(),
    ),
  ];

  List<AppTourStep> get _currentSteps =>
      _tourSections[_currentSectionIndex].steps;
  AppTourStep get _currentStep => _currentSteps[_currentStepIndex];

  int get _totalStepsInSection => _currentSteps.length;
  int get _currentStepNumber => _currentStepIndex + 1;

  void _handleNext() {
    setState(() {
      if (_currentStepIndex < _currentSteps.length - 1) {
        // Move to next step in current section
        _currentStepIndex++;
      } else if (_currentSectionIndex < _tourSections.length - 1) {
        // Move to next section
        _currentSectionIndex++;
        _currentStepIndex = 0;
      } else {
        // Tour complete
        _completeTour();
      }
    });
  }

  void _handleSkip() {
    _completeTour();
  }

  void _completeTour() {
    // Mark tour as seen
    ProgressionStore.markAppTourCompleted();

    // Show completion message
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0F1A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF00E0FF),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00E0FF).withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // AURORA indicator
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E0FF),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E0FF),
                      blurRadius: 12,
                      spreadRadius: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tour Complete!',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: Color(0xFF00E0FF),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'You\'re ready to begin your training, Pilot. I\'ll be here to assist you throughout your missions.\n\nGood luck!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Exit tour screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E0FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'BEGIN TRAINING',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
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
    return AuroraBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Background
            const StarfieldBackground(starCount: 100, twinkle: true),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x000A0F1A), Color(0xCC0A0F1A)],
                ),
              ),
            ),

            // Content showing current section
            SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 60),
                      const AuroraTitle(
                        text: 'APP TOUR',
                        fontSize: 32,
                      ),
                      Gap.sm,
                      Text(
                        'Section ${_currentSectionIndex + 1}/${_tourSections.length}: ${_tourSections[_currentSectionIndex].name}',
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 13,
                          color: Colors.white70,
                          letterSpacing: 1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),

                      // Section preview content (simplified UI representation)
                      _buildSectionPreview(),

                      const SizedBox(height: 100), // Space for overlay
                    ],
                  ),
                ),
              ),
            ),

            // Tour overlay (non-blocking, appears at top)
            AppTourOverlay(
              step: _currentStep,
              onNext: _handleNext,
              onSkip: _handleSkip,
              currentStep: _currentStepNumber,
              totalSteps: _totalStepsInSection,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionPreview() {
    // Show different UI elements based on current section
    switch (_currentSectionIndex) {
      case 0: // Home
        return Column(
          children: [
            GlassButton(
              label: 'START MISSION',
              icon: Icons.rocket_launch,
              filled: true,
              gradientColors: const [Color(0xFF00E0FF), Color(0xFF8A2BE2)],
              onTap: () {}, // Disabled during tour
            ),
            Gap.md,
            GlassButton(
              label: 'AR',
              icon: Icons.view_in_ar,
              filled: false,
              gradientColors: const [Color(0xFF00E0FF), Color(0xFF00B8CC)],
              onTap: () {}, // Disabled during tour
            ),
          ],
        );

      case 1: // Training
        return _buildInfoCard(
          'Training progression system with unlockable stages',
          Icons.school,
        );

      case 2: // Stage Brief
        return _buildInfoCard(
          'Mission briefing with AURORA tips and AI Ghost toggle',
          Icons.description,
        );

      case 3: // Performance
        return _buildInfoCard(
          'AI-driven adaptive difficulty and personalized recommendations',
          Icons.psychology,
        );

      case 4: // Landing Sites
        return _buildInfoCard(
          'Landing zone selection with risk assessment',
          Icons.map,
        );

      case 5: // AR Mode
        return _buildInfoCard(
          'Augmented reality training in your physical space',
          Icons.view_in_ar,
        );

      case 6: // Achievements
        return _buildInfoCard(
          'Track accomplishments and compete on the leaderboard',
          Icons.emoji_events,
        );

      case 7: // Settings
        return _buildInfoCard(
          'Customize controls, audio, and visual preferences',
          Icons.settings,
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildInfoCard(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1A).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00E0FF).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFF00E0FF),
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Helper class to organize tour sections
class TourSection {
  final String name;
  final List<AppTourStep> steps;

  TourSection({required this.name, required this.steps});
}
