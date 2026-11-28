# Arabic Letters Learning App

This is a Flutter application that teaches children how to write Arabic letters by tracing them with a finger.

## Features
- Offline functionality
- All 28 Arabic letters (ا to ي) with tracing capability
- Multi-stroke support with directional arrows
- Real-time path validation with gentle guidance
- Reward system with example words and illustrations
- Local progress saving using SharedPreferences
- Arabic text-to-speech (TTS) for pronunciation
- Right-to-left (RTL) Arabic layout
- Child-friendly design with colorful UI

## How to Use
1. Select a letter from the selection screen
2. Trace the letter by following the numbered strokes
3. Complete the tracing to earn stars and see example words
4. View your progress in the reward screen

## Build Instructions
To build the APK:

1. Ensure you have Flutter SDK and Android SDK installed
2. Run: `flutter build apk --release`
3. The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`