import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/schedule.dart';
import 'class_card.dart';

/// The classes of one day under each other: the time at the side, a line with
/// a dot for each class, and what happens there.
class DayTimeline extends StatelessWidget {
  const DayTimeline(this.classes, {super.key, required this.now, this.isFull = false});

  final List<ClassTime> classes;
  final DateTime now;

  /// Also the type, the teacher and the reason of a change.
  final bool isFull;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (index, item) in classes.indexed)
        _TimelineRow(
          item,
          now: now,
          isFirst: index == 0,
          isLast: index == classes.length - 1,
          isFull: isFull,
        ),
    ],
  );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow(
    this.item, {
    required this.now,
    required this.isFirst,
    required this.isLast,
    required this.isFull,
  });

  final ClassTime item;
  final DateTime now;
  final bool isFirst;
  final bool isLast;
  final bool isFull;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final muted = context.text.bodySmall?.copyWith(color: context.palette.muted);
    final change = classChange(context, item);
    final isOver = !item.end.isAfter(now);
    final isNow = item.isHeld && !isOver && !item.start.isAfter(now);
    final isQuiet = isOver || !item.isHeld;
    // On another day every class is over, so the word would only be noise.
    final saysOver = isOver && item.isHeld && daysBetween(item.start, now) == 0;
    final line = item.isHeld ? null : TextDecoration.lineThrough;
    // Very large text has no room for a time at the side.
    final isLarge = MediaQuery.textScalerOf(context).scale(10) > 13;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isLarge)
            SizedBox(
              width: 72,
              child: Padding(
                padding: const EdgeInsets.only(top: Gap.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fmt.time(item.start),
                      style: context.text.titleSmall?.copyWith(
                        color: isQuiet ? context.palette.muted : null,
                        decoration: line,
                      ),
                    ),
                    Text(fmt.time(item.end), style: muted?.copyWith(decoration: line)),
                  ],
                ),
              ),
            ),
          TimelineRail(
            color: isQuiet ? context.palette.muted : context.palette.of(Tone.info),
            isFilled: isNow,
            isFirst: isFirst,
            isLast: isLast,
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : Gap.md),
              child: AppCard(
                onTap: () => showClassDetails(context, item),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isLarge)
                      Text(
                        fmt.timeRange(item.start, item.end),
                        style: muted?.copyWith(decoration: line),
                      ),
                    Text(
                      fmt.name(en: item.nameEn, ar: item.nameAr),
                      style: context.text.titleSmall?.copyWith(
                        color: isQuiet ? context.palette.muted : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: Gap.xs),
                    if (isFull) ...[
                      InfoLine(Icons.place_outlined, item.room),
                      if (item.instructor.isNotEmpty)
                        InfoLine(Icons.person_outline_rounded, item.instructor),
                    ] else
                      Text(item.room, style: muted),
                    if (change?.detail case final detail?) Text(detail, style: muted),
                    if (isFull && item.reason != null)
                      Text(l10n.reasonIs(item.reason!), style: muted),
                    if (isFull || isNow || saysOver || change != null) ...[
                      const SizedBox(height: Gap.sm),
                      Wrap(
                        spacing: Gap.sm,
                        runSpacing: Gap.xs,
                        children: [
                          if (isFull) StatusChip(item.type.label(l10n), tone: item.type.tone),
                          if (isNow)
                            StatusChip(
                              l10n.classNow,
                              tone: Tone.success,
                              icon: Icons.play_arrow_rounded,
                            )
                          else if (saysOver)
                            StatusChip(l10n.classFinished, icon: Icons.check_rounded),
                          if (change != null)
                            StatusChip(change.label, tone: change.tone, icon: change.icon),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
