import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/attendance.dart';

/// The attendance rate in a ring. The color follows the absence warnings of
/// the college, which the server decides, not fixed percentages.
class AttendanceCard extends StatelessWidget {
  const AttendanceCard({super.key, required this.percentage, required this.limits, this.onTap});

  final double percentage;
  final List<AbsenceLimit> limits;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final level = limits.fold(
      AbsenceLevel.none,
      (worst, item) => item.level.index > worst.index ? item.level : worst,
    );
    final (tone, text) = switch (level) {
      AbsenceLevel.none => (Tone.success, l10n.attendanceGood),
      AbsenceLevel.firstWarning => (Tone.warning, l10n.attendanceWatch),
      AbsenceLevel.secondWarning ||
      AbsenceLevel.limitReached => (Tone.danger, l10n.attendanceDanger),
    };
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Ring(
            value: percentage / 100,
            label: l10n.percentValue(percentage.round().toString()),
            color: context.palette.of(tone),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.attendanceRate, style: context.text.titleMedium),
                Text(text, style: context.text.bodySmall?.copyWith(color: context.palette.muted)),
              ],
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right_rounded, color: context.palette.muted),
        ],
      ),
    );
  }
}
