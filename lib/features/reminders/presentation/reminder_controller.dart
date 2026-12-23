import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/failure.dart';
import '../../../core/theme/settings_controller.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/json.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../exams/domain/exam.dart';
import '../../notifications/domain/notification.dart';
import '../../schedule/domain/schedule.dart';
import '../domain/reminder_plan.dart';

/// Minutes before each class. The state is the choice of the student.
class ReminderController extends StateNotifier<int> {
  ReminderController(this._ref) : super(_ref.read(localStoreProvider).getInt(_key) ?? 0);

  static const _key = 'class_reminder_minutes';
  static const _asked = 'asked_for_notifications';

  final Ref _ref;

  /// False when the phone does not allow notifications.
  Future<bool> choose(int minutes) async {
    if (minutes > 0 && !await _ref.read(reminderServiceProvider).askPermission()) return false;
    state = minutes;
    await _ref.read(localStoreProvider).setInt(_key, minutes);
    await plan();
    return true;
  }

  /// Asks one time after the first login. Exam reminders need it too.
  Future<void> askOnce() async {
    final store = _ref.read(localStoreProvider);
    if (store.getInt(_asked) == 1) return;
    await store.setInt(_asked, 1);
    await _ref.read(reminderServiceProvider).askPermission();
  }

  int _run = 0;

  /// Reads this week, the next one and the exams, and plans every reminder
  /// again. Without internet it uses the saved copies, which are also what the
  /// schedule screen shows offline.
  Future<void> plan() async {
    final run = ++_run;
    final now = _ref.read(clockProvider)();
    final week = weekStart(now);
    final (first, second, exams, switches) = await (
      _read('/api/schedule/weekly', 'week.${dateParam(week)}', week),
      _read('/api/schedule/weekly', 'week.${dateParam(addDays(week, 7))}', addDays(week, 7)),
      _read('/api/exams', 'exams'),
      _read('/api/notifications/preferences', 'notification_switches'),
    ).wait;
    // A newer run or a logout happened while this one was reading.
    if (run != _run || _ref.read(authProvider) is! SignedIn) return;

    final l10n = lookupAppLocalizations(_ref.read(shownLocaleProvider));
    await _ref
        .read(reminderServiceProvider)
        .replaceAll(
          planReminders(
            classes: [
              for (final json in [first, second])
                for (final day in WeekSchedule.fromJson(json).days) ...day.classes,
            ],
            classMinutes: state,
            exams: ExamList.fromJson(exams).exams,
            remindExams: switchesFrom(switches)['exam_reminder']!,
            now: now,
            fmt: Fmt(l10n),
          ),
          channelName: l10n.reminders,
        );
  }

  Future<Json> _read(String path, String saveAs, [DateTime? week]) async {
    final store = _ref.read(localStoreProvider);
    try {
      final json = await _ref
          .read(apiProvider)
          .get(path, query: week == null ? null : {'week_start': dateParam(week)});
      if (_ref.read(authProvider) is SignedIn) {
        await store.save(saveAs, json, at: _ref.read(clockProvider)());
      }
      return json;
    } on Failure {
      return store.saved(saveAs)?.data ?? {};
    }
  }
}

final reminderProvider = StateNotifierProvider<ReminderController, int>(ReminderController.new);
