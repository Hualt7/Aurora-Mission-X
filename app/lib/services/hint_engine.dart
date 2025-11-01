/// Simple offline hint engine for AURORA training questions.
/// Provides basic context-aware responses when online AI is unavailable.
class HintEngine {
  /// Returns a helpful hint based on the stage and user's question.
  String answerFor(String stageId, String userText) {
    final lowerText = userText.toLowerCase();

    // General questions that apply to any stage
    if (lowerText.contains('fuel') || lowerText.contains('gas')) {
      return 'Fuel is consumed by thrusters. Watch your gauge—once empty, you lose control. Plan your burns carefully.';
    }
    if (lowerText.contains('speed') || lowerText.contains('velocity') || lowerText.contains('vspd')) {
      return 'Your vertical speed (VSPD) must be low for safe landing. Gentle thrust bursts help slow descent without wasting fuel.';
    }
    if (lowerText.contains('rotation') || lowerText.contains('rotate') || lowerText.contains('angle')) {
      return 'Rotation affects thrust direction. Stay upright for vertical thrust. Small corrections work better than large turns.';
    }
    if (lowerText.contains('landing') || lowerText.contains('touchdown')) {
      return 'Land on the pad with low vertical speed and minimal rotation. The landing zone glows cyan—aim for the center.';
    }
    if (lowerText.contains('gravity') || lowerText.contains('fall')) {
      return 'Gravity pulls you down constantly. Counter it with careful thrust bursts. Too much thrust wastes fuel; too little and you crash.';
    }
    if (lowerText.contains('wind')) {
      return 'Wind pushes you sideways. Adjust with rotation and side thrust. Watch for gusts that change wind strength.';
    }
    if (lowerText.contains('thrust') || lowerText.contains('engine')) {
      return 'Your main thruster fires downward (or in your current rotation direction). Use short bursts to conserve fuel.';
    }
    if (lowerText.contains('control') || lowerText.contains('steer')) {
      return 'Left/Right arrows rotate. Thrust button fires engines. Practice gentle inputs—smooth flying beats aggressive moves.';
    }

    // Stage-specific hints
    if (stageId.contains('1') || stageId.contains('basic')) {
      return 'This is your first flight. Focus on staying upright and reducing speed before touchdown. Don\'t worry about perfection yet.';
    }
    if (stageId.contains('2') || stageId.contains('precision')) {
      return 'Now you need precision. Center your landing and watch fuel consumption. Every burn counts.';
    }
    if (stageId.contains('3') || stageId.contains('wind')) {
      return 'Wind complicates landing. Anticipate drift and correct early. You may need to rotate slightly into the wind.';
    }
    if (stageId.contains('4') || stageId.contains('night')) {
      return 'Night mode reduces visibility but your instruments still work. Trust your HUD—ALT, VSPD, and fuel are your guides.';
    }
    if (stageId.contains('5') || stageId.contains('hazard')) {
      return 'Obstacles appear now. Watch for rocks and debris. A collision ends your mission. Plan your approach path carefully.';
    }

    // Default fallback
    return 'I can help with questions about fuel, speed, rotation, landing, thrust, and controls. What would you like to know?';
  }
}

