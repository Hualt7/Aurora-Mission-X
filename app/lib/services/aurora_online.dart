import 'dart:async';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'firestore_service.dart';
import 'settings_store.dart';

/// AURORA AI powered by Google Gemini
/// Uses the configured API key to provide intelligent responses
class AuroraOnline {
  // Default Gemini API key, supplied at build time and never stored in the code:
  //   flutter run --dart-define=GEMINI_API_KEY=your_key
  // If it's empty, the key entered in the app's settings is used instead.
  static const _defaultApiKey = String.fromEnvironment('GEMINI_API_KEY');

  static GenerativeModel? _model;
  static String? _lastApiKey;

  // Loading state callback
  static Function(bool)? onLoadingChanged;

  /// Get the active API key (user's key from settings or default)
  static String get _apiKey {
    final userKey = SettingsStore.geminiApiKey;
    return (userKey.isNotEmpty) ? userKey : _defaultApiKey;
  }

  static bool get isConfigured => _apiKey.isNotEmpty;

  static GenerativeModel _ensureModel() {
    // Reset model if API key has changed
    final currentKey = _apiKey;
    if (_lastApiKey != null && _lastApiKey != currentKey) {
      print('🔄 API key changed, resetting model...');
      _model = null;
    }
    _lastApiKey = currentKey;

    // Use Gemini 2.5 Flash - fast and widely available
    // Verified to work with the configured API key
    _model ??= GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: currentKey,
      systemInstruction: Content.system(
        'You are AURORA, an advanced AI training assistant for the UAE Deep Space Training Program. '
        'You help cadets learn lunar landing techniques, physics, and piloting skills. '
        'Provide clear, concise, and helpful answers in 2-4 sentences. '
        'Focus on practical guidance for thrust control, rotation, fuel management, and safe landing procedures. '
        'Be encouraging and professional. If you\'re unsure about something, admit it honestly.'
      ),
    );
    return _model!;
  }

  /// Ask AURORA AI a question and get a response
  /// Shows loading state and saves chat history to Firestore
  static Future<String> ask({
    required String stageId,
    required String userText,
    bool saveToHistory = true,
  }) async {
    print('🔑 Current API key: ${_apiKey.substring(0, 20)}... (${_apiKey.length} chars)');

    if (!isConfigured) {
      print('❌ API key not configured');
      return 'AI not configured. Please check your setup.';
    }

    // Notify loading started
    if (onLoadingChanged != null) {
      onLoadingChanged!(true);
    }

    final model = _ensureModel();
    print('✅ Model initialized with API key');
    
    try {
      print('🤖 Sending request to Gemini AI...');
      
      // Generate content with timeout
      final resp = await model
          .generateContent([
            Content.text(
              'Stage: $stageId\n'
              'Cadet Question: $userText\n\n'
              'Provide helpful training guidance:'
            ),
          ])
          .timeout(const Duration(seconds: 15));
      
      final txt = resp.text?.trim();
      
      if (txt == null || txt.isEmpty) {
        print('⚠️ Empty response from Gemini');
        return 'I apologize, but I couldn\'t generate a response. Please try rephrasing your question.';
      }
      
      print('✅ Received response from Gemini (${txt.length} chars)');
      
      // Save to Firestore chat history
      if (saveToHistory) {
        await FirestoreService.saveChatMessage(
          speaker: 'AURORA',
          text: txt,
          fromAurora: true,
          stageId: stageId,
        );
      }
      
      return txt;
      
    } on TimeoutException {
      print('⏱️ Gemini request timeout');
      return 'Request timed out. Please check your internet connection and try again.';
    } on GenerativeAIException catch (e) {
      print('❌ Gemini AI error: ${e.message}');
      if (e.message.contains('API key')) {
        return 'AI configuration error. Please check your API key in Settings.';
      } else if (e.message.contains('quota') || e.message.contains('RESOURCE_EXHAUSTED')) {
        return 'AI service quota exceeded. Please try again later or check your API key limits.';
      } else if (e.message.contains('not found') || e.message.contains('not supported')) {
        return 'AI error: Model not available. Your API key may not have access to gemini-pro. '
               'Please verify your API key at ai.google.dev or try a different key.';
      } else {
        return 'AI error: ${e.message}';
      }
    } catch (e) {
      print('❌ Unexpected error: $e');
      return 'An unexpected error occurred. Please try again.';
    } finally {
      // Notify loading finished
      if (onLoadingChanged != null) {
        onLoadingChanged!(false);
      }
    }
  }
  
  /// Stream chat with AURORA (for continuous conversation)
  static Stream<String> chatStream({
    required String stageId,
    required String userText,
  }) async* {
    if (!isConfigured) {
      yield 'AI not configured. Please check your setup.';
      return;
    }
    
    final model = _ensureModel();
    
    try {
      print('🤖 Starting chat stream with Gemini...');
      
      final stream = model.generateContentStream([
        Content.text(
          'Stage: $stageId\n'
          'Cadet Question: $userText\n\n'
          'Provide helpful training guidance:'
        ),
      ]);
      
      await for (final chunk in stream) {
        final text = chunk.text;
        if (text != null && text.isNotEmpty) {
          yield text;
        }
      }
      
      print('✅ Chat stream completed');
      
    } catch (e) {
      print('❌ Chat stream error: $e');
      yield 'An error occurred during streaming.';
    }
  }
}


