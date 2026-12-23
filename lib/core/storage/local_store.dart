import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../utils/json.dart';

/// A server answer saved on the phone, with the time it was saved.
typedef Saved = ({Json data, DateTime savedAt});

/// Settings, and the last server answers for use without internet.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStore> open() async => LocalStore(await SharedPreferences.getInstance());

  static const _cache = 'cache.';

  String? getString(String key) => _prefs.getString(key);
  Future<void> setString(String key, String value) => _prefs.setString(key, value);
  int? getInt(String key) => _prefs.getInt(key);
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);

  Future<void> save(String key, Json data, {DateTime? at}) => _prefs.setString(
    '$_cache$key',
    jsonEncode({'at': (at ?? DateTime.now()).toUtc().toIso8601String(), 'data': data}),
  );

  Saved? saved(String key) {
    try {
      final box = Json.from(jsonDecode(_prefs.getString('$_cache$key')!) as Map);
      return (data: box.object('data'), savedAt: box.time('at')!);
    } catch (_) {
      return null; // Nothing saved, or saved by an older version.
    }
  }

  /// Called on logout: the next student must never see this data.
  Future<void> clearSaved() async {
    for (final key in _prefs.getKeys().where((key) => key.startsWith(_cache)).toList()) {
      await _prefs.remove(key);
    }
  }
}
