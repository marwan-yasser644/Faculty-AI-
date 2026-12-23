import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../l10n/gen/app_localizations.dart';
import '../error/failure.dart';

export '../../l10n/gen/app_localizations.dart';

extension L10nRead on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  Fmt get fmt => Fmt(l10n);
}

/// Dates, times and numbers in the app language.
class Fmt {
  Fmt(this.l10n) {
    // Student codes, rooms and server messages use 0-9, so dates do too.
    DateFormat.useNativeDigitsByDefaultFor('ar', false);
  }

  final AppLocalizations l10n;

  String get _locale => l10n.localeName;
  bool get isArabic => _locale == 'ar';

  String time(DateTime at) => DateFormat('h:mm a', _locale).format(at);
  String timeRange(DateTime from, DateTime to) => l10n.timeRange(time(from), time(to));
  String weekday(DateTime day) => DateFormat('EEEE', _locale).format(day);
  String shortWeekday(DateTime day) => DateFormat('E', _locale).format(day);
  String dayNumber(DateTime day) => DateFormat('d', _locale).format(day);
  String month(DateTime day) => DateFormat('MMMM', _locale).format(day);
  String day(DateTime day) => DateFormat('EEEE d MMMM', _locale).format(day);
  String shortDay(DateTime day) => DateFormat('d MMMM', _locale).format(day);
  String date(DateTime day) => DateFormat('d MMMM y', _locale).format(day);
  String dateTime(DateTime at) => l10n.dateAtTime(shortDay(at), time(at));

  /// "today", "tomorrow" or the day.
  String relativeDay(DateTime at, DateTime now) =>
      switch (daysBetween(now, at)) {
        0 => l10n.today,
        1 => l10n.tomorrow,
        _ => day(at),
      };

  /// The time left in the largest useful unit. Days are calendar days, so an
  /// exam on the 28th is 5 days away on the 23rd at any hour.
  String until(DateTime at, DateTime now) {
    final left = at.difference(now);
    if (left.inDays >= 1) return l10n.inDays(daysBetween(now, at));
    if (left.inHours >= 1) return l10n.inHoursMinutes(left.inHours, left.inMinutes % 60);
    return l10n.inMinutes(left.inMinutes < 1 ? 1 : left.inMinutes);
  }

  /// 3.70 for a GPA.
  String gpa(double value) => value.toStringAsFixed(2);

  /// 18.5, or 18 without a useless ".0".
  String number(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toString();

  String percent(double value) => l10n.percentValue(number(value));

  /// "Level 2" from the server, in the app language.
  String level(String level) {
    final number = RegExp(r'^Level (\d+)$').firstMatch(level)?.group(1);
    return number == null ? level : l10n.levelNumber(number);
  }

  /// The course name in the app language, or the other one if it is missing.
  String name({required String en, required String ar}) {
    final (first, second) = isArabic ? (ar, en) : (en, ar);
    return first.isEmpty ? second : first;
  }

  /// Why something is not allowed. The Arabic text of the server says more.
  String reason(String code, String message) =>
      isArabic ? message : reasonText(l10n, code) ?? message;

  String problem(Object error) => failureText(l10n, error);
}

final _arabicLetter = RegExp(r'[\u0621-\u064A]');

/// Right to left when the text has Arabic letters, otherwise [or].
TextDirection? directionOf(String text, {TextDirection? or}) =>
    _arabicLetter.hasMatch(text) ? TextDirection.rtl : or;

/// Keeps "A-" or "B+" in one piece inside Arabic text.
String keepLeftToRight(String text) => '\u2066$text\u2069';

/// Whole calendar days, also over a daylight saving change.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// The message for any error. Server messages are Arabic, so English uses the
/// reason code when the app knows it.
String failureText(AppLocalizations l10n, Object error) {
  if (error is! Failure) return l10n.errorServer;
  switch (error.kind) {
    case FailureKind.offline:
      return l10n.errorOffline;
    case FailureKind.session:
      return l10n.errorSession;
    case FailureKind.slowPhone:
      return l10n.errorSlowPhone;
    case FailureKind.server:
      return l10n.errorServer;
    case FailureKind.notFound:
    case FailureKind.rejected:
      if (l10n.localeName != 'ar') {
        final known = reasonText(l10n, error.code);
        if (known != null) return known;
      }
      return error.message ?? l10n.errorServer;
  }
}

/// English text for the reason codes in docs/API.md.
String? reasonText(AppLocalizations l10n, String? code) => switch (code) {
  'invalid_credentials' => l10n.codeInvalidCredentials,
  'inactive' => l10n.codeInactive,
  'too_many_attempts' => l10n.codeTooManyAttempts,
  'wrong_password' => l10n.codeWrongPassword,
  'weak_password' => l10n.passwordTooShort,
  'same_password' => l10n.codeSamePassword,
  'closed_period' => l10n.codeClosedPeriod,
  'wrong_level' => l10n.codeWrongLevel,
  'missing_prerequisite' => l10n.codeMissingPrerequisite,
  'full' => l10n.codeFull,
  'too_many_hours' => l10n.codeTooManyHours,
  'time_conflict' => l10n.codeTimeConflict,
  'already_registered' => l10n.codeAlreadyRegistered,
  'group_required' => l10n.codeGroupRequired,
  'invalid_group' => l10n.codeGroupRequired,
  'not_registered' => l10n.codeNotRegistered,
  'drop_closed' => l10n.codeDropClosed,
  'not_full' => l10n.codeNotFull,
  'already_waiting' => l10n.codeAlreadyWaiting,
  'appeal_closed' => l10n.codeAppealClosed,
  'already_appealed' => l10n.codeAlreadyAppealed,
  'invalid_text' => l10n.codeInvalidText,
  'invalid_dates' => l10n.codeInvalidDates,
  'file_type' => l10n.codeFileType,
  'too_many_files' => l10n.codeTooManyFiles,
  'file_too_large' => l10n.codeFileTooLarge,
  'files_too_large' => l10n.codeFilesTooLarge,
  'files_required' => l10n.codeFilesRequired,
  'too_many_requests' => l10n.codeTooManyRequests,
  'not_waiting' => l10n.codeNotWaiting,
  'not_found' => l10n.codeNotFound,
  _ => null,
};
