import 'dart:async';
import 'package:google_generative_ai/google_generative_ai.dart';

/// Optional online AURORA (Gemini). Default remains offline.
/// IMPORTANT: Do NOT hardcode API keys. Use --dart-define in run/build commands.
/// If no key is provided or a network error happens, callers should fall back to offline hints.
class AuroraOnline {
  // Read API key from --dart-define=GEMINI_API_KEY=xxxx
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  static GenerativeModel? _model;

  static bool get isConfigured => _apiKey.isNotEmpty;

  static GenerativeModel _ensureModel() {
    // Prefer fast/cheap model for mobile UX; switch to 'gemini-1.5-pro' if you want stronger answers.
    _model ??= GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
      systemInstruction: Content.system(
        'You are AURORA, a calm UAE space trainer. '
        'Answer briefly (1–3 sentences) focusing on lander physics & piloting. '
        'If unsure, say you are unsure.'
      ),
    );
    return _model!;
  }

  /// Ask online model. On any issue (no key/network), returns a short message so caller can fall back.
  static Future<String> ask({
    required String stageId,
    required String userText,
  }) async {
    if (!isConfigured) {
      return 'Online AI not configured. Using offline hints.';
    }
    final model = _ensureModel();
    try {
      final resp = await model
          .generateContent([
            Content.text(
              'Stage: $stageId. Question: $userText. '
              'Reply concisely as training guidance.'
            ),
          ])
          .timeout(const Duration(seconds: 8));
      final txt = resp.text?.trim();
      if (txt == null || txt.isEmpty) return 'No online reply. Using offline hints.';
      return txt;
    } on TimeoutException {
      return 'Network timeout. Using offline hints.';
    } catch (_) {
      return 'Network error. Using offline hints.';
    }
  }
}

