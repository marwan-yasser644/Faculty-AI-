import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/reminder_plan.dart';
import 'reminder_controller.dart';

/// The class reminder, in the notification settings.
class ReminderSettings extends ConsumerStatefulWidget {
  const ReminderSettings({super.key});

  @override
  ConsumerState<ReminderSettings> createState() => _ReminderSettingsState();
}

class _ReminderSettingsState extends ConsumerState<ReminderSettings> {
  /// False when Android may show reminders some minutes late.
  bool _isExact = true;

  @override
  void initState() {
    super.initState();
    _checkExact();
  }

  Future<void> _checkExact() async {
    final isExact = await ref.read(reminderServiceProvider).canBeExact();
    if (mounted) setState(() => _isExact = isExact);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final minutes = ref.watch(reminderProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.classReminder),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.classReminderHelp),
              const SizedBox(height: Gap.sm),
              Wrap(
                spacing: Gap.sm,
                children: [
                  for (final choice in classReminderChoices)
                    ChoiceChip(
                      label: Text(choice == 0 ? l10n.reminderOff : l10n.inMinutes(choice)),
                      selected: choice == minutes,
                      showCheckmark: false,
                      onSelected: (_) async {
                        final isAllowed = await ref
                            .read(reminderProvider.notifier)
                            .choose(choice);
                        if (!isAllowed && context.mounted) {
                          showMessage(context, l10n.notificationsBlocked, isError: true);
                        }
                      },
                    ),
                ],
              ),
              if (!_isExact && minutes > 0) ...[
                const SizedBox(height: Gap.sm),
                InfoLine(Icons.info_outline_rounded, l10n.reminderMayBeLate),
                AppButton(
                  label: l10n.allowExact,
                  kind: ButtonKind.text,
                  isWide: false,
                  onPressed: () async {
                    await ref.read(reminderServiceProvider).askExact();
                    await _checkExact();
                    await ref.read(reminderProvider.notifier).plan();
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
