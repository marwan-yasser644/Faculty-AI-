import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/exam.dart';

extension ExamTypeLabel on ExamType {
  String label(AppLocalizations l10n) => switch (this) {
    ExamType.quiz => l10n.examQuiz,
    ExamType.midterm => l10n.examMidterm,
    ExamType.practical => l10n.examPractical,
    ExamType.finalExam => l10n.examFinal,
  };
}

/// When, which room and which seat: everything needed on the way to an exam.
class ExamCard extends StatelessWidget {
  const ExamCard(this.exam, {super.key, required this.now, this.onTap, this.isPast = false});

  final Exam exam;

  /// The server time.
  final DateTime now;
  final VoidCallback? onTap;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final isRunning = !isPast && !exam.start.isAfter(now);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DateBox(exam.start, isPast: isPast),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fmt.name(en: exam.nameEn, ar: exam.nameAr),
                      style: context.text.titleMedium,
                    ),
                    const SizedBox(height: Gap.xs),
                    InfoLine(Icons.schedule_rounded, fmt.timeRange(exam.start, exam.end)),
                    InfoLine(Icons.timer_outlined, l10n.inMinutes(exam.minutes)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.xs,
            children: [
              StatusChip(exam.type.label(l10n), tone: Tone.info),
              if (isRunning)
                StatusChip(l10n.examNow, tone: Tone.danger, icon: Icons.timer_outlined)
              else if (!isPast)
                StatusChip(
                  l10n.inTime(fmt.left(exam.start.difference(now))),
                  tone: Tone.warning,
                  icon: Icons.hourglass_top_rounded,
                ),
              if (exam.wasPresent != null)
                exam.wasPresent!
                    ? StatusChip(l10n.present, tone: Tone.success, icon: Icons.check_rounded)
                    : StatusChip(l10n.absent, tone: Tone.danger, icon: Icons.close_rounded),
            ],
          ),
          if (exam.isEntryDenied) ...[
            const SizedBox(height: Gap.sm),
            AppCard(
              tone: Tone.danger,
              child: Text(
                [
                  l10n.entryDenied,
                  if (exam.deniedReason != null) l10n.reasonIs(exam.deniedReason!),
                ].join('\n'),
              ),
            ),
          ] else if (!isPast) ...[
            const SizedBox(height: Gap.md),
            _Place(exam),
          ],
          if (exam.instructions != null && !isPast) ...[
            const SizedBox(height: Gap.sm),
            InfoLine(Icons.info_outline_rounded, exam.instructions!),
          ],
        ],
      ),
    );
  }
}

/// The day of the exam, like a page of a calendar.
class _DateBox extends StatelessWidget {
  const _DateBox(this.date, {required this.isPast});

  final DateTime date;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final color = isPast ? context.palette.muted : Colors.white;
    return Semantics(
      label: fmt.day(date),
      excludeSemantics: true,
      child: Container(
        width: 80,
        padding: const EdgeInsets.all(Gap.sm),
        decoration: BoxDecoration(
          color: isPast ? context.palette.soft(Tone.neutral) : AppColors.primaryBlue,
          borderRadius: BorderRadius.circular(Corner.control),
        ),
        // A long month or very large text gets smaller instead of being cut.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(fmt.weekday(date), style: context.text.labelMedium?.copyWith(color: color)),
              Text(
                fmt.dayNumber(date),
                style: context.text.displaySmall?.copyWith(color: color, height: 1.1),
              ),
              Text(fmt.month(date), style: context.text.labelMedium?.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Room and seat, large enough to read while walking.
class _Place extends StatelessWidget {
  const _Place(this.exam);

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = context.palette.of(Tone.info);
    Widget box(IconData icon, String label, String value) => Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: Sizes.iconSmall),
          Text(label, style: context.text.bodySmall),
          Text(
            value,
            textAlign: TextAlign.center,
            style: context.text.titleLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(Gap.md),
      decoration: BoxDecoration(
        color: context.palette.soft(Tone.info),
        borderRadius: BorderRadius.circular(Corner.control),
      ),
      child: exam.room == null && exam.seat == null
          ? InfoLine(Icons.info_outline_rounded, l10n.seatNotAssigned)
          : Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    box(Icons.meeting_room_outlined, l10n.room, exam.room ?? '-'),
                    const SizedBox(width: Gap.sm),
                    box(Icons.event_seat_outlined, l10n.seat, exam.seat?.toString() ?? '-'),
                  ],
                ),
                if (exam.committee != null) ...[
                  const SizedBox(height: Gap.xs),
                  Text(exam.committee!, textAlign: TextAlign.center),
                ],
              ],
            ),
    );
  }
}
