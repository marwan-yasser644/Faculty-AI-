import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_controller.dart';
import 'splash_view.dart';

/// The splash while the saved login is checked. If the check fails and nothing
/// is saved on the phone, it says why and offers to try again.
class StartScreen extends ConsumerWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (auth is! AuthCheckFailed || !ref.watch(splashDoneProvider)) return const SplashView();
    final controller = ref.read(authProvider.notifier);
    return Scaffold(
      body: SafeArea(
        child: CenteredScroll(
          child: ErrorState(
            auth.failure,
            onRetry: controller.start,
            isBusy: auth.isRetrying,
            secondary: AppButton(
              label: context.l10n.logout,
              kind: ButtonKind.text,
              onPressed: auth.isRetrying ? null : controller.logout,
            ),
          ),
        ),
      ),
    );
  }
}
