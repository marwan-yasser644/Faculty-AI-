import 'package:flutter/material.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../../tasks/domain/student_task.dart';

/// "What do I need to do now?" The most important first, as the server sorts it.
class TaskList extends StatefulWidget {
  const TaskList(this.tasks, {super.key});

  final List<StudentTask> tasks;

  /// More than this would push the classes of today off the screen.
  static const _few = 3;

  @override
  State<TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<TaskList> {
  bool _showsAll = false;

  static IconData _icon(String type) => switch (type) {
    'password_change' => Icons.lock_reset_rounded,
    'registration_open' => Icons.edit_note_rounded,
    'choose_group' => Icons.group_add_outlined,
    'registration_rejected' => Icons.report_gmailerrorred_rounded,
    'exam_soon' => Icons.edit_calendar_outlined,
    'attendance_limit' => Icons.warning_amber_rounded,
    'appeal_answered' => Icons.rate_review_outlined,
    'request_needs_info' || 'request_answered' => Icons.description_outlined,
    _ => Icons.task_alt_rounded,
  };

  /// The server writes Arabic. English says the same without the course name.
  static (String, String?) _text(AppLocalizations l10n, StudentTask task) {
    if (l10n.localeName == 'ar') return (task.title, task.message);
    final title = switch (task.type) {
      'password_change' => l10n.taskPassword,
      'registration_open' => l10n.taskRegistration,
      'choose_group' => l10n.taskGroup,
      'registration_rejected' => l10n.taskRejected,
      'exam_soon' => l10n.taskExam,
      'attendance_limit' => l10n.taskAbsence,
      'appeal_answered' => l10n.taskAppeal,
      'request_needs_info' => l10n.taskRequestInfo,
      'request_answered' => l10n.taskRequestAnswer,
      _ => null,
    };
    return title == null ? (task.title, task.message) : (title, null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tasks = widget.tasks;
    if (tasks.isEmpty) {
      return AppCard(
        child: InfoLine(Icons.task_alt_rounded, l10n.noTasks, tone: Tone.success),
      );
    }
    final isLong = tasks.length > TaskList._few;
    return AppCardList(
      children: [
        for (final task in isLong && !_showsAll ? tasks.take(TaskList._few) : tasks)
          _tile(context, task),
        if (isLong && !_showsAll)
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => setState(() => _showsAll = true),
              child: Text('${l10n.seeAll} (${tasks.length})'),
            ),
          ),
      ],
    );
  }

  Widget _tile(BuildContext context, StudentTask task) {
    final l10n = context.l10n;
    final (title, message) = _text(l10n, task);
    final deadline = switch (task.deadline) {
      final at? when task.type != 'exam_soon' => l10n.untilTime(context.fmt.dateTime(at)),
      // The time of an exam. The Arabic message already has it.
      final at? when l10n.localeName != 'ar' => context.fmt.dateTime(at),
      _ => null,
    };
    final muted = context.text.bodySmall?.copyWith(color: context.palette.muted);
    final tone = task.isUrgent
        ? Tone.danger
        : task.type == 'attendance_limit'
        ? Tone.warning
        : Tone.info;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.xs),
      leading: Icon(_icon(task.type), color: context.palette.of(tone)),
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message != null && message.isNotEmpty) Text(message),
          if (task.isUrgent || deadline != null)
            Padding(
              padding: const EdgeInsets.only(top: Gap.xs),
              child: Wrap(
                spacing: Gap.sm,
                runSpacing: Gap.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (task.isUrgent) StatusChip(l10n.urgent, tone: Tone.danger),
                  if (deadline != null) Text(deadline, style: muted),
                ],
              ),
            ),
        ],
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: context.palette.muted),
      onTap: () => Routes.open(context, Routes.forTask(task.screen, task.entityId)),
    );
  }
}
