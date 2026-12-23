import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/api.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/loader.dart';
import '../../home/presentation/home_providers.dart';
import '../../schedule/presentation/schedule_providers.dart';
import '../domain/course.dart';
import '../domain/registration.dart';

final registrationProvider = Loader.provider(
  '/api/registration',
  Registration.fromJson,
  saveAs: 'registration',
);

final availableCoursesProvider = Loader.provider(
  '/api/courses/available',
  (json) => json.list('courses', Course.fromJson),
  saveAs: 'courses',
);

/// Free seats change every second, so groups are never shown from a copy.
final courseGroupsProvider = StateNotifierProvider.autoDispose
    .family<Loader<CourseGroups>, AsyncValue<Loaded<CourseGroups>>, String>(
      (ref, courseId) => Loader(
        ref.watch(apiProvider),
        ref.watch(localStoreProvider),
        '/api/courses/$courseId/groups',
        CourseGroups.fromJson,
        now: ref.watch(clockProvider),
      ),
    );

final registrationActionsProvider = Provider((ref) => RegistrationActions(ref));

/// Changes to the registration. Each one returns the problem, or null, and
/// loads the pages that show the result again.
class RegistrationActions {
  RegistrationActions(this._ref);

  final Ref _ref;

  Api get _api => _ref.read(apiProvider);

  /// True in [isPending] when the advisor must approve first.
  Future<({Failure? problem, bool isPending})> register(
    String courseId,
    List<String> groupIds,
  ) async {
    var isPending = false;
    final problem = await _run(() async {
      final answer = await _api.post('/api/courses/register', {
        'course_id': courseId,
        'group_ids': groupIds,
      });
      isPending = answer.str('status') == 'pending';
    });
    return (problem: problem, isPending: isPending);
  }

  Future<Failure?> chooseGroups(String courseId, List<String> groupIds) =>
      _run(() => _api.put('/api/courses/$courseId/groups', {'group_ids': groupIds}));

  Future<Failure?> drop(String courseId) => _run(() => _api.delete('/api/courses/drop/$courseId'));

  Future<Failure?> joinWaiting(String courseId, String? groupId) => _run(
    () => _api.post('/api/courses/waitlist', {'course_id': courseId, 'group_id': ?groupId}),
  );

  Future<Failure?> leaveWaiting(String id) => _run(() => _api.delete('/api/courses/waitlist/$id'));

  Future<Failure?> _run(Future<void> Function() change) async {
    Failure? problem;
    try {
      await change();
    } on Failure catch (failure) {
      problem = failure;
    }
    // Also after a refusal: the seats or the period may have changed.
    _ref
      ..invalidate(registrationProvider)
      ..invalidate(availableCoursesProvider)
      ..invalidate(courseGroupsProvider)
      ..invalidate(weekProvider)
      ..invalidate(comingClassesProvider)
      ..invalidate(tasksProvider);
    return problem;
  }
}
