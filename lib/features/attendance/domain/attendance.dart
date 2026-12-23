import '../../../core/utils/json.dart';

/// One line of the attendance log.
class AttendanceEntry {
  AttendanceEntry.fromJson(Json json)
    : courseName = json.str('course_name'),
      at = json.time('date'),
      isPresent = json.str('status') == 'present',
      isExcused = json.flag('is_excused');

  final String courseName;
  final DateTime? at;
  final bool isPresent;
  final bool isExcused;
}

class CourseAttendance {
  CourseAttendance.fromJson(Json json)
    : courseName = json.str('course_name'),
      percentage = json.doubleOrNull('percentage') ?? 0,
      present = json.integer('present_count'),
      absent = json.integer('absent_count'),
      excused = json.integer('excused_count');

  final String courseName;
  final double percentage;
  final int present;
  final int absent;
  final int excused;
}

class AttendanceStats {
  AttendanceStats.fromJson(Json json)
    : overall = json.doubleOrNull('overall_percentage') ?? 0,
      courses = json.list('per_course', CourseAttendance.fromJson);

  final double overall;
  final List<CourseAttendance> courses;
}

/// Why attendance was or was not recorded. The screen shows each one clearly.
enum SubmitOutcome {
  recorded,
  alreadyRecorded,
  closed,
  outsideCampus,
  locationNeeded,
  wrongCode,
  offline,
  failed;

  /// Trying the same session again can help.
  bool get canRetry => this == offline || this == locationNeeded || this == failed ||
      this == outsideCampus;

  bool get isGood => this == recorded || this == alreadyRecorded;

  static SubmitOutcome fromCode(String? code) => switch (code) {
    'duplicate' => alreadyRecorded,
    'closed' || 'expired' => closed,
    'outside_campus' => outsideCampus,
    'location_required' => locationNeeded,
    'invalid' => wrongCode,
    _ => failed,
  };
}

enum AbsenceLevel { none, firstWarning, secondWarning, limitReached }

/// How close the student is to the absence limit in one kind of class.
class AbsenceLimit {
  AbsenceLimit.fromJson(Json json)
    : nameEn = json.str('course_name'),
      nameAr = json.str('course_name_ar'),
      type = json.str('type'),
      absent = json.integer('absent_count'),
      limit = json.integer('limit'),
      remaining = json.integer('remaining'),
      level = switch (json.str('level')) {
        'first_warning' => AbsenceLevel.firstWarning,
        'second_warning' => AbsenceLevel.secondWarning,
        'limit_reached' => AbsenceLevel.limitReached,
        _ => AbsenceLevel.none,
      },
      isExamDenied = json.flag('exam_denied');

  final String nameEn;
  final String nameAr;
  final String type;
  final int absent;
  final int limit;
  final int remaining;
  final AbsenceLevel level;

  /// Only the college decides this. Reaching the limit alone does not.
  final bool isExamDenied;
}
