import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class Reminder {
  const Reminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;

  /// The notification type, which decides the screen that a tap opens.
  final String payload;
}

/// Notifications that the phone shows by itself, without a server.
abstract class ReminderService {
  /// [onTap] gets the payload of a notification the student tapped.
  Future<void> start(void Function(String payload) onTap);

  /// Asks the phone for permission. Returns false when it was refused.
  Future<bool> askPermission();

  /// Android may delay reminders some minutes until the student allows exact ones.
  Future<bool> canBeExact();
  Future<void> askExact();

  /// Replaces every planned reminder with [reminders].
  Future<void> replaceAll(List<Reminder> reminders, {required String channelName});

  Future<void> showNow(Reminder reminder, {required String channelName});
}

class LocalReminderService implements ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _started = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> start(void Function(String payload) onTap) async {
    if (_started) return;
    _started = true;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) => onTap(response.payload ?? ''),
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        onTap(launch!.notificationResponse?.payload ?? '');
      }
    } catch (error) {
      debugPrint('[Reminders] not available: $error');
    }
  }

  @override
  Future<bool> askPermission() async {
    try {
      if (_android != null) return await _android!.requestNotificationsPermission() ?? false;
      return await _plugin
              .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
              ?.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> canBeExact() async {
    try {
      return await _android?.canScheduleExactNotifications() ?? true;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> askExact() async {
    try {
      await _android?.requestExactAlarmsPermission();
    } catch (error) {
      debugPrint('[Reminders] no exact alarm page: $error');
    }
  }

  NotificationDetails _details(String channelName) => NotificationDetails(
    android: AndroidNotificationDetails(
      'college',
      channelName,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  @override
  Future<void> replaceAll(List<Reminder> reminders, {required String channelName}) async {
    try {
      await _plugin.cancelAllPendingNotifications();
      if (reminders.isEmpty) return;
      // Without the exact permission Android may be some minutes late.
      final exact = await _android?.canScheduleExactNotifications() ?? false;
      for (final reminder in reminders) {
        await _plugin.zonedSchedule(
          id: reminder.id,
          title: reminder.title,
          body: reminder.body,
          payload: reminder.payload,
          // A fixed moment, so the time zone name does not matter.
          scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
          notificationDetails: _details(channelName),
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (error) {
      debugPrint('[Reminders] could not plan: $error');
    }
  }

  @override
  Future<void> showNow(Reminder reminder, {required String channelName}) => _plugin.show(
    id: reminder.id,
    title: reminder.title,
    body: reminder.body,
    payload: reminder.payload,
    notificationDetails: _details(channelName),
  );
}
