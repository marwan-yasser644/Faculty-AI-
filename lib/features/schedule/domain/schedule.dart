import '../../../core/utils/json.dart';

enum ClassType { lecture, section, lab }

enum ClassStatus {
  scheduled,
  cancelled,

  /// This is the new time.
  moved,

  /// The class left this day.
  movedAway,
  roomChanged,
}

ClassType classTypeFrom(String type) => switch (type) {
  'section' => ClassType.section,
  'lab' => ClassType.lab,
  _ => ClassType.lecture,
};

/// One class on one day.
class ClassTime {
  const ClassTime({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.instructor,
    required this.room,
    required this.start,
    required this.end,
    this.type = ClassType.lecture,
    this.groupName,
    this.status = ClassStatus.scheduled,
    this.reason,
    this.originalStart,
    this.originalEnd,
    this.originalRoom,
    this.newStart,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String instructor;
  final String room;
  final DateTime start;
  final DateTime end;
  final ClassType type;
  final String? groupName;
  final ClassStatus status;
  final String? reason;
  final DateTime? originalStart;
  final DateTime? originalEnd;
  final String? originalRoom;
  final DateTime? newStart;

  /// False for a class that does not happen at this time.
  bool get isHeld => status != ClassStatus.cancelled && status != ClassStatus.movedAway;

  static ClassTime? fromJson(Json json) {
    final start = json.time('start_time');
    final end = json.time('end_time');
    if (start == null || end == null) return null;
    return ClassTime(
      id: json.str('id'),
      nameEn: json.str('course_name'),
      nameAr: json.str('course_name_ar'),
      instructor: json.str('professor_name'),
      room: json.str('room'),
      start: start,
      end: end,
      type: classTypeFrom(json.str('type')),
      groupName: json.strOrNull('group_name'),
      status: switch (json.str('status')) {
        'cancelled' => ClassStatus.cancelled,
        'moved' => ClassStatus.moved,
        'moved_away' => ClassStatus.movedAway,
        'room_changed' => ClassStatus.roomChanged,
        _ => ClassStatus.scheduled,
      },
      reason: json.strOrNull('reason'),
      originalStart: json.time('original_start_time'),
      originalEnd: json.time('original_end_time'),
      originalRoom: json.strOrNull('original_room'),
      newStart: json.time('new_start_time'),
    );
  }

  static List<ClassTime> listFrom(Json json, String key) =>
      json.list(key, fromJson).nonNulls.toList();
}

class ScheduleDay {
  const ScheduleDay(this.date, this.classes);
  final DateTime date;
  final List<ClassTime> classes;
}

/// A course where the student has no group yet.
class MissingGroup {
  MissingGroup.fromJson(Json json)
    : courseId = json.str('course_id'),
      nameEn = json.str('course_name'),
      nameAr = json.str('course_name_ar'),
      types = json.strings('missing_types').map(classTypeFrom).toList();

  final String courseId;
  final String nameEn;
  final String nameAr;
  final List<ClassType> types;
}

class WeekSchedule {
  const WeekSchedule({required this.days, this.missingGroups = const []});

  factory WeekSchedule.fromJson(Json json) => WeekSchedule(
    days: json
        .list('days', (day) {
          final date = DateTime.tryParse(day.str('date'));
          return date == null ? null : ScheduleDay(date, ClassTime.listFrom(day, 'lectures'));
        })
        .nonNulls
        .toList(),
    missingGroups: json.list('courses_without_group', MissingGroup.fromJson),
  );

  /// All seven days, or empty when the week has no classes.
  final List<ScheduleDay> days;
  final List<MissingGroup> missingGroups;

  List<ClassTime> on(DateTime date) => [
    for (final day in days)
      if (day.date.year == date.year && day.date.month == date.month && day.date.day == date.day)
        ...day.classes,
  ];
}

/// The Saturday that starts the week of [day]. Counts calendar days, so a day
/// with 23 or 25 hours changes nothing.
DateTime weekStart(DateTime day) =>
    DateTime(day.year, day.month, day.day - (day.weekday - DateTime.saturday + 7) % 7);

DateTime addDays(DateTime day, int days) => DateTime(day.year, day.month, day.day + days);

/// The class that is running now, or else the next one that is really held.
ClassTime? nextClass(Iterable<ClassTime> classes, DateTime now) {
  final coming = classes.where((item) => item.isHeld && item.end.isAfter(now)).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  return coming.firstOrNull;
}
