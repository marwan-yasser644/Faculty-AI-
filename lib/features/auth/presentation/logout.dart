import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_controller.dart';

/// Always asks first, so one wrong tap does not log the student out.
Future<void> askToLogOut(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final controller = ref.read(authProvider.notifier);
  final yes = await confirm(
    context,
    title: l10n.logout,
    message: l10n.logoutQuestion,
    action: l10n.logout,
  );
  if (yes) await controller.logout();
}
