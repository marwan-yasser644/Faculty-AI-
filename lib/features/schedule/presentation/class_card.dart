import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/schedule.dart';

extension ClassTypeLook on ClassType {
  String label(AppLocalizations l10n) => switch (this) {
    ClassType.lecture => l10n.lecture,
    ClassType.section => l10n.section,
    ClassType.lab => l10n.lab,
  };

  Tone get tone => switch (this) {
    ClassType.lecture => Tone.lecture,
    ClassType.section => Tone.section,
    ClassType.lab => Tone.lab,
  };
}

/// What changed in a class, with the reason. Null when nothing changed.
({String label, String? detail, Tone tone, IconData icon})? classChange(
  BuildContext context,
  ClassTime item,
) {
  final l10n = context.l10n;
  final fmt = context.fmt;
  return switch (item.status) {
    ClassStatus.scheduled => null,
    ClassStatus.cancelled => (
      label: l10n.classCancelled,
      detail: null,
      tone: Tone.danger,
      icon: Icons.event_busy_rounded,
    ),
    ClassStatus.moved => (
      label: l10n.classMoved,
      detail: item.originalStart == null
          ? null
          : l10n.classWasAt(fmt.dateTime(item.originalStart!)),
      tone: Tone.warning,
      icon: Icons.update_rounded,
    ),
    ClassStatus.movedAway => (
      label: l10n.classMovedAway,
      detail: item.newStart == null ? null : l10n.classNowAt(fmt.dateTime(item.newStart!)),
      tone: Tone.warning,
      icon: Icons.event_repeat_rounded,
    ),
    ClassStatus.roomChanged => (
      label: l10n.classRoomChanged,
      detail: item.originalRoom == null ? null : l10n.classWasIn(item.originalRoom!),
      tone: Tone.warning,
      icon: Icons.meeting_room_outlined,
    ),
  };
}

Future<void> showClassDetails(BuildContext context, ClassTime item) =>
    showAppSheet<void>(context, (context) {
      final l10n = context.l10n;
      final fmt = context.fmt;
      final change = classChange(context, item);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(fmt.name(en: item.nameEn, ar: item.nameAr), style: context.text.titleLarge),
          const SizedBox(height: Gap.sm),
          StatusChip(
            item.groupName == null
                ? item.type.label(l10n)
                : l10n.typeAndGroup(item.type.label(l10n), item.groupName!),
            tone: item.type.tone,
          ),
          const SizedBox(height: Gap.lg),
          InfoLine(Icons.place_outlined, item.room, isStrong: true),
          InfoLine(
            Icons.schedule_rounded,
            fmt.timeRange(item.start, item.end),
            isStrong: true,
          ),
          InfoLine(Icons.calendar_today_outlined, fmt.day(item.start)),
          if (item.instructor.isNotEmpty)
            InfoLine(Icons.person_outline_rounded, item.instructor),
          if (change != null) ...[
            const SizedBox(height: Gap.lg),
            SizedBox(
              width: double.infinity,
              child: AppCard(
                tone: change.tone,
                child: Text(
                  [
                    change.label,
                    ?change.detail,
                    if (item.reason != null) l10n.reasonIs(item.reason!),
                  ].join('\n'),
                ),
              ),
            ),
          ],
        ],
      );
    });
