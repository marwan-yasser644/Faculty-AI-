import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/logout.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    LinkTile link(IconData icon, String title, String route) =>
        LinkTile(icon: icon, title: title, onTap: () => context.push(route));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.more)),
      body: SafeArea(
        child: ListView(
          padding: Gap.page,
          children: [
            AppCardList(
              children: [
                link(Icons.edit_calendar_outlined, l10n.exams, Routes.exams),
                link(Icons.school_outlined, l10n.grades, Routes.grades),
                link(Icons.fact_check_outlined, l10n.myAttendance, Routes.attendance),
                link(Icons.description_outlined, l10n.requests, Routes.requests),
              ],
            ),
            const SizedBox(height: Gap.lg),
            AppCardList(
              children: [
                link(Icons.notifications_outlined, l10n.notifications, Routes.notifications),
                link(Icons.help_outline_rounded, l10n.help, Routes.help),
              ],
            ),
            const SizedBox(height: Gap.lg),
            AppCardList(
              children: [
                link(Icons.person_outline_rounded, l10n.profile, Routes.profile),
                link(Icons.settings_outlined, l10n.settings, Routes.settings),
              ],
            ),
            const SizedBox(height: Gap.lg),
            AppButton(
              label: l10n.logout,
              icon: Icons.logout_rounded,
              kind: ButtonKind.secondary,
              onPressed: () => askToLogOut(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
