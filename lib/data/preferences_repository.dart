import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models.dart';

class PreferencesRepository {
  final SharedPreferences _prefs;

  PreferencesRepository(this._prefs);

  GameSettings getSettings() {
    return GameSettings(
      soundEnabled: _prefs.getBool('soundEnabled') ?? true,
      vibrationEnabled: _prefs.getBool('vibrationEnabled') ?? true,
      isDarkMode: _prefs.getBool('isDarkMode') ?? false,
      isPremium: _prefs.getBool('isPremium') ?? false,
    );
  }

  Future<void> saveSettings(GameSettings settings) async {
    await _prefs.setBool('soundEnabled', settings.soundEnabled);
    await _prefs.setBool('vibrationEnabled', settings.vibrationEnabled);
    await _prefs.setBool('isDarkMode', settings.isDarkMode);
    await _prefs.setBool('isPremium', settings.isPremium);
  }

  int getCompletedLevelsCount() {
    return _prefs.getInt('completedLevels') ?? 0;
  }

  Future<void> saveCompletedLevelsCount(int count) async {
    await _prefs.setInt('completedLevels', count);
  }

  int getStars(String puzzleId) {
    return _prefs.getInt('stars_$puzzleId') ?? 0;
  }

  Future<void> saveStars(String puzzleId, int stars) async {
    await _prefs.setInt('stars_$puzzleId', stars);
  }
}
