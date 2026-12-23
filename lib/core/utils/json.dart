/// Safe readers for server JSON. Every model uses these, so a missing field
/// never crashes a screen and every time is shown in the phone's local time.
typedef Json = Map<String, dynamic>;

extension JsonRead on Json {
  String str(String key) => this[key]?.toString() ?? '';

  /// Null when the field is missing or empty.
  String? strOrNull(String key) {
    final value = this[key]?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  int integer(String key) => intOrNull(key) ?? 0;

  int? intOrNull(String key) {
    final value = this[key];
    return value is num ? value.toInt() : int.tryParse('$value');
  }

  double? doubleOrNull(String key) {
    final value = this[key];
    return value is num ? value.toDouble() : double.tryParse('$value');
  }

  bool flag(String key) => this[key] == true;

  Json object(String key) => this[key] is Map ? Json.from(this[key] as Map) : {};

  List<T> list<T>(String key, T Function(Json) read) => [
    for (final item in this[key] as List? ?? const [])
      if (item is Map) read(Json.from(item)),
  ];

  List<String> strings(String key) => [
    for (final item in this[key] as List? ?? const []) '$item',
  ];

  DateTime? time(String key) => parseTime(this[key]);
}

/// The one place that reads server times. They have an offset; the result is local.
DateTime? parseTime(Object? value) => DateTime.tryParse('${value ?? ''}')?.toLocal();

/// `2026-10-04`, for the server. Uses the date as it is, without a time zone.
String dateParam(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}'
    '-${day.day.toString().padLeft(2, '0')}';
