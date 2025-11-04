import 'dart:async';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'firestore_service.dart';

/// AURORA AI powered by Google Gemini
/// Uses the configured API key to provide intelligent responses
class AuroraOnline {
  // Gemini API Key (configured in Firebase project)
  static const _apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AIzaSyANMBQd1GV7lqe5kmzZhRMuGtmy7QPAqmY',
  );

  static GenerativeModel? _model;
  
  // Loading state callback
  static Function(bool)? onLoadingChanged;

  static bool get isConfigured => _apiKey.isNotEmpty;

  static GenerativeModel _ensureModel() {
    // Use Gemini 1.5 Flash for fast responses
    _model ??= GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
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
    if (!isConfigured) {
      return 'AI not configured. Please check your setup.';
    }
    
    // Notify loading started
    if (onLoadingChanged != null) {
      onLoadingChanged!(true);
    }
    
    final model = _ensureModel();
    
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
        return 'AI configuration error. Please check your API key.';
      } else if (e.message.contains('quota')) {
        return 'AI service quota exceeded. Please try again later.';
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


