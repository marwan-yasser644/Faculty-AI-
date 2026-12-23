import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/grades.dart';
import 'grade_providers.dart';
import 'grades_screen.dart';

/// "What if I get a B+?" for the courses of this term without a result.
class GpaCalculatorScreen extends StatefulWidget {
  const GpaCalculatorScreen({super.key});

  @override
  State<GpaCalculatorScreen> createState() => _GpaCalculatorScreenState();
}

class _GpaCalculatorScreenState extends State<GpaCalculatorScreen> {
  /// The chosen letter by course id. Two letters may have the same points.
  final _expected = <String, String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.gpaCalculator)),
      body: SafeArea(
        child: AsyncView(
          provider: gradesProvider,
          isEmpty: (grades) => grades.undecided.isEmpty,
          empty: MessageState(
            icon: Icons.calculate_outlined,
            title: l10n.nothingToCalculate,
            message: l10n.nothingToCalculateText,
          ),
          builder: (context, grades) {
            final points = {for (final step in grades.scale) step.letter: step.points};
            final estimate = grades.estimate({
              for (final MapEntry(key: id, value: letter) in _expected.entries)
                id: ?points[letter],
            });
            return ListView(
              padding: Gap.page,
              children: [
                Semantics(
                  liveRegion: true,
                  child: GpaCard(
                    gpa: estimate,
                    best: grades.bestPoints,
                    title: l10n.estimatedGpa,
                    details: grades.cumulativeGpa == null
                        ? null
                        : l10n.gpaNow(context.fmt.gpa(grades.cumulativeGpa!)),
                  ),
                ),
                const SizedBox(height: Gap.lg),
                InfoLine(Icons.info_outline_rounded, l10n.estimateNote, tone: Tone.warning),
                const SizedBox(height: Gap.lg),
                for (final course in grades.undecided)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.md),
                    child: _CourseChoice(
                      course: course,
                      letters: points.keys.toList(),
                      chosen: _expected[course.courseId],
                      onChanged: (letter) => setState(() {
                        letter == null
                            ? _expected.remove(course.courseId)
                            : _expected[course.courseId] = letter;
                      }),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CourseChoice extends StatelessWidget {
  const _CourseChoice({
    required this.course,
    required this.letters,
    required this.chosen,
    required this.onChanged,
  });

  final CourseGrade course;
  final List<String> letters;
  final String? chosen;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.fmt.name(en: course.nameEn, ar: course.nameAr),
          style: context.text.titleMedium,
        ),
        Text(
          context.l10n.codeAndHours(course.code, course.creditHours),
          style: context.text.bodySmall?.copyWith(color: context.palette.muted),
        ),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.sm,
          children: [
            for (final letter in letters)
              ChoiceChip(
                label: Text(letter, textDirection: TextDirection.ltr),
                selected: letter == chosen,
                showCheckmark: false,
                onSelected: (selected) => onChanged(selected ? letter : null),
              ),
          ],
        ),
      ],
    ),
  );
}
