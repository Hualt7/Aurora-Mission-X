/// Represents a single step in the app tour walkthrough
class AppTourStep {
  final String title;
  final String message;
  final String? highlightArea; // Optional area to highlight (e.g., 'button', 'icon')
  final Duration displayDuration; // How long to auto-show before allowing next

  const AppTourStep({
    required this.title,
    required this.message,
    this.highlightArea,
    this.displayDuration = const Duration(seconds: 3),
  });

  // Tour steps for each screen
  static List<AppTourStep> getHomeSteps() => [
        const AppTourStep(
          title: 'Welcome to AURORA Mission X',
          message:
              'This is your command center for training as a deep space pilot. I\'m AURORA, your AI assistant, and I\'ll guide you through every mission.',
        ),
        const AppTourStep(
          title: 'Mission Control',
          message:
              'The START MISSION button launches your training progression. Complete stages to unlock advanced challenges.',
        ),
        const AppTourStep(
          title: 'AR Training',
          message:
              'Look for the AR button to experience augmented reality training. Place the lander in your physical space!',
        ),
        const AppTourStep(
          title: 'Settings & More',
          message:
              'Access settings with the gear icon in the top right. Customize your experience and replay this tour anytime.',
        ),
      ];

  static List<AppTourStep> getTrainingSelectSteps() => [
        const AppTourStep(
          title: 'Training Progression',
          message:
              'Your journey is organized into stages. Each stage introduces new challenges and environments.',
        ),
        const AppTourStep(
          title: 'Unlock New Stages',
          message:
              'Complete missions to unlock the next stage. Master each environment before advancing.',
        ),
      ];

  static List<AppTourStep> getStageBriefSteps() => [
        const AppTourStep(
          title: 'Mission Briefing',
          message:
              'Review mission parameters here: gravity, wind conditions, terrain hazards, and your objective.',
        ),
        const AppTourStep(
          title: 'AURORA Tips',
          message:
              'I\'ll provide strategic advice based on the mission conditions. Look for my cyan-highlighted tip cards.',
        ),
        const AppTourStep(
          title: 'AI Ghost Race',
          message:
              'Toggle the AI Ghost to race against an intelligent opponent trained with reinforcement learning.',
        ),
        const AppTourStep(
          title: 'Navigation',
          message:
              'Use the BACK button to return to stage selection. All outline buttons follow consistent styling.',
        ),
      ];

  static List<AppTourStep> getPerformanceAnalysisSteps() => [
        const AppTourStep(
          title: 'AI Performance Analysis',
          message:
              'This system tracks your flying patterns and adapts mission difficulty in real-time.',
        ),
        const AppTourStep(
          title: 'Personalized Recommendations',
          message:
              'Based on your flight data, I provide recommendations to improve fuel efficiency, landing precision, and safety.',
        ),
      ];

  static List<AppTourStep> getLandingSiteSteps() => [
        const AppTourStep(
          title: 'Landing Site Selection',
          message:
              'Choose your landing zone based on mission objectives. Each site has unique challenges.',
        ),
        const AppTourStep(
          title: 'Risk Assessment',
          message:
              'Check the risk badges: terrain difficulty, weather conditions, and approach hazards are all indicated.',
        ),
        const AppTourStep(
          title: 'Science Value',
          message:
              'Some sites offer higher science value. Balance risk vs. reward to maximize your mission score.',
        ),
      ];

  static List<AppTourStep> getArModeSteps() => [
        const AppTourStep(
          title: 'AR Mode Requirements',
          message:
              'On Android, you\'ll see a notice about ARCore requirements before launching. iOS uses ARKit and launches directly.',
        ),
        const AppTourStep(
          title: 'Immersive Training',
          message:
              'AR mode lets you practice landings in your real environment. Point your device at a flat surface to place the landing pad.',
        ),
      ];

  static List<AppTourStep> getAchievementsSteps() => [
        const AppTourStep(
          title: 'Achievements',
          message:
              'Track your accomplishments: perfect landings, fuel efficiency records, speed runs, and more.',
        ),
        const AppTourStep(
          title: 'Leaderboard',
          message:
              'Compete globally. Your best scores are ranked against pilots worldwide.',
        ),
      ];

  static List<AppTourStep> getSettingsSteps() => [
        const AppTourStep(
          title: 'Settings & Customization',
          message:
              'Adjust controls, audio, visual effects, and difficulty preferences here.',
        ),
        const AppTourStep(
          title: 'Consistent Design',
          message:
              'All buttons and UI elements follow the AURORA theme: cyan accents, outline styles, and smooth animations.',
        ),
      ];
}
