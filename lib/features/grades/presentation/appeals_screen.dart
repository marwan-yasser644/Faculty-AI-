import 'package:flutter/material.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/grades.dart';
import 'grade_providers.dart';

class AppealsScreen extends StatelessWidget {
  const AppealsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.myAppeals)),
    body: SafeArea(
      child: AsyncView(
        provider: appealsProvider,
        isEmpty: (appeals) => appeals.isEmpty,
        empty: MessageState(
          icon: Icons.rate_review_outlined,
          title: context.l10n.noAppeals,
          message: context.l10n.noAppealsText,
          action: context.l10n.grades,
          // Usually the grades are the page before this one.
          onAction: () => Navigator.of(context).canPop()
              ? Navigator.pop(context)
              : Routes.open(context, Routes.grades),
        ),
        builder: (context, appeals) => ListView.separated(
          padding: Gap.page,
          itemCount: appeals.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
          itemBuilder: (_, index) => _AppealCard(appeals[index]),
        ),
      ),
    ),
  );
}

class _AppealCard extends StatelessWidget {
  const _AppealCard(this.appeal);

  final Appeal appeal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, tone, icon) = switch (appeal.status) {
      AppealStatus.open => (l10n.appealOpen, Tone.warning, Icons.hourglass_top_rounded),
      AppealStatus.answered => (l10n.appealAnswered, Tone.success, Icons.check_rounded),
      AppealStatus.closed => (l10n.appealClosed, Tone.neutral, Icons.lock_outline_rounded),
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.fmt.name(en: appeal.nameEn, ar: appeal.nameAr),
            style: context.text.titleMedium,
          ),
          const SizedBox(height: Gap.xs),
          StatusChip(label, tone: tone, icon: icon),
          if (appeal.createdAt != null)
            InfoLine(Icons.schedule_rounded, context.fmt.dateTime(appeal.createdAt!)),
          const SizedBox(height: Gap.xs),
          Text(appeal.text),
          for (final (title, text) in [
            (l10n.professorAnswer, appeal.answer),
            (l10n.closingNote, appeal.closingNote),
          ])
            if (text != null) ...[
              const SizedBox(height: Gap.md),
              Text(title, style: context.text.titleSmall),
              Text(text),
            ],
        ],
      ),
    );
  }
}
