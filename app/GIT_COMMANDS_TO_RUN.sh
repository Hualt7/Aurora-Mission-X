#!/bin/bash
# Complete Git Workflow - Pull, Commit, and Push Today's Work

# Navigate to project directory
cd ~/justitia_quest/app

# 1. Make sure we're on main branch
echo "📍 Checking current branch..."
git branch

# 2. Switch to main if not already there
echo "🔄 Switching to main branch..."
git checkout main

# 3. Pull latest changes from GitHub
echo "⬇️  Pulling latest from origin/main..."
git pull origin main

# 4. Stage all new files (medal system)
echo "📦 Staging new files..."
git add lib/models/medal.dart
git add lib/models/mission_stats.dart
git add lib/services/progression_store.dart
git add lib/utils/progression_helper.dart
git add lib/examples/progression_example.dart

# 5. Stage all modified files
echo "📝 Staging modified files..."
git add lib/main.dart
git add lib/data/missions.dart
git add lib/models/mission_config.dart
git add lib/game/lander_game.dart
git add lib/screens/game_screen.dart
git add lib/screens/training_select_screen.dart
git add lib/screens/settings_screen.dart
git add lib/screens/stage_brief_screen.dart
git add lib/widgets/aurora_button.dart

# 6. Stage documentation files
echo "📚 Staging documentation..."
git add PROGRESSION_USAGE.md
git add PROGRESSION_IMPLEMENTATION.md
git add UI_INTEGRATION_SUMMARY.md
git add MEDAL_SYSTEM_FIX.md
git add BUGFIXES_LOADING_UNLOCK.md
git add BUGFIX_RESET_CRASH.md
git add BUGFIX_STAGE_UNLOCK_V2.md
git add IN_GAME_SPACE_BACKGROUND.md
git add SPACE_BACKGROUND_ADDED.md
git add TODAYS_WORK_SUMMARY.md
git add HIGH_REFRESH_RATE_SUPPORT.md
git add GIT_WORKFLOW.md

# 7. Show what will be committed
echo "👀 Files staged for commit:"
git status

# 8. Create commit
echo "💾 Creating commit..."
git commit -m "feat: Add medal & progression system with animated space backgrounds

Major Features:
- Implemented 5-tier medal system (None, Bronze, Silver, Gold, Platinum)
- Added weighted scoring based on landing speed (40%), fuel efficiency (35%), and time (25%)
- Created progression tracking with SharedPreferences persistence
- Integrated stage unlocking system (Bronze medal required to unlock next stage)
- Added best score tracking and attempt counters per stage
- Implemented AI battle progression tracking for judges

UI Enhancements:
- Training select screen shows medals and attempt counts on mission cards
- Locked stages display with gray styling and lock icons
- Added disabled button style for locked missions
- Game over screen displays earned medal with emoji
- Settings screen includes reset progress dialog with confirmation
- All screens now have animated starfield backgrounds

Visual Improvements:
- Added 200 twinkling stars to in-game canvas
- Implemented shooting stars that appear every 8-15 seconds
- Added purple and cyan nebula clouds for depth
- Added distant planet silhouettes in background
- Starfield backgrounds on all menu screens (training, settings, brief)

Bug Fixes:
- Reduced loading overlay from 1200ms to 100ms to prevent lander falling
- Fixed stage unlock refresh using callback chain
- Fixed reset progress crash (kept store loaded with empty cache)
- Adjusted medal thresholds to be achievable (any successful landing = Bronze)
- Made training screen refresh when returning from missions

Technical:
- Auto-saves progression data to SharedPreferences
- Frame-independent animations for all refresh rates (60Hz/120Hz)
- Clean separation between models, services, and UI
- Comprehensive documentation and usage examples"

# 9. Push to GitHub main branch
echo "🚀 Pushing to origin/main..."
git push origin main

echo "✅ Done! Your changes are now on GitHub!"

