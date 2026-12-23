import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/providers.dart';
import '../storage/local_store.dart';

const _system = 'system';

/// Light until the student chooses dark or "like the phone".
class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController(this._store)
    : super(ThemeMode.values.asNameMap()[_store.getString(_key)] ?? ThemeMode.light) {
    _tellAndroid(state);
  }

  static const _key = 'theme_mode';
  static const _channel = MethodChannel('college/theme');

  final LocalStore _store;

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await _tellAndroid(mode);
    await _store.setString(_key, mode.name);
  }

  /// Android 12+ remembers this, so the next splash uses the chosen mode too.
  static Future<void> _tellAndroid(ThemeMode mode) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('set', mode.name);
    } on Exception {
      // Only the splash color depends on it.
    }
  }
}

final themeModeProvider = StateNotifierProvider<ThemeController, ThemeMode>(
  (ref) => ThemeController(ref.watch(localStoreProvider)),
);

/// Arabic until the student chooses. Null means "like the phone".
class LocaleController extends StateNotifier<Locale?> {
  LocaleController(this._store) : super(_read(_store.getString(_key)));

  static const _key = 'locale';
  final LocalStore _store;

  static Locale? _read(String? saved) => switch (saved) {
    _system => null,
    'en' => const Locale('en'),
    _ => const Locale('ar'),
  };

  Future<void> set(Locale? locale) async {
    state = locale;
    await _store.setString(_key, locale?.languageCode ?? _system);
  }
}

/// The language that is really shown, for texts outside the screens.
final shownLocaleProvider = Provider<Locale>((ref) {
  final chosen = ref.watch(localeProvider);
  if (chosen != null) return chosen;
  final phone = PlatformDispatcher.instance.locale;
  return Locale(phone.languageCode == 'en' ? 'en' : 'ar');
});

final localeProvider = StateNotifierProvider<LocaleController, Locale?>(
  (ref) => LocaleController(ref.watch(localStoreProvider)),
);
