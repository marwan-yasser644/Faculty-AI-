import '../../../core/utils/json.dart';

enum ExamType { quiz, midterm, practical, finalExam }

class Exam {
  Exam.fromJson(Json json)
    : id = json.str('id'),
      nameEn = json.str('course_name'),
      nameAr = json.str('course_name_ar'),
      type = switch (json.str('type')) {
        'quiz' => ExamType.quiz,
        'midterm' => ExamType.midterm,
        'practical' => ExamType.practical,
        _ => ExamType.finalExam,
      },
      start = json.time('start_time') ?? DateTime(1970),
      end = json.time('end_time') ?? DateTime(1970),
      minutes = json.integer('duration_minutes'),
      instructions = json.strOrNull('instructions'),
      committee = json.strOrNull('committee'),
      room = json.strOrNull('room'),
      seat = json.intOrNull('seat_number'),
      wasPresent = switch (json['attendance']) {
        'present' => true,
        'absent' => false,
        _ => null,
      },
      isEntryDenied = json.flag('entry_denied'),
      deniedReason = json.strOrNull('denied_reason');

  final String id;
  final String nameEn;
  final String nameAr;
  final ExamType type;
  final DateTime start;
  final DateTime end;
  final int minutes;
  final String? instructions;

  // Null until the college gives the student a seat.
  final String? committee;
  final String? room;
  final int? seat;

  /// Null when staff did not mark it.
  final bool? wasPresent;
  final bool isEntryDenied;
  final String? deniedReason;
}

class ExamList {
  ExamList.fromJson(Json json)
    : serverTime = json.time('server_time'),
      exams = json.list('exams', Exam.fromJson);

  final DateTime? serverTime;
  final List<Exam> exams;

  /// How far the phone clock is from the server clock. The countdown uses the
  /// server time, so a wrong phone clock does not show a wrong time left.
  Duration clockError(DateTime loadedAt) => serverTime?.difference(loadedAt) ?? Duration.zero;

  /// Nearest first. An exam stays here until it ends.
  List<Exam> upcoming(DateTime now) =>
      exams.where((exam) => exam.end.isAfter(now)).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  /// Newest first.
  List<Exam> past(DateTime now) =>
      exams.where((exam) => !exam.end.isAfter(now)).toList()
        ..sort((a, b) => b.start.compareTo(a.start));
}
