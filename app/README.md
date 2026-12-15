# AURORA Mission X

AURORA Mission X is an immersive UAE deep space landing simulator that trains cadets on the fundamentals of precision lunar landings. The app blends accurate physics, cinematic UI, and AI-powered guidance so students can practice mission planning, fuel management, and real-time hazard response in a Flutter-first experience.

## Highlights
- **Mission-grade training:** 14 story-driven stages that ramp from basic hover control to AI-versus-human landing challenges with dynamic hazards, wind shear, and fuel pressure.
- **AI guidance you can trust:** Gemini-powered AURORA assistant delivers contextual mission tips, debriefs, and live chat support backed by a hint engine for offline fallback.
- **Reinforcement learning showcase:** Watch the lander learn in real time with playback controls, telemetry overlays, and an interactive RL web demo bundled in `web/rl_demo.html`.
- **Competitive and cooperative play:** Includes practice drills, daily challenges, community tournaments, co-op rescue missions, and a replay library with shareable flight logs.
- **AR extensions:** Optional AR training and trophy placement experiences (Android/iOS) to visualize landing sites and mission awards in your environment.
- **Progression + analytics:** SharedPreferences-backed progression, achievements, prestige tiers, adaptive difficulty, leaderboards, and deep performance analytics dashboards.

## Tech Stack
- Flutter 3.24+ (Dart 3.9) with Material dark theme and custom `Orbitron` font
- Flame engine for 2D physics, particle effects, and lander control
- Firebase Authentication + Cloud Firestore for accounts, telemetry, and leaderboards
- Google Gemini (via `google_generative_ai`) for the AURORA assistant
- Shared Preferences, sensors, camera, AR helpers, and rich audio via `flame_audio` / `audioplayers`

## Project Structure
```
lib/
  main.dart                  # App bootstrap, Firebase init, theme, routes
  data/                      # Mission configs, demo data, training snapshots
  game/                      # Flame-powered lander simulation, replay engine
  models/                    # Immutable data models (missions, stats, trophies)
  screens/                   # Feature screens (training, AI theater, AR, settings)
  services/                  # Firebase, Gemini, difficulty, progression, SFX
  widgets/                   # Shared UI components (buttons, overlays, cards)
  ui/, theme/, utils/        # Spacing, theming, helpers, routing
assets/
  images/, audio/, data/     # Visuals, soundscape, training JSON, RL demo HTML
```

## Gemini API key
The AI assistant needs a Google Gemini API key. It is never stored in the code. Either:
- pass it when you build or run: `flutter run --dart-define=GEMINI_API_KEY=your_key`, or
- enter it in the app under Settings.

Never commit a key to this repo.

## Development Tips
- Format code with `flutter format lib`.
- Run `flutter analyze` to keep lints clean.
- Use the in-app Settings → Reset All Progress for a clean training slate.
- The tour overlay and RL demo rely on bundled JSON/HTML—keep assets synced when updating mission content.

## Contributing
Pull requests are welcome. Please include screenshots or screen recordings when you modify major UI elements, and mention any new Firebase/Gemini configuration steps so testers can follow along.

## License
Copyright © 2025 Team AURORA UAE. All rights reserved.
