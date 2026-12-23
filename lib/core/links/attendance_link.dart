import '../config/app_config.dart';

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// Reads the attendance session id from a scanned QR or a link.
///
/// Accepts `http(s)://<any host>/attend/<uuid>`, `aifaculty://attend/<uuid>`
/// and a bare uuid. Everything else in the link is ignored on purpose: the app
/// always sends to its own server, never to an address from a QR.
String? attendanceSessionFrom(String text) {
  final raw = text.trim();
  if (_uuid.hasMatch(raw)) return raw.toLowerCase();

  final uri = Uri.tryParse(raw);
  if (uri == null) return null;
  final parts = uri.pathSegments.where((part) => part.isNotEmpty).toList();
  final String id;
  if (uri.isScheme(AppConfig.linkScheme) && uri.host == 'attend' && parts.length == 1) {
    id = parts[0];
  } else if ((uri.isScheme('http') || uri.isScheme('https')) &&
      parts.length == 2 &&
      parts[0] == 'attend') {
    id = parts[1];
  } else {
    return null;
  }
  return _uuid.hasMatch(id) ? id.toLowerCase() : null;
}
