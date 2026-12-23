import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/di/providers.dart';
import 'core/links/link_listener.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/settings_controller.dart';
import 'core/utils/format.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/splash_view.dart';
import 'features/home/presentation/home_providers.dart';
import 'features/notifications/presentation/notification_providers.dart';
import 'features/notifications/presentation/push_setup.dart';
import 'features/reminders/presentation/reminder_controller.dart';

class CollegeApp extends ConsumerStatefulWidget {
  const CollegeApp({super.key});

  @override
  ConsumerState<CollegeApp> createState() => _CollegeAppState();
}

class _CollegeAppState extends ConsumerState<CollegeApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    ref.read(linkListenerProvider);
    ref.listenManual(authProvider, (previous, next) {
      if (next is SignedIn && previous is! SignedIn) _startNotificationsAfterSplash();
    });
    ref.listenManual(splashDoneProvider, (_, _) => _startNotificationsAfterSplash());
    // Reminders are written in the language of the app.
    ref.listenManual(shownLocaleProvider, (_, _) => _planReminders());
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    Future.microtask(ref.read(authProvider.notifier).start);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _planReminders() {
    if (ref.read(authProvider) is SignedIn) unawaited(ref.read(reminderProvider.notifier).plan());
  }

  /// The app may have been in the background since yesterday.
  void _onResume() {
    if (ref.read(authProvider) is! SignedIn) return;
    for (final provider in [comingClassesProvider, tasksProvider, notificationsProvider]) {
      if (ref.exists(provider)) unawaited(ref.read(provider.notifier).refresh());
    }
    _planReminders();
  }

  /// Not over the splash: it may ask for a permission, or open a screen.
  void _startNotificationsAfterSplash() {
    if (ref.read(splashDoneProvider) && ref.read(authProvider) is SignedIn) {
      unawaited(_startNotifications());
    }
  }

  Future<void> _startNotifications() async {
    final l10n = lookupAppLocalizations(ref.read(shownLocaleProvider));
    final reminders = ref.read(reminderProvider.notifier);
    final push = ref.read(pushSetupProvider);
    await ref.read(reminderServiceProvider).start((payload) => _openFor(payload, null));
    await reminders.askOnce();
    await reminders.plan();
    await push.start(onOpen: _openFor, channelName: l10n.notifications);
  }

  void _openFor(String type, String? entityId) {
    if (type.isEmpty) return;
    Routes.openWith(ref.read(routerProvider), Routes.forNotification(type, entityId));
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => context.l10n.facultyName,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ref.watch(themeModeProvider),
    themeAnimationDuration: Motion.quick,
    locale: ref.watch(localeProvider),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: ref.watch(routerProvider),
    // Dark status bar icons on light pages. The splash has its own style.
    builder: (context, child) => AnnotatedRegion(
      value: Theme.of(context).brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: child!,
    ),
  );
}

/// A release that was built without a server address says so, and does not
/// pretend that the network is broken.
class MissingAddressApp extends StatelessWidget {
  const MissingAddressApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(Gap.xl),
              child: Text(
                context.l10n.missingAddress,
                style: context.text.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
