import '../../../core/utils/json.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.sentAt,
    required this.isRead,
    this.entityId,
  });

  AppNotification.fromJson(Json json)
    : this(
        id: json.str('id'),
        type: json.str('type'),
        title: json.str('title'),
        body: json.str('body'),
        sentAt: json.time('sent_at'),
        isRead: json.flag('is_read'),
        entityId: json.strOrNull('related_entity_id'),
      );

  final String id;
  final String type;
  final String title;
  final String body;
  final DateTime? sentAt;
  final bool isRead;
  final String? entityId;
}

/// The push switches of the student. The key is the server name.
const notificationSwitches = [
  'lecture_cancelled',
  'lecture_postponed',
  'room_changed',
  'exam_reminder',
  'assignment_reminder',
  'announcement',
];

Map<String, bool> switchesFrom(Json json) => {
  for (final name in notificationSwitches) name: json[name] != false,
};
