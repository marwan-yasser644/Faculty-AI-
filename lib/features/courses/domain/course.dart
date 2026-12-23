import '../../../core/utils/json.dart';

/// Why a course or a group is not allowed now.
class Reason {
  Reason.fromJson(Json json) : code = json.str('code'), message = json.str('message');

  final String code;
  final String message;
}

class Course {
  const Course({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameAr,
    required this.creditHours,
    required this.professor,
    required this.description,
    required this.capacity,
    required this.registeredCount,
    this.isAvailable = true,
    this.reasons = const [],
    this.groupTypes = const [],
    this.previouslyPassed = false,
  });

  Course.fromJson(Json json)
    : this(
        id: json.str('id'),
        code: json.str('code'),
        nameEn: json.str('name_en'),
        nameAr: json.str('name_ar'),
        creditHours: json.integer('credit_hours'),
        professor: json.str('professor_name'),
        description: json.str('description'),
        capacity: json.integer('capacity'),
        registeredCount: json.integer('registered_count'),
        isAvailable: json['is_available'] != false,
        reasons: json.list('reasons', Reason.fromJson),
        groupTypes: json.strings('group_types'),
        previouslyPassed: json.flag('previously_passed'),
      );

  final String id;
  final String code;
  final String nameEn;
  final String nameAr;
  final int creditHours;
  final String professor;
  final String description;

  /// 0 means that there is no limit.
  final int capacity;
  final int registeredCount;
  final bool isAvailable;
  final List<Reason> reasons;
  final List<String> groupTypes;
  final bool previouslyPassed;

  bool get isFull => capacity > 0 && registeredCount >= capacity;

  /// Null when there is no limit.
  int? get freeSeats => capacity == 0 ? null : (capacity - registeredCount).clamp(0, capacity);
}
