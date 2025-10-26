# Project: Justitia Quest – UAE Lander Training Simulator

**Team:** Team AURORA UAE (Husain & Hoor)  
**Tech Stack:** Flutter + Flame Engine  
**Platform:** Android (primary), iOS optional  
**Deadline:** November 10, 2025  
**Repo:** https://github.com/Hualt7/justitia_quest

---

## Project Summary
Justitia Quest is an educational space-training simulator built for the Planet X / Space Aware 2025 competition.  
Players act as trainee pilots guiding a lander to a safe touchdown on asteroid Justitia, assisted by **AURA**, an AI mission mentor.  
The app teaches UAE students the physics of descent, thrust, and controlled landing through a game-style experience.

---

## Current Status (as of Oct 25 2025)

### ✅ Husain
- Environment setup complete (Ubuntu + Flutter + Android SDK).
- Project connected to GitHub and runs on real Android hardware.
- Base Flame scene (`lander_game.dart`) working — shows gravity and ground collision.
- Repository synchronized and versioned correctly.
- Verified Android build is lag-free.

### ✅ Hoor
- Created Flutter UI skeleton (`HomeScreen`, `AboutScreen`).
- Routed `main.dart` → `/`, `/game`, `/about`.
- Mission Brief text and “Team AURORA UAE” branding placeholders added.
- Branch: `hoor-ui`.

---

## Next Development Goals (Oct 25 2025)

### 🎯 Husain
1. Add **lander rotation** (left/right control).
2. Add **main thruster** (applies upward force).
3. Add **HUD overlay** showing altitude, velocity, and fuel.
4. Add **landing result**: “LANDED SAFE ✅” or “CRASHED ❌”.
5. Keep physics realistic but simple (arcade feel, not full orbital sim).

### 🎯 Hoor
1. Improve UI visuals (UAE + space theme).
2. Style Mission Brief screen.
3. Prepare HUD visual layout for later integration.

---

## Guidelines for Cursor
- Keep game logic inside `lib/game/lander_game.dart`.
- Use Flame components; avoid breaking `main.dart` routing.
- Keep code efficient for Android mid-range devices.
- Never remove `GameWidget(game: LanderGame())`.
- Maintain Flutter/Flame project structure.

---

## Future Plan
- Integrate AURA (AI mentor with tips + feedback).
- Add optional AR hangar to inspect lander in 3D.
- Prepare Play Store release build before Nov 10.

---

**Summary:**  
Cursor acts as the coding engine for Team AURORA UAE, generating and refactoring Flutter + Flame code based on these goals.  
ChatGPT serves as project planner/architect; Cursor executes multi-file code generation.

