import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';

class Routes {
  Routes._();

  static const start = '/start';
  static const login = '/login';
  static const forcedPassword = '/new-password';

  // Bottom navigation.
  static const home = '/home';
  static const schedule = '/schedule';
  static const courses = '/courses';
  static const more = '/more';
  static const _tabs = {home, schedule, courses, more};

  /// Under home, so that "back" always has a place to go.
  static const scan = '/home/scan';

  static const attendance = '/attendance';
  static const exams = '/exams';
  static const grades = '/grades';
  static const gpaCalculator = '/grades/calculator';
  static const appeals = '/grades/appeals';
  static const requests = '/requests';
  static const newRequest = '/requests/new';
  static String request(String id) => '/requests/${Uri.encodeComponent(id)}';
  static const help = '/help';
  static const notifications = '/notifications';
  static const notificationSettings = '/notifications/settings';
  static const profile = '/profile';
  static const changePassword = '/profile/password';
  static const settings = '/settings';
  static const privacy = '/settings/privacy';
  static const about = '/settings/about';

  /// The screen for a notification, also for a push message or a reminder.
  static String forNotification(String type, String? entityId) => switch (type) {
    'lecture_cancelled' || 'lecture_postponed' || 'room_changed' || 'class_reminder' => schedule,
    'absence_warning' || 'exam_denied' || 'absence_excuse' => attendance,
    'registration' => courses,
    'exam_reminder' => exams,
    'grade_published' => grades,
    'grade_appeal' => appeals,
    'student_request' => entityId == null ? requests : request(entityId),
    _ => notifications,
  };

  /// The screen for an item of "What do I need to do now?".
  static String forTask(String screen, String? entityId) => switch (screen) {
    'change_password' => changePassword,
    'registration' => courses,
    'exams' => exams,
    'attendance' => attendance,
    'grade_appeals' => appeals,
    'requests' => entityId == null ? requests : request(entityId),
    _ => notifications,
  };

  /// Tabs are switched, other screens open on top.
  static void open(BuildContext context, String route) =>
      openWith(GoRouter.of(context), route);

  static void openWith(GoRouter router, String route) =>
      _tabs.contains(route) ? router.go(route) : router.push(route);
}

/// Where the student must be. Null means "stay here".
///
/// The order matters: first the login, then a temporary password, and only then
/// the attendance session that was opened from a QR.
String? redirectFor(AuthState auth, String path, {required bool hasPendingAttendance}) {
  String? to(String target) => path == target ? null : target;
  switch (auth) {
    case AuthChecking() || AuthCheckFailed():
      return to(Routes.start);
    case SignedOut():
      return to(Routes.login);
    case SignedIn(:final student):
      if (student.mustChangePassword) return to(Routes.forcedPassword);
      if (path case Routes.start || Routes.login || Routes.forcedPassword || '/') {
        return hasPendingAttendance ? Routes.scan : Routes.home;
      }
      return null;
  }
}
