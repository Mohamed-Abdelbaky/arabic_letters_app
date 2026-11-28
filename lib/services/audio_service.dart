import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioService {
  static FlutterTts? _tts;
  static AudioPlayer? _audioPlayer;
  static SharedPreferences? _prefs;
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized) return;

    _tts = FlutterTts();
    _audioPlayer = AudioPlayer();

    // Configure TTS for Arabic
    await _tts?.setLanguage('ar-SA');
    await _tts?.setSpeechRate(0.5);
    await _tts?.setVolume(1.0);
    await _tts?.setPitch(1.0);

    _isInitialized = true;
  }

  static void setPrefs(SharedPreferences prefs) {
    _prefs = prefs;
  }

  /// Check if audio is muted
  static bool isMuted() {
    return _prefs?.getBool('muted') ?? false;
  }

  /// Speak text using TTS
  static Future<void> speak(String text) async {
    if (isMuted() || _tts == null) return;
    await _tts!.speak(text);
  }

  /// Stop speaking
  static Future<void> stop() async {
    await _tts?.stop();
    await _audioPlayer?.stop();
  }

  /// Play a sound effect
  static Future<void> playSoundEffect(String assetPath) async {
    if (isMuted() || _audioPlayer == null) return;
    try {
      await _audioPlayer!.play(AssetSource(assetPath));
    } catch (e) {
      // Fallback to TTS for simple sounds
      if (assetPath.contains('success')) {
        await speak('أحسنت');
      } else if (assetPath.contains('error')) {
        await speak('حاول مرة أخرى');
      }
    }
  }

  /// Play success sound
  static Future<void> playSuccess() async {
    await playSoundEffect('assets/audio/success.mp3');
  }

  /// Play error/guide sound
  static Future<void> playGuide() async {
    await playSoundEffect('assets/audio/guide.mp3');
  }

  /// Play button click
  static Future<void> playClick() async {
    await playSoundEffect('assets/audio/click.mp3');
  }

  /// Play letter name
  static Future<void> playLetterName(String letterName) async {
    await speak(letterName);
  }

  /// Play example word
  static Future<void> playExampleWord(String word) async {
    await speak(word);
  }

  /// Set volume (0.0 to 1.0)
  static Future<void> setVolume(double volume) async {
    await _tts?.setVolume(volume);
    await _audioPlayer?.setVolume(volume);
  }

  /// Dispose resources
  static Future<void> dispose() async {
    await _tts?.stop();
    await _audioPlayer?.dispose();
    _isInitialized = false;
  }
}