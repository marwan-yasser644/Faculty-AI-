import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/loader.dart';
import '../../../core/widgets/widgets.dart';
import '../../attendance/domain/attendance.dart';
import '../../attendance/presentation/attendance_card.dart';
import '../../attendance/presentation/attendance_screen.dart';
import '../../courses/presentation/registration_banner.dart';
import '../../courses/presentation/registration_providers.dart';
import '../../exams/presentation/exam_card.dart';
import '../../exams/presentation/exams_screen.dart';
import '../../notifications/presentation/notification_providers.dart';
import '../../schedule/domain/schedule.dart';
import '../../schedule/presentation/day_timeline.dart';
import 'clock_builder.dart';
import 'home_cards.dart';
import 'home_header.dart';
import 'home_providers.dart';
import 'next_class_card.dart';
import 'task_list.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// How far the first card goes down below the blue header.
  static const _below = 56.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = MediaQuery.paddingOf(context).top;
    final classes = ref.watch(comingClassesProvider);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            RefreshIndicator(
              edgeOffset: top,
              onRefresh: () => Future.wait([
                ref.read(comingClassesProvider.notifier).refresh(),
                ref.read(tasksProvider.notifier).refresh(),
                ref.read(attendanceStatsProvider.notifier).refresh(),
                ref.read(absencesProvider.notifier).refresh(),
                ref.read(registrationProvider.notifier).refresh(),
                ref.read(examsProvider.notifier).refresh(),
                ref.read(notificationsProvider.notifier).refresh(),
              ]),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ClockBuilder(
                  builder: (context, now) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        children: [
                          const Positioned.fill(
                            bottom: _below,
                            child: BrandBackground(radius: Gap.xxl),
                          ),
                          _Width(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(height: top + Gap.sm),
                                HomeHeader(now: now),
                                const SizedBox(height: Gap.xl),
                                classes.when(
                                  loading: () => const SkeletonList(heights: [168], isInside: true),
                                  error: (error, _) => AppCard(
                                    child: ErrorState(
                                      error,
                                      onRetry: ref.read(comingClassesProvider.notifier).retry,
                                    ),
                                  ),
                                  data: (loaded) =>
                                      NextClassCard(nextClass(loaded.data, now), now: now),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      _Width(switch (classes.valueOrNull) {
                        final loaded? => _Content(loaded: loaded, now: now),
                        _ when classes.isLoading => const Padding(
                          padding: EdgeInsets.symmetric(vertical: Gap.xl),
                          child: SkeletonList(heights: [88, 88, 88], isInside: true),
                        ),
                        // The error is in the first card. These work without it.
                        _ => const Padding(
                          padding: EdgeInsets.only(bottom: Gap.xxl),
                          child: _QuickActions(),
                        ),
                      }),
                    ],
                  ),
                ),
              ),
            ),
            // The page scrolls behind the status bar, whose icons are white.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: top,
              child: ColoredBox(
                color: Theme.of(context).brightness == Brightness.light
                    ? AppColors.header.first
                    : AppColors.darkHeader.first,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The side margins, and a readable width on a tablet.
class _Width extends StatelessWidget {
  const _Width(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
        child: child,
      ),
    ),
  );
}

class _Content extends ConsumerWidget {
  const _Content({required this.loaded, required this.now});

  final Loaded<List<ClassTime>> loaded;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(attendanceStatsProvider).valueOrNull?.data;
    final limits = ref.watch(absencesProvider).valueOrNull?.data ?? const <AbsenceLimit>[];
    final today = [
      for (final item in loaded.data)
        if (daysBetween(now, item.start) == 0) item,
    ]..sort((a, b) => a.start.compareTo(b.start));

    final tasks = ref.watch(tasksProvider).valueOrNull?.data;
    final period = ref.watch(registrationProvider).valueOrNull?.data.period;
    final examNow = now.add(ref.watch(examClockErrorProvider));
    final exam = ref.watch(examsProvider).valueOrNull?.data.upcoming(examNow).firstOrNull;
    final isExamSoon = exam != null && exam.start.difference(examNow) <= const Duration(days: 7);
    // The task list already says that registration is open.
    final isInTasks = tasks?.any((task) => task.type == 'registration_open') ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (loaded.problem case final problem?)
          Padding(
            padding: const EdgeInsets.only(top: Gap.lg),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Corner.message),
              child: SavedCopyBanner(updatedAt: loaded.updatedAt, problem: problem),
            ),
          ),
        if (tasks != null) ...[SectionTitle(l10n.whatToDo), TaskList(tasks)],
        SectionTitle(
          l10n.todayClasses,
          action: l10n.seeSchedule,
          onAction: () => context.go(Routes.schedule),
        ),
        if (today.isEmpty)
          InlineEmpty(Icons.event_available_outlined, l10n.noClassesToday)
        else
          DayTimeline(today, now: now),
        const _QuickActions(),
        if (stats != null && stats.courses.isNotEmpty) ...[
          const SizedBox(height: Gap.xl),
          AttendanceCard(
            percentage: stats.overall,
            limits: limits,
            onTap: () => context.push(Routes.attendance),
          ),
        ],
        if (isExamSoon) ...[
          SectionTitle(l10n.nextExam),
          ExamCard(exam, now: examNow, onTap: () => context.push(Routes.exams)),
        ],
        if (period != null && !isInTasks) ...[
          SectionTitle(l10n.registration),
          RegistrationBanner(period, onTap: () => context.go(Routes.courses)),
        ],
        // The raised button of the bottom bar covers the end of the page.
        const SizedBox(height: Gap.xxl + Gap.xl),
      ],
    );
  }
}

/// The screens that are not in the bottom bar.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;
    QuickAction action(IconData icon, String label, String route) =>
        QuickAction(icon: icon, label: label, onTap: () => Routes.open(context, route));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.quickActions),
        GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            // Very large text needs more room for one word.
            crossAxisCount: textScale > 1.4 ? 2 : 3,
            mainAxisSpacing: Gap.md,
            crossAxisSpacing: Gap.md,
            mainAxisExtent: 84 + 20 * textScale,
          ),
          children: [
            action(Icons.edit_calendar_outlined, l10n.exams, Routes.exams),
            action(Icons.school_outlined, l10n.grades, Routes.grades),
            action(Icons.fact_check_outlined, l10n.myAttendance, Routes.attendance),
            action(Icons.description_outlined, l10n.requests, Routes.requests),
            action(Icons.calculate_outlined, l10n.gpaCalculator, Routes.gpaCalculator),
            action(Icons.help_outline_rounded, l10n.help, Routes.help),
          ],
        ),
      ],
    );
  }
}
