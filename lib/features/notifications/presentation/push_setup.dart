import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/failure.dart';
import '../../../core/services/reminder_service.dart';

/// The phone shows the message by itself while the app is closed.
@pragma('vm:entry-point')
Future<void> onBackgroundPush(RemoteMessage message) async {}

/// Starts Firebase when its files are in the build. Without them the app works
/// as usual and only push messages are missing.
Future<bool> startFirebase() async {
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(onBackgroundPush);
    return true;
  } catch (error) {
    debugPrint('[Push] Firebase is not configured, push messages are off.');
    return false;
  }
}

final pushSetupProvider = Provider((ref) => PushSetup(ref));

class PushSetup {
  PushSetup(this._ref);

  final Ref _ref;
  bool _isListening = false;

  /// Runs after each login, because logout removes the phone on the server.
  Future<void> start({
    required void Function(String type, String? entityId) onOpen,
    required String channelName,
  }) async {
    if (!await _ref.read(firebaseReadyProvider)) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      // The backend sends with device tokens, so the new installation ids do
      // not fit yet.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null) await _register(token);
      if (_isListening) return;
      _isListening = true;

      void open(RemoteMessage message) =>
          onOpen('${message.data['type'] ?? ''}', message.data['related_entity_id']?.toString());
      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen(_register);
      FirebaseMessaging.onMessageOpenedApp.listen(open);
      // While the app is open Android does not show the message by itself.
      FirebaseMessaging.onMessage.listen((message) {
        final shown = message.notification;
        if (shown == null) return;
        _ref
            .read(reminderServiceProvider)
            .showNow(
              Reminder(
                id: message.messageId.hashCode & 0x7fffffff,
                at: DateTime.now(),
                title: shown.title ?? '',
                body: shown.body ?? '',
                payload: '${message.data['type'] ?? ''}',
              ),
              channelName: channelName,
            );
      });
      final first = await messaging.getInitialMessage();
      if (first != null) open(first);
    } catch (error) {
      debugPrint('[Push] could not start: $error');
    }
  }

  Future<void> _register(String token) async {
    try {
      await _ref.read(apiProvider).post('/api/notifications/register-device', {
        'fcm_token': token,
        'device_id': await _ref.read(secureStoreProvider).deviceId(),
      });
    } on Failure {
      // Tried again at the next start.
    }
  }
}
