import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/failure.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/loader.dart';
import '../domain/notification.dart';

final notificationsProvider = Loader.provider(
  '/api/notifications',
  (json) => json.list('notifications', AppNotification.fromJson),
  saveAs: 'notifications',
);

/// Read on this phone but maybe not yet in the loaded list.
final locallyReadProvider = StateProvider.autoDispose<Set<String>>((ref) => const {});

final unreadCountProvider = Provider.autoDispose<int>((ref) {
  final read = ref.watch(locallyReadProvider);
  final items = ref.watch(notificationsProvider).valueOrNull?.data ?? const [];
  return items.where((item) => !item.isRead && !read.contains(item.id)).length;
});

final switchesProvider = Loader.provider(
  '/api/notifications/preferences',
  switchesFrom,
  saveAs: 'notification_switches',
);

final notificationActionsProvider = Provider((ref) => NotificationActions(ref));

class NotificationActions {
  NotificationActions(this._ref);

  final Ref _ref;

  Future<void> markRead(String id) async {
    final read = _ref.read(locallyReadProvider.notifier);
    read.state = {...read.state, id};
    try {
      await _ref.read(apiProvider).patch('/api/notifications/$id/read');
    } on Failure {
      // It stays read on the screen and is unread again after a refresh.
    }
  }

  Future<Failure?> setSwitch(String name, bool value) async {
    try {
      await _ref.read(apiProvider).put('/api/notifications/preferences', {name: value});
      await _ref.read(switchesProvider.notifier).refresh();
      return null;
    } on Failure catch (failure) {
      return failure;
    }
  }
}
