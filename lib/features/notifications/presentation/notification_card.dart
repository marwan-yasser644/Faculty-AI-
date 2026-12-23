import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/notification.dart';
import 'notification_providers.dart';

/// One notification, on Home and in the full list. A tap marks it as read and
/// opens the screen it is about.
class NotificationCard extends ConsumerWidget {
  const NotificationCard(this.item, {super.key, this.isPreview = false});

  final AppNotification item;

  /// On Home: short, and a notification without its own screen opens the list.
  final bool isPreview;

  static (IconData, Tone) _look(String type) => switch (type) {
    'lecture_cancelled' => (Icons.event_busy_rounded, Tone.danger),
    'lecture_postponed' => (Icons.schedule_rounded, Tone.warning),
    'room_changed' => (Icons.meeting_room_outlined, Tone.warning),
    'absence_warning' => (Icons.warning_amber_rounded, Tone.warning),
    'exam_denied' => (Icons.block_rounded, Tone.danger),
    'absence_excuse' => (Icons.verified_outlined, Tone.info),
    'student_request' => (Icons.description_outlined, Tone.info),
    'grade_published' => (Icons.school_outlined, Tone.success),
    'grade_appeal' => (Icons.rate_review_outlined, Tone.info),
    'exam_reminder' => (Icons.edit_note_rounded, Tone.info),
    'registration' => (Icons.menu_book_outlined, Tone.info),
    _ => (Icons.campaign_outlined, Tone.info),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isRead = item.isRead || ref.watch(locallyReadProvider).contains(item.id);
    final (icon, tone) = _look(item.type);
    final muted = context.text.bodySmall?.copyWith(color: context.palette.muted);
    return AppCard(
      padding: Gap.card,
      onTap: () {
        if (!isRead) ref.read(notificationActionsProvider).markRead(item.id);
        final route = Routes.forNotification(item.type, item.entityId);
        if (isPreview || route != Routes.notifications) Routes.open(context, route);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBubble(icon, color: context.palette.of(tone)),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StaffText(
                  item.title,
                  style: context.text.bodyMedium?.copyWith(
                    fontWeight: isRead ? FontWeight.w400 : FontWeight.w700,
                  ),
                ),
                if (item.body.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  StaffText(item.body, style: muted, maxLines: isPreview ? 2 : null),
                ],
                if (item.sentAt != null) ...[
                  const SizedBox(height: Gap.xs),
                  Text(
                    context.fmt.dateTime(item.sentAt!),
                    style: context.text.labelSmall?.copyWith(
                      color: context.palette.muted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!isRead)
            Semantics(
              label: context.l10n.newLabel,
              child: Container(
                width: 8,
                height: 8,
                margin: const EdgeInsetsDirectional.only(top: Gap.sm, start: Gap.sm),
                decoration: BoxDecoration(
                  color: context.palette.of(Tone.info),
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
