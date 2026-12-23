import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/attendance/presentation/attendance_screen.dart';
import '../../features/attendance/presentation/scan_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/change_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_view.dart';
import '../../features/auth/presentation/start_screen.dart';
import '../../features/courses/presentation/courses_screen.dart';
import '../../features/exams/presentation/exams_screen.dart';
import '../../features/grades/presentation/appeals_screen.dart';
import '../../features/grades/presentation/gpa_calculator_screen.dart';
import '../../features/grades/presentation/grades_screen.dart';
import '../../features/help/presentation/help_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notifications/presentation/notification_settings_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/requests/presentation/new_request_screen.dart';
import '../../features/requests/presentation/request_screen.dart';
import '../../features/requests/presentation/requests_screen.dart';
import '../../features/schedule/presentation/schedule_screen.dart';
import '../../features/settings/presentation/info_screens.dart';
import '../../features/settings/presentation/more_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../links/link_listener.dart';
import 'app_shell.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  final changes = ValueNotifier(0);
  ref.onDispose(changes.dispose);
  ref.listen(authProvider, (_, _) => changes.value++);
  ref.listen(splashDoneProvider, (_, _) => changes.value++);

  GoRoute screen(String path, Widget child) =>
      GoRoute(path: path, parentNavigatorKey: rootKey, builder: (_, _) => child);

  StatefulShellBranch tab(String path, Widget child, [List<GoRoute> routes = const []]) =>
      StatefulShellBranch(
        routes: [GoRoute(path: path, builder: (_, _) => child, routes: routes)],
      );

  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: Routes.start,
    refreshListenable: changes,
    // Links are read by the link listener, never by the router.
    overridePlatformDefaultLocation: true,
    redirect: (_, state) => redirectFor(
      ref.read(splashDoneProvider) ? ref.read(authProvider) : const AuthChecking(),
      state.matchedLocation,
      hasPendingAttendance: ref.read(pendingAttendanceProvider) != null,
    ),
    routes: [
      screen(Routes.start, const StartScreen()),
      // The login page starts as a copy of the splash and moves by itself.
      GoRoute(
        path: Routes.login,
        parentNavigatorKey: rootKey,
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 450),
          transitionsBuilder: (_, _, _, child) => child,
          child: const LoginScreen(),
        ),
      ),
      screen(Routes.forcedPassword, const ChangePasswordScreen(isForced: true)),
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: rootKey,
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          tab(Routes.home, const HomeScreen(), [screen('scan', const ScanScreen())]),
          tab(Routes.schedule, const ScheduleScreen()),
          tab(Routes.courses, const CoursesScreen()),
          tab(Routes.more, const MoreScreen()),
        ],
      ),
      screen(Routes.attendance, const AttendanceScreen()),
      screen(Routes.exams, const ExamsScreen()),
      screen(Routes.grades, const GradesScreen()),
      screen(Routes.gpaCalculator, const GpaCalculatorScreen()),
      screen(Routes.appeals, const AppealsScreen()),
      screen(Routes.requests, const RequestsScreen()),
      screen(Routes.newRequest, const NewRequestScreen()),
      GoRoute(
        path: '/requests/:id',
        parentNavigatorKey: rootKey,
        builder: (_, state) => RequestScreen(state.pathParameters['id']!),
      ),
      screen(Routes.help, const HelpScreen()),
      screen(Routes.notifications, const NotificationsScreen()),
      screen(Routes.notificationSettings, const NotificationSettingsScreen()),
      screen(Routes.profile, const ProfileScreen()),
      screen(Routes.changePassword, const ChangePasswordScreen()),
      screen(Routes.settings, const SettingsScreen()),
      screen(Routes.privacy, const PrivacyScreen()),
      screen(Routes.about, const AboutScreen()),
    ],
  );
  ref.onDispose(router.dispose);

  // A link that arrives while the student is inside the app. If the scan
  // screen is already open it takes the link by itself.
  ref.listen(pendingAttendanceProvider, (_, session) {
    // During the splash the redirect takes the link, when the splash ends.
    if (!ref.read(splashDoneProvider)) return;
    final auth = ref.read(authProvider);
    if (session == null || auth is! SignedIn || auth.student.mustChangePassword) return;
    final top = router.routerDelegate.currentConfiguration;
    if (top.isNotEmpty && top.last.matchedLocation != Routes.scan) router.push(Routes.scan);
  });

  return router;
});
