import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_strings.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  /// Retrieves the cached story text, returning the default one if none exists.
  String getStoryText() {
    return _prefs.getString(AppStrings.keyStoryText) ?? AppStrings.stories[0].text;
  }

  /// Caches the story text.
  Future<bool> saveStoryText(String text) async {
    return await _prefs.setString(AppStrings.keyStoryText, text);
  }

  /// Retrieves the cached quiz JSON, returning the default JSON if none exists.
  String getQuizJson() {
    return _prefs.getString(AppStrings.keyQuizJson) ?? AppStrings.stories[0].quizJson;
  }

  /// Caches the quiz JSON.
  Future<bool> saveQuizJson(String json) async {
    return await _prefs.setString(AppStrings.keyQuizJson, json);
  }

  /// Retrieves the cached selected story index (defaulting to 0).
  int getSelectedStoryIndex() {
    return _prefs.getInt(AppStrings.keySelectedStoryIndex) ?? 0;
  }

  /// Caches the selected story index.
  Future<bool> saveSelectedStoryIndex(int index) async {
    return await _prefs.setInt(AppStrings.keySelectedStoryIndex, index);
  }

  /// Clears cached data to revert to defaults if needed.
  Future<bool> clearCache() async {
    final storyRemoved = await _prefs.remove(AppStrings.keyStoryText);
    final quizRemoved = await _prefs.remove(AppStrings.keyQuizJson);
    return storyRemoved && quizRemoved;
  }
}

/// A Riverpod provider for the StorageService.
/// Will be overridden in main.dart once SharedPreferences is initialized.
final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('storageServiceProvider must be overridden in main.dart');
});
