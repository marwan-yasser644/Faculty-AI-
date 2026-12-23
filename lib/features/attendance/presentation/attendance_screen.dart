import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/loader.dart';
import '../../../core/widgets/widgets.dart';
import '../../schedule/domain/schedule.dart';
import '../../schedule/presentation/class_card.dart';
import '../domain/attendance.dart';
import 'attendance_card.dart';

final attendanceStatsProvider = Loader.provider(
  '/api/attendance/stats',
  AttendanceStats.fromJson,
  saveAs: 'attendance_stats',
);

final absencesProvider = Loader.provider(
  '/api/attendance/absences',
  (json) => json.list('courses', AbsenceLimit.fromJson),
  saveAs: 'absences',
);

final attendanceLogProvider = Loader.provider(
  '/api/attendance/history',
  (json) => json.list('records', AttendanceEntry.fromJson),
  saveAs: 'attendance_log',
);

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.myAttendance),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.summary),
              Tab(text: l10n.attendanceLog),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              const _Summary(),
              AsyncView(
                provider: attendanceLogProvider,
                isEmpty: (entries) => entries.isEmpty,
                empty: const _Empty(),
                builder: (context, entries) => ListView.separated(
                  padding: Gap.page,
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
                  itemBuilder: (_, index) => _LogCard(entries[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final limits = ref.watch(absencesProvider).valueOrNull?.data ?? const <AbsenceLimit>[];
    return AsyncView(
      provider: attendanceStatsProvider,
      isEmpty: (stats) => stats.courses.isEmpty && limits.isEmpty,
      empty: const _Empty(),
      onRefresh: ref.read(absencesProvider.notifier).refresh,
      builder: (context, stats) => ListView(
        padding: Gap.page,
        children: [
          AttendanceCard(percentage: stats.overall, limits: limits),
          if (limits.isNotEmpty) SectionTitle(l10n.absencesLeft),
          for (final limit in limits)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: _LimitCard(limit),
            ),
          if (stats.courses.isNotEmpty) SectionTitle(l10n.myCourses),
          for (final course in stats.courses)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: _CourseCard(course),
            ),
        ],
      ),
    );
  }
}

class _LimitCard extends StatelessWidget {
  const _LimitCard(this.item);

  final AbsenceLimit item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (tone, label) = switch (item.level) {
      AbsenceLevel.none => (Tone.success, null),
      AbsenceLevel.firstWarning => (Tone.warning, l10n.firstWarning),
      AbsenceLevel.secondWarning => (Tone.danger, l10n.secondWarning),
      AbsenceLevel.limitReached => (Tone.danger, l10n.limitReached),
    };
    return AppCard(
      tone: item.level == AbsenceLevel.none ? null : tone,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.fmt.name(en: item.nameEn, ar: item.nameAr),
                  style: context.text.titleSmall,
                ),
                Text(
                  l10n.typeAndGroup(
                    classTypeFrom(item.type).label(l10n),
                    l10n.absentOf(item.absent, item.limit),
                  ),
                  style: context.text.bodySmall,
                ),
                if (label != null) ...[
                  const SizedBox(height: Gap.xs),
                  StatusChip(label, tone: tone, icon: Icons.warning_amber_rounded),
                ],
                if (item.isExamDenied)
                  InfoLine(Icons.block_rounded, l10n.entryDenied, tone: Tone.danger),
              ],
            ),
          ),
          const SizedBox(width: Gap.md),
          Semantics(
            label: l10n.absencesLeftCount(item.remaining),
            excludeSemantics: true,
            child: Ring(
              value: item.limit == 0 ? 0 : item.remaining / item.limit,
              label: '${item.remaining}',
              color: context.palette.of(tone),
              size: 64,
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => MessageState(
    icon: Icons.fact_check_outlined,
    title: context.l10n.noAttendance,
    message: context.l10n.noAttendanceText,
    action: context.l10n.seeSchedule,
    onAction: () => Routes.open(context, Routes.schedule),
  );
}

class _CourseCard extends StatelessWidget {
  const _CourseCard(this.course);

  final CourseAttendance course;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: StaffText(course.courseName, style: context.text.titleSmall)),
            const SizedBox(width: Gap.sm),
            Text(
              context.fmt.percent(course.percentage),
              style: context.text.titleMedium?.copyWith(color: context.palette.of(Tone.info)),
            ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Meter(course.percentage / 100),
        const SizedBox(height: Gap.sm),
        Text(
          context.l10n.attendanceCounts(course.present, course.absent, course.excused),
          style: context.text.bodySmall?.copyWith(color: context.palette.muted),
        ),
      ],
    ),
  );
}

class _LogCard extends StatelessWidget {
  const _LogCard(this.entry);

  final AttendanceEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, tone, icon) = entry.isPresent
        ? (l10n.present, Tone.success, Icons.check_rounded)
        : entry.isExcused
        ? (l10n.excused, Tone.info, Icons.verified_outlined)
        : (l10n.absent, Tone.danger, Icons.close_rounded);
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.courseName, style: context.text.titleSmall),
                if (entry.at != null)
                  Text(
                    context.fmt.dateTime(entry.at!),
                    style: context.text.bodySmall?.copyWith(color: context.palette.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          StatusChip(label, tone: tone, icon: icon),
        ],
      ),
    );
  }
}
