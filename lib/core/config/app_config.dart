import 'package:flutter/foundation.dart';

/// Settings that are fixed when the app is built.
class AppConfig {
  AppConfig._();

  static const _definedUrl = String.fromEnvironment('API_BASE_URL');

  /// The custom link scheme. The same value is in AndroidManifest.xml,
  /// Info.plist and APP_LINK_SCHEME on the backend.
  static const linkScheme = 'aifaculty';

  static const version = '1.0.0';

  /// The server address, or null when a release was built without one.
  static String? get apiBaseUrl => resolveBaseUrl(_definedUrl, isRelease: kReleaseMode);

  static String? resolveBaseUrl(String defined, {required bool isRelease}) {
    final url = defined.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(url);
    if (uri != null && (uri.isScheme('http') || uri.isScheme('https')) && uri.host.isNotEmpty) {
      return url;
    }
    // 10.0.2.2 is this computer, seen from the Android emulator.
    return isRelease ? null : 'http://10.0.2.2:5000';
  }
}
