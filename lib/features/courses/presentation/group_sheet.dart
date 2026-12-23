import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../../schedule/domain/schedule.dart';
import '../../schedule/presentation/class_card.dart';
import '../domain/registration.dart';
import 'registration_providers.dart';

/// Chooses one group for each needed type, then registers.
///
/// With [isRegistered] it changes the groups of a course the student has.
Future<void> showGroupSheet(
  BuildContext context, {
  required String courseId,
  required String courseName,
  bool isRegistered = false,
}) => showAppSheet<void>(
  context,
  (_) => _GroupSheet(courseId: courseId, courseName: courseName, isRegistered: isRegistered),
);

class _GroupSheet extends ConsumerStatefulWidget {
  const _GroupSheet({
    required this.courseId,
    required this.courseName,
    required this.isRegistered,
  });

  final String courseId;
  final String courseName;
  final bool isRegistered;

  @override
  ConsumerState<_GroupSheet> createState() => _GroupSheetState();
}

class _GroupSheetState extends ConsumerState<_GroupSheet> {
  /// Group id by type. Null until the groups are loaded.
  Map<String, String>? _choice;
  bool _isBusy = false;
  Object? _problem;

  Future<void> _submit(Map<String, String> choice) async {
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    final l10n = context.l10n;
    final actions = ref.read(registrationActionsProvider);
    final ids = choice.values.toList();
    final String done;
    final Object? problem;
    if (widget.isRegistered) {
      problem = await actions.chooseGroups(widget.courseId, ids);
      done = l10n.groupsSaved;
    } else {
      final result = await actions.register(widget.courseId, ids);
      problem = result.problem;
      done = result.isPending ? l10n.waitingForAdvisor : l10n.registered;
    }
    if (!mounted) return;
    if (problem == null) {
      showMessage(context, done, isDone: true);
      Navigator.pop(context);
    } else {
      setState(() {
        _isBusy = false;
        _problem = problem;
        _choice = null; // The seats may have changed.
      });
    }
  }

  Future<void> _joinWaiting(String groupId) async {
    final l10n = context.l10n;
    setState(() => _isBusy = true);
    final problem = await ref
        .read(registrationActionsProvider)
        .joinWaiting(widget.courseId, groupId);
    if (!mounted) return;
    if (problem == null) {
      showMessage(context, l10n.joinedWaiting, isDone: true);
      Navigator.pop(context);
    } else {
      setState(() {
        _isBusy = false;
        _problem = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = courseGroupsProvider(widget.courseId);
    final value = ref.watch(provider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.courseName, style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        if (_problem != null) ...[
          Semantics(
            liveRegion: true,
            child: AppCard(tone: Tone.danger, child: Text(context.fmt.problem(_problem!))),
          ),
          const SizedBox(height: Gap.sm),
        ],
        ...value.when(
          loading: () => const [
            SkeletonList(heights: [96, 96, 52], isInside: true),
          ],
          error: (error, _) => [
            ErrorState(error, onRetry: ref.read(provider.notifier).retry),
          ],
          data: (loaded) => _form(loaded.data),
        ),
      ],
    );
  }

  List<Widget> _form(CourseGroups groups) {
    final l10n = context.l10n;
    final choice = _choice ?? groups.startingChoice;
    final isComplete = groups.requiredTypes.every(choice.containsKey);
    final waitingIn = {
      for (final place
          in ref.watch(registrationProvider).valueOrNull?.data.waiting ?? const <WaitingPlace>[])
        ?place.groupId,
    };
    return [
      if (groups.requiredTypes.isEmpty) Text(l10n.noGroupsNeeded),
      for (final type in groups.requiredTypes) ...[
        SectionTitle(l10n.chooseType(classTypeFrom(type).label(l10n))),
        for (final group in groups.of(type))
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.sm),
            child: _GroupOption(
              group: group,
              isSelected: choice[type] == group.id,
              isWaiting: waitingIn.contains(group.id),
              onSelect: _isBusy || !group.canChoose
                  ? null
                  : () => setState(() => _choice = {...choice, type: group.id}),
              onWait: _isBusy ? null : () => _joinWaiting(group.id),
            ),
          ),
      ],
      const SizedBox(height: Gap.lg),
      AppButton(
        label: widget.isRegistered ? l10n.saveGroups : l10n.confirmRegister,
        isLoading: _isBusy,
        onPressed: isComplete ? () => _submit(choice) : null,
      ),
    ];
  }
}

class _GroupOption extends StatelessWidget {
  const _GroupOption({
    required this.group,
    required this.isSelected,
    required this.isWaiting,
    required this.onSelect,
    required this.onWait,
  });

  final CourseGroup group;
  final bool isSelected;
  final bool isWaiting;
  final VoidCallback? onSelect;
  final VoidCallback? onWait;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final free = group.freeSeats;
    final conflict = group.conflictsWith;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      enabled: onSelect != null,
      child: AppCard(
        tone: isSelected ? Tone.info : null,
        onTap: onSelect,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: group.canChoose ? context.colors.primary : context.palette.muted,
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Gap.sm,
                    runSpacing: Gap.xs,
                    children: [
                      Text(group.name, style: context.text.titleSmall),
                      if (group.isFull)
                        StatusChip(l10n.groupFull, tone: Tone.danger)
                      else if (free != null)
                        StatusChip(l10n.freeSeats(free), tone: Tone.success),
                    ],
                  ),
                  GroupTimes(group),
                  if (conflict != null)
                    InfoLine(
                      Icons.event_busy_rounded,
                      l10n.conflictsWith(conflict),
                      tone: Tone.danger,
                    ),
                  if (group.isFull && !group.isMine)
                    isWaiting
                        ? InfoLine(Icons.hourglass_top_rounded, l10n.onWaitingList)
                        : AppButton(
                            label: l10n.joinWaiting,
                            kind: ButtonKind.text,
                            isWide: false,
                            onPressed: onWait,
                          ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Day, time, room and teacher of a group.
class GroupTimes extends StatelessWidget {
  const GroupTimes(this.group, {super.key});

  final CourseGroup group;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final time in group.times)
          InfoLine(
            Icons.schedule_rounded,
            '${context.l10n.dateAtTime(
              fmt.weekday(time.at(time.start)),
              fmt.timeRange(time.at(time.start), time.at(time.end)),
            )}\n${time.room}',
          ),
        if (group.instructor.isNotEmpty) InfoLine(Icons.person_outline_rounded, group.instructor),
      ],
    );
  }
}
