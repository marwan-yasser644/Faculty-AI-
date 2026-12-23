import '../../../core/utils/json.dart';

enum MarkStatus { published, absent, notAnnounced }

class GradeComponent {
  GradeComponent.fromJson(Json json)
    : name = json.str('name'),
      maxMark = json.doubleOrNull('max_mark') ?? 0,
      mark = json.doubleOrNull('mark'),
      status = switch (json.str('status')) {
        'published' => MarkStatus.published,
        'absent' => MarkStatus.absent,
        _ => MarkStatus.notAnnounced,
      };

  final String name;
  final double maxMark;
  final double? mark;
  final MarkStatus status;
}

enum AppealStatus { open, answered, closed }

class Appeal {
  Appeal.fromJson(Json json)
    : id = json.str('id'),
      resultId = json.str('result_id'),
      nameEn = json.str('course_name'),
      nameAr = json.str('course_name_ar'),
      text = json.str('text'),
      status = switch (json.str('status')) {
        'answered' => AppealStatus.answered,
        'closed' => AppealStatus.closed,
        _ => AppealStatus.open,
      },
      createdAt = json.time('created_at'),
      answer = json.strOrNull('answer'),
      closingNote = json.strOrNull('closing_note');

  final String id;
  final String resultId;
  final String nameEn;
  final String nameAr;
  final String text;
  final AppealStatus status;
  final DateTime? createdAt;
  final String? answer;
  final String? closingNote;
}

class CourseGrade {
  CourseGrade.fromJson(Json json)
    : courseId = json.str('course_id'),
      code = json.str('course_code'),
      nameEn = json.str('course_name'),
      nameAr = json.str('course_name_ar'),
      creditHours = json.integer('credit_hours'),
      resultId = json.strOrNull('result_id'),
      isPublished = json.flag('is_published'),
      percent = json.doubleOrNull('percent'),
      letter = json.strOrNull('letter'),
      points = json.doubleOrNull('points'),
      isPassed = json['is_passed'] as bool?,
      countsInGpa = json.flag('counts_in_gpa'),
      components = json.list('components', GradeComponent.fromJson),
      appealUntil = json.time('appeal_until'),
      canAppeal = json.flag('can_appeal'),
      hasAppeal = json['appeal'] != null;

  final String courseId;
  final String code;
  final String nameEn;
  final String nameAr;
  final int creditHours;
  final String? resultId;
  final bool isPublished;
  final double? percent;
  final String? letter;
  final double? points;
  final bool? isPassed;
  final bool countsInGpa;
  final List<GradeComponent> components;
  final DateTime? appealUntil;
  final bool canAppeal;
  final bool hasAppeal;
}

class GradeTerm {
  GradeTerm.fromJson(Json json)
    : id = json.str('term_id'),
      name = json.str('term_name'),
      isCurrent = json.flag('is_current'),
      gpa = json.doubleOrNull('gpa'),
      courses = json.list('courses', CourseGrade.fromJson);

  final String id;
  final String name;
  final bool isCurrent;
  final double? gpa;
  final List<CourseGrade> courses;
}

class ScaleStep {
  ScaleStep.fromJson(Json json)
    : letter = json.str('letter'),
      points = json.doubleOrNull('points') ?? 0;

  final String letter;
  final double points;
}

class Grades {
  Grades.fromJson(Json json)
    : cumulativeGpa = json.doubleOrNull('cumulative_gpa'),
      earnedHours = json.integer('earned_hours'),
      repeatRule = json.str('repeat_rule'),
      terms = json.list('terms', GradeTerm.fromJson),
      scale = json.list('scale', ScaleStep.fromJson);

  /// Null while nothing is published.
  final double? cumulativeGpa;
  final int earnedHours;
  final String repeatRule;

  /// Newest first.
  final List<GradeTerm> terms;
  final List<ScaleStep> scale;

  /// The most points a course can give, from the scale of the college.
  double get bestPoints =>
      scale.fold(0, (best, step) => step.points > best ? step.points : best);

  /// Courses of the current term without a final result: the ones to guess.
  List<CourseGrade> get undecided => [
    for (final term in terms)
      if (term.isCurrent)
        for (final course in term.courses)
          if (!course.isPublished) course,
  ];

  /// Every graded attempt, oldest first.
  List<Attempt> get attempts => [
    for (final term in terms.reversed)
      for (final course in term.courses)
        if (course.isPublished && course.points != null)
          Attempt(course.courseId, course.points!, course.creditHours),
  ];

  /// The cumulative GPA if the student gets [expected] points by course id.
  double? estimate(Map<String, double> expected) => gpaOf([
    ...attempts,
    for (final course in undecided)
      if (expected[course.courseId] case final double points)
        Attempt(course.courseId, points, course.creditHours),
  ], repeatRule);
}

class Attempt {
  const Attempt(this.courseId, this.points, this.hours);
  final String courseId;
  final double points;
  final int hours;
}

/// The same rule as gpa_service.py on the backend: points weighted by hours,
/// rounded half up to 2 places. It counts in hundredths, because doubles would
/// round some halves down.
double? gpaOf(List<Attempt> attempts, String repeatRule) {
  var counted = attempts;
  if (repeatRule != 'average') {
    final chosen = <String, Attempt>{};
    for (final attempt in attempts) {
      final current = chosen[attempt.courseId];
      if (current == null || repeatRule == 'latest' || attempt.points >= current.points) {
        chosen[attempt.courseId] = attempt;
      }
    }
    counted = chosen.values.toList();
  }
  final hours = counted.fold(0, (sum, attempt) => sum + attempt.hours);
  if (hours == 0) return null;
  final hundredths = counted.fold(
    0,
    (sum, attempt) => sum + (attempt.points * 100).round() * attempt.hours,
  );
  return (2 * hundredths + hours) ~/ (2 * hours) / 100;
}
