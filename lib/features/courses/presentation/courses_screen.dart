import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../../schedule/presentation/class_card.dart';
import '../domain/course.dart';
import '../domain/registration.dart';
import 'group_sheet.dart';
import 'registration_banner.dart';
import 'registration_providers.dart';

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final guide = ref.watch(registrationProvider).valueOrNull?.data.guide ?? '';
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.courses),
          actions: [
            if (guide.isNotEmpty)
              IconButton(
                tooltip: l10n.howToRegister,
                icon: const Icon(Icons.help_outline_rounded),
                onPressed: () => showAppSheet<void>(
                  context,
                  (context) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.howToRegister, style: context.text.titleLarge),
                      const SizedBox(height: Gap.md),
                      StaffText(guide, style: context.text.bodyLarge),
                    ],
                  ),
                ),
              ),
          ],
          bottom: TabBar(tabs: [Tab(text: l10n.myCourses), Tab(text: l10n.addCourse)]),
        ),
        body: const SafeArea(child: TabBarView(children: [_MyCourses(), _Available()])),
      ),
    );
  }
}

class _MyCourses extends ConsumerWidget {
  const _MyCourses();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncView(
      provider: registrationProvider,
      builder: (context, registration) => ListView(
        padding: Gap.page,
        children: [
          RegistrationBanner(registration.period),
          const SizedBox(height: Gap.md),
          _HoursCard(registration),
          const SizedBox(height: Gap.lg),
          if (registration.requests.isEmpty)
            MessageState(
              icon: Icons.menu_book_outlined,
              title: l10n.noMyCourses,
              message: registration.period.state == PeriodState.open ? l10n.noMyCoursesText : null,
              action: registration.period.state == PeriodState.open ? l10n.addCourse : null,
              onAction: () => DefaultTabController.of(context).animateTo(1),
            ),
          for (final request in registration.requests)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: _RequestCard(request, canDrop: registration.period.canDrop),
            ),
          if (registration.waiting.isNotEmpty) ...[
            SectionTitle(l10n.waitingList),
            for (final place in registration.waiting)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: _WaitingCard(place),
              ),
          ],
        ],
      ),
    );
  }
}

class _HoursCard extends StatelessWidget {
  const _HoursCard(this.registration);

  final Registration registration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hours = registration.hours;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.hoursOf(hours.total, hours.max), style: context.text.titleMedium),
          const SizedBox(height: Gap.sm),
          Meter(hours.max == 0 ? 0 : hours.total / hours.max),
          const SizedBox(height: Gap.sm),
          if (hours.isBelowMin)
            InfoLine(Icons.info_outline_rounded, l10n.hoursMin(hours.min), tone: Tone.warning),
          if (hours.pending > 0)
            InfoLine(Icons.hourglass_top_rounded, l10n.hoursPending(hours.pending)),
          if (registration.advisorName != null)
            InfoLine(Icons.support_agent_outlined, l10n.advisorIs(registration.advisorName!)),
        ],
      ),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard(this.request, {required this.canDrop});

  final CourseRequest request;
  final bool canDrop;

  Future<void> _drop(BuildContext context, WidgetRef ref, String name) async {
    final l10n = context.l10n;
    final yes = await confirm(
      context,
      title: l10n.dropCourse,
      message: l10n.dropQuestion(name),
      action: l10n.dropCourse,
      isDanger: true,
    );
    if (!yes) return;
    final problem = await ref.read(registrationActionsProvider).drop(request.courseId);
    if (!context.mounted) return;
    showMessage(
      context,
      problem == null ? l10n.courseDropped : context.fmt.problem(problem),
      isError: problem != null,
      isDone: problem == null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = context.fmt.name(en: request.nameEn, ar: request.nameAr);
    final isRejected = request.status == RequestStatus.rejected;
    final (label, tone, icon) = switch (request.status) {
      RequestStatus.active => (l10n.statusRegistered, Tone.success, Icons.check_rounded),
      RequestStatus.pending => (l10n.statusPending, Tone.warning, Icons.hourglass_top_rounded),
      RequestStatus.rejected => (l10n.statusRejected, Tone.danger, Icons.close_rounded),
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CourseTitle(name, l10n.codeAndHours(request.code, request.creditHours)),
          const SizedBox(height: Gap.sm),
          StatusChip(label, tone: tone, icon: icon),
          if (request.reason != null)
            InfoLine(
              Icons.chat_bubble_outline_rounded,
              l10n.reasonIs(request.reason!),
              tone: isRejected ? Tone.danger : null,
            ),
          if (!isRejected)
            for (final group in request.groups) ...[
              const Divider(height: Gap.xl),
              Text(
                l10n.typeAndGroup(group.classType.label(l10n), group.name),
                style: context.text.titleSmall,
              ),
              GroupTimes(group),
            ],
          if (request.missingTypes.isNotEmpty && !isRejected) ...[
            const SizedBox(height: Gap.sm),
            InfoLine(
              Icons.warning_amber_rounded,
              l10n.noGroupHelp(
                request.missingTypes.map((type) => type.label(l10n)).join(l10n.listSeparator),
              ),
              tone: Tone.warning,
            ),
            const SizedBox(height: Gap.sm),
            AppButton(
              label: l10n.chooseGroup,
              onPressed: () => showGroupSheet(
                context,
                courseId: request.courseId,
                courseName: name,
                isRegistered: true,
              ),
            ),
          ],
          if (!isRejected)
            Wrap(
              children: [
                if (request.missingTypes.isEmpty && request.groups.isNotEmpty)
                  TextButton(
                    onPressed: () => showGroupSheet(
                      context,
                      courseId: request.courseId,
                      courseName: name,
                      isRegistered: true,
                    ),
                    child: Text(l10n.changeGroup),
                  ),
                if (canDrop)
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: context.palette.of(Tone.danger)),
                    onPressed: () => _drop(context, ref, name),
                    child: Text(l10n.dropCourse),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _WaitingCard extends ConsumerWidget {
  const _WaitingCard(this.place);

  final WaitingPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = context.fmt.name(en: place.nameEn, ar: place.nameAr);
    return AppCard(
      tone: place.isSeatFree ? Tone.success : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            place.groupName == null ? name : l10n.typeAndGroup(name, place.groupName!),
            style: context.text.titleSmall,
          ),
          Text(place.isSeatFree ? l10n.seatIsFree : l10n.waitingPosition(place.position)),
          Wrap(
            children: [
              if (place.isSeatFree)
                TextButton(
                  onPressed: () =>
                      showGroupSheet(context, courseId: place.courseId, courseName: name),
                  child: Text(l10n.register),
                ),
              TextButton(
                onPressed: () async {
                  final problem = await ref
                      .read(registrationActionsProvider)
                      .leaveWaiting(place.id);
                  if (problem != null && context.mounted) {
                    showMessage(context, context.fmt.problem(problem), isError: true);
                  }
                },
                child: Text(l10n.leaveWaiting),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Available extends ConsumerWidget {
  const _Available();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final registration = ref.watch(registrationProvider).valueOrNull?.data;
    return AsyncView(
      provider: availableCoursesProvider,
      onRefresh: ref.read(registrationProvider.notifier).refresh,
      builder: (context, courses) => ListView(
        padding: Gap.page,
        children: [
          if (registration != null) ...[
            RegistrationBanner(registration.period),
            const SizedBox(height: Gap.lg),
          ],
          if (courses.isEmpty)
            MessageState(icon: Icons.menu_book_outlined, title: l10n.noAvailableCourses),
          for (final course in courses)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: _CourseCard(course, waiting: registration?.waiting ?? const []),
            ),
        ],
      ),
    );
  }
}

class _CourseCard extends ConsumerWidget {
  const _CourseCard(this.course, {required this.waiting});

  final Course course;
  final List<WaitingPlace> waiting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final name = fmt.name(en: course.nameEn, ar: course.nameAr);
    final free = course.freeSeats;
    // Only a full course can be waited for. A full group is handled in the sheet.
    final canWait = course.isFull && course.reasons.every((reason) => reason.code == 'full');
    final isWaiting = waiting.any(
      (place) => place.courseId == course.id && place.groupId == null,
    );
    // All groups of one type are full: the waiting list is for a group.
    final canWaitInGroup =
        !course.isAvailable &&
        !course.isFull &&
        course.reasons.isNotEmpty &&
        course.reasons.every((reason) => reason.code == 'full');
    final canOpen = course.isAvailable || canWaitInGroup;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CourseTitle(name, l10n.codeAndHours(course.code, course.creditHours)),
          const SizedBox(height: Gap.sm),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.xs,
            children: [
              if (course.isAvailable)
                StatusChip(l10n.isAvailable, tone: Tone.success, icon: Icons.check_rounded)
              else if (course.isFull)
                StatusChip(l10n.courseFull, tone: Tone.danger, icon: Icons.block_rounded)
              else
                StatusChip(l10n.notAvailable, icon: Icons.lock_outline_rounded),
              if (course.previouslyPassed) StatusChip(l10n.passedBefore, tone: Tone.info),
            ],
          ),
          if (course.professor.isNotEmpty) ...[
            const SizedBox(height: Gap.sm),
            InfoLine(Icons.person_outline_rounded, course.professor),
          ],
          if (free != null) ...[
            const SizedBox(height: Gap.sm),
            _Seats(course, free: free),
          ],
          for (final reason in course.reasons)
            // The seats above already say that the course is full.
            if (reason.code != 'full' || !course.isFull)
              InfoLine(Icons.info_outline_rounded, fmt.reason(reason.code, reason.message)),
          if (canOpen || canWait) const SizedBox(height: Gap.md),
          if (canOpen)
            AppButton(
              label: course.isAvailable ? l10n.register : l10n.seeGroups,
              kind: course.isAvailable ? ButtonKind.primary : ButtonKind.secondary,
              onPressed: () => showGroupSheet(context, courseId: course.id, courseName: name),
            )
          else if (isWaiting)
            InfoLine(Icons.hourglass_top_rounded, l10n.onWaitingList)
          else if (canWait)
            AppButton(
              label: l10n.joinWaiting,
              kind: ButtonKind.secondary,
              onPressed: () async {
                final problem = await ref
                    .read(registrationActionsProvider)
                    .joinWaiting(course.id, null);
                if (!context.mounted) return;
                showMessage(
                  context,
                  problem == null ? l10n.joinedWaiting : fmt.problem(problem),
                  isError: problem != null,
                  isDone: problem == null,
                );
              },
            ),
        ],
      ),
    );
  }
}

class _CourseTitle extends StatelessWidget {
  const _CourseTitle(this.name, this.details);

  final String name;
  final String details;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconBubble(Icons.menu_book_outlined, color: context.palette.of(Tone.info)),
      const SizedBox(width: Gap.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: context.text.titleMedium),
            Text(
              details,
              style: context.text.bodySmall?.copyWith(color: context.palette.muted),
            ),
          ],
        ),
      ),
    ],
  );
}

/// How many seats are left, in words and as a bar.
class _Seats extends StatelessWidget {
  const _Seats(this.course, {required this.free});

  final Course course;
  final int free;

  @override
  Widget build(BuildContext context) {
    final tone = free == 0 ? Tone.danger : Tone.success;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: Gap.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.l10n.freeSeats(free),
              style: context.text.titleSmall?.copyWith(color: context.palette.of(tone)),
            ),
            Text(
              context.l10n.seatsTaken(course.registeredCount, course.capacity),
              style: context.text.bodySmall?.copyWith(color: context.palette.muted),
            ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Meter(course.registeredCount / course.capacity, tone: tone),
      ],
    );
  }
}
