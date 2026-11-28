import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static SharedPreferences? _prefs;
  static const String _completedLettersKey = 'completed_letters';
  static const String _currentLetterKey = 'current_letter';
  static const String _mutedKey = 'muted';
  static const String _starsKey = 'stars';

  static Future<void> init(SharedPreferences prefs) async {
    _prefs = prefs;
  }

  /// Get list of completed letter IDs
  static List<String> getCompletedLetters() {
    return _prefs?.getStringList(_completedLettersKey) ?? [];
  }

  /// Check if a letter is completed
  static bool isCompleted(String letterId) {
    return getCompletedLetters().contains(letterId);
  }

  /// Mark a letter as completed
  static Future<void> markCompleted(String letterId) async {
    final completed = getCompletedLetters();
    if (!completed.contains(letterId)) {
      completed.add(letterId);
      await _prefs?.setStringList(_completedLettersKey, completed);
      // Award a star
      await addStar();
    }
  }

  /// Get current letter ID (for resume)
  static String? getCurrentLetter() {
    return _prefs?.getString(_currentLetterKey);
  }

  /// Set current letter ID
  static Future<void> setCurrentLetter(String letterId) async {
    await _prefs?.setString(_currentLetterKey, letterId);
  }

  /// Clear current letter (when completed)
  static Future<void> clearCurrentLetter() async {
    await _prefs?.remove(_currentLetterKey);
  }

  /// Get mute setting
  static bool isMuted() {
    return _prefs?.getBool(_mutedKey) ?? false;
  }

  /// Set mute setting
  static Future<void> setMuted(bool muted) async {
    await _prefs?.setBool(_mutedKey, muted);
  }

  /// Get total stars
  static int getStars() {
    return _prefs?.getInt(_starsKey) ?? 0;
  }

  /// Add a star
  static Future<void> addStar() async {
    final stars = getStars() + 1;
    await _prefs?.setInt(_starsKey, stars);
  }

  /// Get progress percentage
  static double getProgressPercentage(int totalLetters) {
    final completed = getCompletedLetters().length;
    if (totalLetters == 0) return 0.0;
    return (completed / totalLetters).clamp(0.0, 1.0);
  }

  /// Reset all progress (for testing or parent controls)
  static Future<void> resetProgress() async {
    await _prefs?.remove(_completedLettersKey);
    await _prefs?.remove(_currentLetterKey);
    await _prefs?.remove(_starsKey);
  }

  /// Get completed count
  static int getCompletedCount() {
    return getCompletedLetters().length;
  }
}