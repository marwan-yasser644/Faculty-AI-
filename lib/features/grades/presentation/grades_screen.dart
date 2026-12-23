import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/grades.dart';
import 'appeal_sheet.dart';
import 'grade_providers.dart';

class GradesScreen extends StatelessWidget {
  const GradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.grades)),
      body: SafeArea(
        child: AsyncView(
          provider: gradesProvider,
          builder: (context, grades) => ListView(
            padding: Gap.page,
            children: [
              GpaCard(
                gpa: grades.cumulativeGpa,
                best: grades.bestPoints,
                title: l10n.cumulativeGpa,
                details: l10n.earnedHours(grades.earnedHours),
              ),
              const SizedBox(height: Gap.md),
              AppCardList(
                children: [
                  LinkTile(
                    icon: Icons.calculate_outlined,
                    title: l10n.gpaCalculator,
                    onTap: () => context.push(Routes.gpaCalculator),
                  ),
                  LinkTile(
                    icon: Icons.rate_review_outlined,
                    title: l10n.myAppeals,
                    onTap: () => context.push(Routes.appeals),
                  ),
                ],
              ),
              if (grades.terms.isEmpty)
                MessageState(icon: Icons.school_outlined, title: l10n.noGrades),
              for (final term in grades.terms) ...[const SizedBox(height: Gap.lg), _TermCard(term)],
            ],
          ),
        ),
      ),
    );
  }
}

/// A GPA in a ring. A full ring is the best grade of the college scale.
class GpaCard extends StatelessWidget {
  const GpaCard({
    super.key,
    required this.gpa,
    required this.best,
    required this.title,
    this.details,
  });

  final double? gpa;
  final double best;
  final String title;
  final String? details;

  @override
  Widget build(BuildContext context) {
    final gpa = this.gpa;
    return BrandCard(
      child: Row(
        children: [
          Ring(
            value: gpa == null || best == 0 ? 0 : gpa / best,
            label: gpa == null ? '-' : context.fmt.gpa(gpa),
            color: Colors.white,
            labelColor: Colors.white,
            size: 104,
          ),
          const SizedBox(width: Gap.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium?.copyWith(color: Colors.white)),
                if (gpa == null)
                  Text(
                    context.l10n.notAnnounced,
                    style: context.text.bodyMedium?.copyWith(color: Colors.white),
                  ),
                if (details != null)
                  Text(details!, style: context.text.bodyMedium?.copyWith(color: BrandCard.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One term: its GPA, then its courses.
class _TermCard extends StatelessWidget {
  const _TermCard(this.term);

  final GradeTerm term;

  @override
  Widget build(BuildContext context) => AppCardList(
    children: [
      Padding(
        padding: Gap.card,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: StaffText(term.name, style: context.text.titleMedium),
                  ),
                  Text(
                    term.gpa == null
                        ? context.l10n.termGpaLater
                        : context.l10n.termGpa(context.fmt.gpa(term.gpa!)),
                    style: term.gpa == null
                        ? context.text.bodySmall?.copyWith(color: context.palette.muted)
                        : context.text.titleSmall?.copyWith(color: context.palette.of(Tone.info)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      for (final course in term.courses) _CourseRow(course),
    ],
  );
}

/// The letter, or a clock while there is no result yet.
class _Letter extends StatelessWidget {
  const _Letter(this.letter, {required this.tone});

  final String? letter;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final color = context.palette.of(tone);
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(Gap.sm),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.palette.soft(tone),
        borderRadius: BorderRadius.circular(Corner.message),
      ),
      child: letter == null
          ? Icon(
              tone == Tone.success ? Icons.check_rounded : Icons.hourglass_top_rounded,
              size: Sizes.iconSmall,
              color: color,
            )
          : FittedBox(
              child: Text(
                letter!,
                textDirection: TextDirection.ltr,
                style: context.text.titleMedium?.copyWith(color: color),
              ),
            ),
    );
  }
}

class _CourseRow extends StatelessWidget {
  const _CourseRow(this.course);

  final CourseGrade course;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final tone = switch (course.isPassed) {
      true => Tone.success,
      false => Tone.danger,
      null => Tone.neutral,
    };
    return Theme(
      // The list already draws lines between the rows.
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: _Letter(
          course.isPublished ? course.letter : null,
          tone: course.isPublished && course.letter == null ? Tone.success : tone,
        ),
        tilePadding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.xs),
        childrenPadding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, Gap.lg),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        title: Text(
          fmt.name(en: course.nameEn, ar: course.nameAr),
          style: context.text.titleSmall,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.codeAndHours(course.code, course.creditHours)),
            Text(
              [
                if (!course.isPublished)
                  l10n.notAnnounced
                else if (course.letter == null || course.isPassed == true)
                  l10n.passed
                else if (course.isPassed == false)
                  l10n.failed,
                if (course.isPublished && course.percent != null) fmt.percent(course.percent!),
              ].join(' · '),
              style: context.text.labelMedium?.copyWith(color: context.palette.of(tone)),
            ),
          ],
        ),
        children: [
          if (course.components.isEmpty) Text(l10n.noComponents),
          for (final part in course.components)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Gap.xs),
              child: Row(
                children: [
                  Expanded(child: Text(part.name, style: context.text.bodyLarge)),
                  const SizedBox(width: Gap.sm),
                  switch (part.status) {
                    MarkStatus.published => Text(
                      l10n.markOf(fmt.number(part.mark ?? 0), fmt.number(part.maxMark)),
                      style: context.text.titleMedium,
                    ),
                    MarkStatus.absent => StatusChip(l10n.absent, tone: Tone.danger),
                    MarkStatus.notAnnounced => StatusChip(l10n.notAnnounced),
                  },
                ],
              ),
            ),
          if (course.isPublished && course.letter != null && !course.countsInGpa)
            InfoLine(Icons.info_outline_rounded, l10n.notInGpa),
          if (course.hasAppeal)
            InfoLine(Icons.rate_review_outlined, l10n.appealSent)
          else if (course.canAppeal && course.resultId != null) ...[
            const SizedBox(height: Gap.sm),
            AppButton(
              label: l10n.appeal,
              kind: ButtonKind.secondary,
              onPressed: () => showAppealSheet(context, course),
            ),
            if (course.appealUntil != null)
              Text(
                l10n.untilTime(fmt.dateTime(course.appealUntil!)),
                textAlign: TextAlign.center,
                style: context.text.bodySmall,
              ),
          ],
        ],
      ),
    );
  }
}
