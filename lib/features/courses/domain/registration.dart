import '../../../core/utils/json.dart';
import '../../schedule/domain/schedule.dart';

enum PeriodState { notOpen, open, closed }

class RegistrationPeriod {
  RegistrationPeriod.fromJson(Json json)
    : state = switch (json.str('state')) {
        'open' => PeriodState.open,
        'not_open' => PeriodState.notOpen,
        _ => PeriodState.closed,
      },
      opensAt = json.time('opens_at'),
      closesAt = json.time('closes_at'),
      dropDeadline = json.time('drop_deadline'),
      canDrop = json.flag('can_drop');

  final PeriodState state;
  final DateTime? opensAt;
  final DateTime? closesAt;
  final DateTime? dropDeadline;
  final bool canDrop;
}

class HoursSummary {
  HoursSummary.fromJson(Json json)
    : total = json.integer('total'),
      pending = json.integer('pending'),
      min = json.integer('min'),
      max = json.integer('max'),
      isBelowMin = json.flag('is_below_min');

  final int total;
  final int pending;
  final int min;
  final int max;
  final bool isBelowMin;
}

/// A weekly time of a group. The clock time is the college time as it is.
class GroupTime {
  GroupTime.fromJson(Json json)
    : day = json.str('day_of_week'),
      start = json.str('start_time'),
      end = json.str('end_time'),
      room = json.str('room');

  static const _days = {
    'Monday': 1,
    'Tuesday': 2,
    'Wednesday': 3,
    'Thursday': 4,
    'Friday': 5,
    'Saturday': 6,
    'Sunday': 7,
  };

  final String day;
  final String start;
  final String end;
  final String room;

  /// Any date with this weekday and time, only for writing it in a language.
  DateTime at(String clock) {
    final parts = clock.split(':').map((part) => int.tryParse(part) ?? 0).toList();
    // 1 January 2024 was a Monday.
    return DateTime(2024, 1, _days[day] ?? 1, parts.first, parts.length > 1 ? parts[1] : 0);
  }
}

class CourseGroup {
  CourseGroup.fromJson(Json json)
    : id = json.str('id'),
      name = json.str('name'),
      type = json.str('type'),
      instructor = json.str('instructor_name'),
      freeSeats = json.intOrNull('free_seats'),
      isFull = json.flag('is_full'),
      conflictsWith = json.strOrNull('conflicts_with'),
      isMine = json.flag('is_mine'),
      times = json.list('times', GroupTime.fromJson);

  final String id;
  final String name;

  /// `lecture`, `section` or `lab`, as the server sends it.
  final String type;
  final String instructor;

  /// Null when there is no limit.
  final int? freeSeats;
  final bool isFull;
  final String? conflictsWith;
  final bool isMine;
  final List<GroupTime> times;

  ClassType get classType => classTypeFrom(type);

  bool get canChoose => isMine || (!isFull && conflictsWith == null);
}

class CourseGroups {
  CourseGroups.fromJson(Json json)
    : requiredTypes = json.strings('required_types'),
      groups = json.list('groups', CourseGroup.fromJson);

  final List<String> requiredTypes;
  final List<CourseGroup> groups;

  List<CourseGroup> of(String type) => [
    for (final group in groups)
      if (group.type == type) group,
  ];

  /// What is already decided: my own group, or the only possible one.
  Map<String, String> get startingChoice => {
    for (final type in requiredTypes)
      if (_start(of(type)) case final CourseGroup group) type: group.id,
  };

  static CourseGroup? _start(List<CourseGroup> options) {
    for (final group in options) {
      if (group.isMine) return group;
    }
    return options.length == 1 && options.single.canChoose ? options.single : null;
  }
}

enum RequestStatus { pending, active, rejected }

class CourseRequest {
  CourseRequest.fromJson(Json json)
    : courseId = json.str('course_id'),
      code = json.str('course_code'),
      nameEn = json.str('course_name'),
      nameAr = json.str('course_name_ar'),
      creditHours = json.integer('credit_hours'),
      status = switch (json.str('status')) {
        'pending' => RequestStatus.pending,
        'rejected' => RequestStatus.rejected,
        _ => RequestStatus.active,
      },
      reason = json.strOrNull('reason'),
      groups = json.list('groups', CourseGroup.fromJson),
      missingTypes = json.strings('missing_group_types').map(classTypeFrom).toList();

  final String courseId;
  final String code;
  final String nameEn;
  final String nameAr;
  final int creditHours;
  final RequestStatus status;
  final String? reason;
  final List<CourseGroup> groups;
  final List<ClassType> missingTypes;
}

class WaitingPlace {
  WaitingPlace.fromJson(Json json)
    : id = json.str('id'),
      courseId = json.str('course_id'),
      nameEn = json.str('course_name'),
      nameAr = json.str('course_name_ar'),
      groupId = json.strOrNull('group_id'),
      groupName = json.strOrNull('group_name'),
      position = json.integer('position'),
      isSeatFree = json.flag('seat_offered');

  final String id;
  final String courseId;
  final String nameEn;
  final String nameAr;
  final String? groupId;
  final String? groupName;
  final int position;
  final bool isSeatFree;
}

class Registration {
  Registration.fromJson(Json json)
    : termName = json.str('term_name'),
      period = RegistrationPeriod.fromJson(json.object('period')),
      needsApproval = json.flag('approval_required'),
      advisorName = json.strOrNull('advisor_name'),
      hours = HoursSummary.fromJson(json.object('hours')),
      requests = json.list('requests', CourseRequest.fromJson),
      waiting = json.list('waitlist', WaitingPlace.fromJson),
      guide = json.str('guide');

  final String termName;
  final RegistrationPeriod period;
  final bool needsApproval;
  final String? advisorName;
  final HoursSummary hours;
  final List<CourseRequest> requests;
  final List<WaitingPlace> waiting;

  /// Written by staff on the backend.
  final String guide;
}
