import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../../reminders/presentation/reminder_controller.dart';
import '../../reminders/presentation/reminder_settings.dart';
import '../domain/notification.dart';
import 'notification_providers.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  static (IconData, String) _look(AppLocalizations l10n, String name) => switch (name) {
    'lecture_cancelled' => (Icons.event_busy_rounded, l10n.switchCancelled),
    'lecture_postponed' => (Icons.update_rounded, l10n.switchPostponed),
    'room_changed' => (Icons.meeting_room_outlined, l10n.switchRoom),
    'exam_reminder' => (Icons.edit_calendar_outlined, l10n.switchExams),
    'assignment_reminder' => (Icons.assignment_outlined, l10n.switchAssignments),
    _ => (Icons.campaign_outlined, l10n.switchAnnouncements),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationSettings)),
      body: SafeArea(
        child: AsyncView(
          provider: switchesProvider,
          builder: (context, switches) => ListView(
            padding: Gap.page,
            children: [
              Text(
                l10n.switchesHelp,
                style: context.text.bodyMedium?.copyWith(color: context.palette.muted),
              ),
              const SizedBox(height: Gap.lg),
              AppCardList(
                children: [
                  for (final name in notificationSwitches)
                    SwitchListTile(
                      secondary: IconBubble(
                        _look(l10n, name).$1,
                        color: context.palette.of(Tone.info),
                        size: 18,
                      ),
                      title: Text(_look(l10n, name).$2),
                      value: switches[name] ?? true,
                      onChanged: (value) async {
                        final reminders = ref.read(reminderProvider.notifier);
                        final problem = await ref
                            .read(notificationActionsProvider)
                            .setSwitch(name, value);
                        if (problem != null && context.mounted) {
                          showMessage(context, context.fmt.problem(problem), isError: true);
                        }
                        if (name == 'exam_reminder') {
                          await reminders.plan();
                        }
                      },
                    ),
                ],
              ),
              const ReminderSettings(),
            ],
          ),
        ),
      ),
    );
  }
}
