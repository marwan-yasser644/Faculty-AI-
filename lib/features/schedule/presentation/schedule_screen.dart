import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../../home/presentation/clock_builder.dart';
import '../domain/schedule.dart';
import 'class_card.dart';
import 'day_timeline.dart';
import 'schedule_providers.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  late DateTime _day = _today;

  DateTime get _today {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  void _show(DateTime day) => setState(() => _day = day);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final saturday = weekStart(_day);
    final provider = weekProvider(saturday);
    final week = ref.watch(provider).valueOrNull?.data;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.schedule),
        actions: [
          if (_day != _today)
            TextButton(onPressed: () => _show(_today), child: Text(l10n.today)),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l10n.previousWeek,
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => _show(addDays(_day, -7)),
                  ),
                  Expanded(
                    child: Text(
                      l10n.timeRange(fmt.shortDay(saturday), fmt.shortDay(addDays(saturday, 6))),
                      textAlign: TextAlign.center,
                      style: context.text.titleSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.nextWeek,
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => _show(addDays(_day, 7)),
                  ),
                ],
              ),
            ),
            _DayPicker(
              saturday: saturday,
              selected: _day,
              today: _today,
              week: week,
              onSelect: _show,
            ),
            const SizedBox(height: Gap.sm),
            Expanded(
              child: AsyncView(
                provider: provider,
                builder: (context, week) {
                  final classes = week.on(_day);
                  return ListView(
                    padding: Gap.page,
                    children: [
                      for (final missing in week.missingGroups) _MissingGroupCard(missing),
                      Semantics(
                        header: true,
                        child: Text(fmt.day(_day), style: context.text.titleMedium),
                      ),
                      const SizedBox(height: Gap.md),
                      if (classes.isEmpty)
                        MessageState(
                          icon: Icons.event_available_outlined,
                          title: l10n.noClassesDay,
                          message: week.days.isEmpty ? l10n.noClassesWeek : null,
                          action: _day == _today ? null : l10n.today,
                          onAction: () => _show(_today),
                        )
                      else
                        ClockBuilder(
                          builder: (_, now) => DayTimeline(classes, now: now, isFull: true),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayPicker extends StatelessWidget {
  const _DayPicker({
    required this.saturday,
    required this.selected,
    required this.today,
    required this.week,
    required this.onSelect,
  });

  final DateTime saturday;
  final DateTime selected;
  final DateTime today;
  final WeekSchedule? week;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: Gap.md),
    child: ConstrainedBox(
      constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width - 2 * Gap.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < 7; i++) _dayButton(context, addDays(saturday, i)),
        ],
      ),
    ),
  );

  Widget _dayButton(BuildContext context, DateTime day) {
    final isSelected = day == selected;
    final hasClasses = week?.on(day).isNotEmpty ?? false;
    final color = isSelected ? context.colors.onPrimary : context.colors.onSurface;
    return Semantics(
      button: true,
      selected: isSelected,
      label: context.fmt.day(day),
      excludeSemantics: true,
      child: Material(
        color: isSelected ? context.colors.primary : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.control),
          side: day == today && !isSelected
              ? BorderSide(color: context.colors.primary)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelect(day),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: Sizes.touch, minHeight: Sizes.touch + 12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Gap.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.fmt.shortWeekday(day),
                    style: context.text.labelSmall?.copyWith(color: color),
                  ),
                  Text(
                    context.fmt.dayNumber(day),
                    style: context.text.titleMedium?.copyWith(color: color),
                  ),
                  Icon(Icons.circle, size: 6, color: hasClasses ? color : Colors.transparent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MissingGroupCard extends StatelessWidget {
  const _MissingGroupCard(this.missing);

  final MissingGroup missing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.lg),
      child: AppCard(
        tone: Tone.warning,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.noGroupIn(context.fmt.name(en: missing.nameEn, ar: missing.nameAr)),
              style: context.text.titleSmall,
            ),
            Text(l10n.noGroupHelp(missing.types.map((type) => type.label(l10n)).join(l10n.listSeparator))),
            const SizedBox(height: Gap.sm),
            AppButton(
              label: l10n.chooseGroup,
              kind: ButtonKind.secondary,
              onPressed: () => context.go(Routes.courses),
            ),
          ],
        ),
      ),
    );
  }
}
