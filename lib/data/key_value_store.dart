import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small JSON storage. An interface, so tests can use memory instead.
abstract interface class KeyValueStore {
  Future<Map<String, dynamic>?> read(String key);
  Future<void> write(String key, Map<String, dynamic> value);
}

class PreferencesStore implements KeyValueStore {
  final _preferences = SharedPreferencesAsync();

  @override
  Future<Map<String, dynamic>?> read(String key) async {
    try {
      final text = await _preferences.getString(key);
      if (text == null) return null;
      final json = jsonDecode(text);
      return json is Map<String, dynamic> ? json : null;
    } on Exception {
      return null; // Unreadable data is the same as no data.
    }
  }

  @override
  Future<void> write(String key, Map<String, dynamic> value) async {
    try {
      await _preferences.setString(key, jsonEncode(value));
    } on Exception {
      // The app still works when the phone cannot save, for example when full.
    }
  }
}
