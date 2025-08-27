import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // User preferences
  static Future<void> setUserPreferences(Map<String, dynamic> preferences) async {
    await _prefs?.setString('user_preferences', json.encode(preferences));
  }

  static Map<String, dynamic>? getUserPreferences() {
    final prefsString = _prefs?.getString('user_preferences');
    if (prefsString != null) {
      return json.decode(prefsString);
    }
    return null;
  }

  // Theme preference
  static Future<void> setThemeMode(String themeMode) async {
    await _prefs?.setString('theme_mode', themeMode);
  }

  static String getThemeMode() {
    return _prefs?.getString('theme_mode') ?? 'system';
  }

  // Recently viewed feedback
  static Future<void> addRecentlyViewed(int feedbackId) async {
    final List<String> recent = _prefs?.getStringList('recent_feedback') ?? [];
    final feedbackIdStr = feedbackId.toString();
    
    recent.remove(feedbackIdStr); // Remove if exists
    recent.insert(0, feedbackIdStr); // Add to beginning
    
    // Keep only last 10
    if (recent.length > 10) {
      recent.removeRange(10, recent.length);
    }
    
    await _prefs?.setStringList('recent_feedback', recent);
  }

  static List<int> getRecentlyViewed() {
    final List<String> recent = _prefs?.getStringList('recent_feedback') ?? [];
    return recent.map((id) => int.parse(id)).toList();
  }

  // Search history
  static Future<void> addSearchHistory(String query) async {
    final List<String> history = _prefs?.getStringList('search_history') ?? [];
    
    history.remove(query); // Remove if exists
    history.insert(0, query); // Add to beginning
    
    // Keep only last 20
    if (history.length > 20) {
      history.removeRange(20, history.length);
    }
    
    await _prefs?.setStringList('search_history', history);
  }

  static List<String> getSearchHistory() {
    return _prefs?.getStringList('search_history') ?? [];
  }

  static Future<void> clearSearchHistory() async {
    await _prefs?.remove('search_history');
  }

  // Clear all data
  static Future<void> clearAll() async {
    await _prefs?.clear();
  }
}