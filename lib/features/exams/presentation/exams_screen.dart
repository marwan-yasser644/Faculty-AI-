import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/loader.dart';
import '../../../core/widgets/widgets.dart';
import '../../home/presentation/clock_builder.dart';
import '../domain/exam.dart';
import 'exam_card.dart';

final examsProvider = Loader.provider('/api/exams', ExamList.fromJson, saveAs: 'exams');

/// The difference between the server clock and the phone clock.
final examClockErrorProvider = Provider.autoDispose<Duration>((ref) {
  final loaded = ref.watch(examsProvider).valueOrNull;
  return loaded?.data.clockError(loaded.updatedAt) ?? Duration.zero;
});

class ExamsScreen extends ConsumerWidget {
  const ExamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final clockError = ref.watch(examClockErrorProvider);

    Widget list({required bool isPast}) => AsyncView(
      provider: examsProvider,
      builder: (context, data) => ClockBuilder(
        builder: (context, phoneNow) {
          final now = phoneNow.add(clockError);
          final exams = isPast ? data.past(now) : data.upcoming(now);
          if (exams.isEmpty) {
            return CenteredScroll(
              child: MessageState(
                icon: Icons.edit_calendar_outlined,
                title: isPast ? l10n.noPastExams : l10n.noExams,
                message: isPast ? null : l10n.noExamsText,
                action: isPast ? null : l10n.seeSchedule,
                onAction: () => Routes.open(context, Routes.schedule),
              ),
            );
          }
          return ListView.separated(
            padding: Gap.page,
            itemCount: exams.length,
            separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
            itemBuilder: (_, index) => ExamCard(exams[index], now: now, isPast: isPast),
          );
        },
      ),
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.exams),
          bottom: TabBar(tabs: [Tab(text: l10n.upcoming), Tab(text: l10n.past)]),
        ),
        body: SafeArea(
          child: TabBarView(children: [list(isPast: false), list(isPast: true)]),
        ),
      ),
    );
  }
}
