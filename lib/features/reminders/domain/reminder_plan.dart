import '../../../core/services/reminder_service.dart';
import '../../../core/utils/format.dart';
import '../../exams/domain/exam.dart';
import '../../schedule/domain/schedule.dart';

/// Choices for the reminder before each class. 0 means off.
const classReminderChoices = [0, 15, 30, 60];

const _examReminders = [Duration(days: 1), Duration(hours: 2)];

/// Phones limit the number of planned notifications (64 on iOS).
const _limit = 50;

/// The reminders that the phone should show, nearest first.
List<Reminder> planReminders({
  required Iterable<ClassTime> classes,
  required int classMinutes,
  required Iterable<Exam> exams,
  required bool remindExams,
  required DateTime now,
  required Fmt fmt,
}) {
  final l10n = fmt.l10n;
  final planned = <({DateTime at, String title, String body, String payload})>[
    if (classMinutes > 0)
      for (final item in classes)
        if (item.isHeld)
          (
            at: item.start.subtract(Duration(minutes: classMinutes)),
            title: fmt.name(en: item.nameEn, ar: item.nameAr),
            body: l10n.dateAtTime(fmt.time(item.start), item.room),
            payload: 'class_reminder',
          ),
    if (remindExams)
      for (final exam in exams)
        for (final before in _examReminders)
          (
            at: exam.start.subtract(before),
            title: l10n.examReminderTitle(fmt.name(en: exam.nameEn, ar: exam.nameAr)),
            body: [
              fmt.dateTime(exam.start),
              ?exam.room,
              if (exam.seat != null) l10n.seatNumber('${exam.seat}'),
            ].join(' · '),
            payload: 'exam_reminder',
          ),
  ].where((item) => item.at.isAfter(now)).toList()..sort((a, b) => a.at.compareTo(b.at));

  return [
    for (final (index, item) in planned.take(_limit).indexed)
      Reminder(
        id: index,
        at: item.at,
        title: item.title,
        body: item.body,
        payload: item.payload,
      ),
  ];
}
