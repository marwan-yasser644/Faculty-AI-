import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../../schedule/domain/schedule.dart';
import '../../schedule/presentation/class_card.dart';

/// The answer to "where must I be?": the running class or the next one.
class NextClassCard extends StatelessWidget {
  const NextClassCard(this.item, {super.key, required this.now});

  final ClassTime? item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final item = this.item;
    if (item == null) {
      return AppCard(
        padding: const EdgeInsets.all(Gap.xl),
        child: Column(
          children: [
            IconBubble(Icons.event_available_outlined, color: context.palette.of(Tone.info)),
            const SizedBox(height: Gap.md),
            Text(
              l10n.noComingClasses,
              textAlign: TextAlign.center,
              style: context.text.titleMedium,
            ),
            AppButton(
              label: l10n.seeSchedule,
              kind: ButtonKind.text,
              isWide: false,
              onPressed: () => context.go(Routes.schedule),
            ),
          ],
        ),
      );
    }

    final isNow = !item.start.isAfter(now);
    final change = classChange(context, item);
    return AppCard(
      onTap: () => showClassDetails(context, item),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                isNow ? l10n.classNow : l10n.nextClass,
                style: context.text.labelMedium?.copyWith(color: context.palette.muted),
              ),
              StatusChip(
                isNow
                    ? l10n.endsIn(fmt.left(item.end.difference(now)))
                    : l10n.startsIn(fmt.left(item.start.difference(now))),
                tone: isNow ? Tone.success : Tone.info,
                icon: Icons.schedule_rounded,
              ),
              if (change != null) StatusChip(change.label, tone: change.tone, icon: change.icon),
            ],
          ),
          const SizedBox(height: Gap.sm),
          Text(
            fmt.name(en: item.nameEn, ar: item.nameAr),
            style: context.text.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: Gap.sm),
          InfoLine(
            Icons.calendar_today_outlined,
            l10n.dateAtTime(fmt.relativeDay(item.start, now), fmt.timeRange(item.start, item.end)),
          ),
          InfoLine(Icons.place_outlined, item.room),
          if (item.instructor.isNotEmpty) InfoLine(Icons.person_outline_rounded, item.instructor),
        ],
      ),
    );
  }
}
