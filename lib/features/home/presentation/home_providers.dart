import '../../../core/utils/json.dart';
import '../../../core/utils/loader.dart';
import '../../schedule/domain/schedule.dart';
import '../../tasks/domain/student_task.dart';

/// The classes of today and the next seven days.
final comingClassesProvider = Loader.provider(
  '/api/student/dashboard',
  (json) => [
    ...ClassTime.listFrom(json, 'today_lectures'),
    ...ClassTime.listFrom(json, 'upcoming_lectures'),
  ],
  saveAs: 'dashboard',
);

final tasksProvider = Loader.provider(
  '/api/student/tasks',
  (json) => json.list('tasks', StudentTask.fromJson),
  saveAs: 'tasks',
);
