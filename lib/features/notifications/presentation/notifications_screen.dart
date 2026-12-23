import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import 'notification_card.dart';
import 'notification_providers.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.notifications),
      actions: [
        IconButton(
          tooltip: context.l10n.notificationSettings,
          icon: const Icon(Icons.tune_rounded),
          onPressed: () => context.push(Routes.notificationSettings),
        ),
      ],
    ),
    body: SafeArea(
      child: AsyncView(
        provider: notificationsProvider,
        isEmpty: (items) => items.isEmpty,
        empty: MessageState(
          icon: Icons.notifications_none_rounded,
          title: context.l10n.noNotifications,
          message: context.l10n.noNotificationsText,
          action: context.l10n.notificationSettings,
          onAction: () => context.push(Routes.notificationSettings),
        ),
        builder: (context, items) => ListView.separated(
          padding: Gap.page,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
          itemBuilder: (_, index) => NotificationCard(items[index]),
        ),
      ),
    ),
  );
}
