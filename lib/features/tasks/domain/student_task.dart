import '../../../core/utils/json.dart';

/// Something the student must do now. The backend calculates it.
class StudentTask {
  StudentTask.fromJson(Json json)
    : id = json.str('id'),
      type = json.str('type'),
      title = json.str('title'),
      message = json.str('message'),
      deadline = json.time('deadline'),
      isUrgent = json.str('priority') == 'high',
      screen = json.str('screen'),
      entityId = json.strOrNull('entity_id');

  final String id;
  final String type;
  final String title;
  final String message;
  final DateTime? deadline;
  final bool isUrgent;
  final String screen;
  final String? entityId;
}
