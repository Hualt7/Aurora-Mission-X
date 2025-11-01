# AURORA Online AI Setup Guide

This app now supports **optional online AI** powered by Google's Gemini API for enhanced AURORA training assistant responses.

## Features

- **Online AI (Gemini)**: When enabled and configured, AURORA can provide dynamic, context-aware responses using Google's Gemini AI
- **Offline Fallback**: When online AI is disabled or unavailable, AURORA uses built-in offline hints
- **Settings Toggle**: Users can enable/disable online AI from the Settings screen
- **Seamless Integration**: The Mission Briefing screen now includes Q&A functionality where users can ask AURORA questions

## Setup Instructions

### 1. Get a Gemini API Key

1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Create a new API key
4. Copy the API key for use in the next step

### 2. Run the App with API Key

To enable online AI, you need to pass the API key at build/run time using `--dart-define`:

#### For Development (Flutter Run)

```bash
flutter run --dart-define=GEMINI_API_KEY=your_api_key_here
```

#### For Release Build (Android)

```bash
flutter build apk --dart-define=GEMINI_API_KEY=your_api_key_here
```

#### For Release Build (iOS)

```bash
flutter build ios --dart-define=GEMINI_API_KEY=your_api_key_here
```

### 3. Enable Online AI in Settings

1. Launch the app
2. Tap the **Settings** icon (top-right on home screen)
3. Scroll to the **Gameplay** section
4. Toggle **"Use Online AI (Gemini)"** to ON
5. A confirmation message will appear

### 4. Ask AURORA Questions

1. Navigate to **Mission Briefing** screen
2. Wait for AURORA's introduction to complete
3. Type your question in the input field at the bottom
4. Press Enter or tap the Send button
5. AURORA will respond using online AI (if enabled) or offline hints

## How It Works

### Online Mode
- When enabled, AURORA sends questions to Google's Gemini 1.5 Flash model
- Responses are brief (1-3 sentences) and focused on lander physics & piloting
- 8-second timeout to ensure responsive UX
- Automatic fallback to offline hints if network fails

### Offline Mode
- Built-in hint engine with predefined responses
- Covers topics like: fuel, speed, rotation, landing, gravity, wind, thrust, controls
- Stage-specific hints for different training scenarios
- No network required, always available

## Security Notes

⚠️ **IMPORTANT**: Never hardcode API keys in source code!

- API keys are passed via `--dart-define` at build time
- Keys are read from environment at runtime using `String.fromEnvironment()`
- If no key is provided, online AI simply won't be available (offline mode still works)

## Customization

### Change AI Model

To use a different Gemini model (e.g., for stronger responses), edit:

```dart
// lib/services/aurora_online.dart
model: 'gemini-1.5-pro', // Instead of 'gemini-1.5-flash'
```

Note: Pro models may have different pricing and rate limits.

### Adjust System Instructions

To change AURORA's personality or focus, edit:

```dart
// lib/services/aurora_online.dart
systemInstruction: Content.system(
  'You are AURORA, a calm UAE space trainer. '
  'Answer briefly (1–3 sentences) focusing on lander physics & piloting. '
  'If unsure, say you are unsure.'
),
```

### Extend Offline Hints

To add more offline responses, edit:

```dart
// lib/services/hint_engine.dart
String answerFor(String stageId, String userText) {
  // Add new keywords and responses here
}
```

## Troubleshooting

### "Online AI not configured" Message

**Problem**: The app shows "Online AI not configured. Using offline hints."

**Solutions**:
- Verify you passed `--dart-define=GEMINI_API_KEY=...` when running the app
- Check the API key is valid and not expired
- Rebuild the app with the correct flag

### Network Timeout

**Problem**: Questions take 8+ seconds and fall back to offline

**Solutions**:
- Check your internet connection
- Verify the Gemini API is not rate-limited
- Consider increasing timeout in `aurora_online.dart`:
  ```dart
  .timeout(const Duration(seconds: 15)); // Increase from 8
  ```

### No Response from AURORA

**Problem**: AURORA doesn't respond to questions

**Solutions**:
- Ensure you're on the Mission Briefing screen after the introduction completes
- Check that the Q&A input field is visible
- Try disabling and re-enabling online AI in Settings

## Cost Considerations

Gemini 1.5 Flash offers:
- **Free tier**: 15 requests per minute
- **Paid tier**: Varies by usage

For production apps:
- Monitor usage in Google AI Studio
- Consider implementing rate limiting
- Add user-facing cost warnings if needed

## Support

For issues related to:
- **Gemini API**: Visit [Google AI Studio Support](https://ai.google.dev/support)
- **App Integration**: Check the codebase or contact the development team

