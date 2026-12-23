import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../../home/presentation/clock_builder.dart';
import '../domain/registration.dart';

/// Is registration open? One look must be enough.
class RegistrationBanner extends StatelessWidget {
  const RegistrationBanner(this.period, {super.key, this.onTap});

  final RegistrationPeriod period;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ClockBuilder(
    builder: (context, now) {
      final l10n = context.l10n;
      final fmt = context.fmt;
      final opens = period.opensAt;
      final closes = period.closesAt;
      final (icon, tone, title, text) = switch (period.state) {
        PeriodState.notOpen when opens != null && opens.isAfter(now) => (
          Icons.hourglass_top_rounded,
          Tone.warning,
          l10n.registrationOpensIn(fmt.left(opens.difference(now))),
          fmt.dateTime(opens),
        ),
        PeriodState.open when closes != null => (
          Icons.lock_open_outlined,
          Tone.success,
          l10n.registrationOpen,
          l10n.untilTime(fmt.dateTime(closes)),
        ),
        // The opening time has just passed and the page was not refreshed yet.
        PeriodState.notOpen || PeriodState.open => (
          Icons.lock_open_outlined,
          Tone.success,
          l10n.registrationOpen,
          null,
        ),
        PeriodState.closed => (
          Icons.lock_outline_rounded,
          Tone.neutral,
          l10n.registrationClosed,
          period.canDrop && period.dropDeadline != null
              ? l10n.dropUntil(fmt.dateTime(period.dropDeadline!))
              : null,
        ),
      };
      return AppCard(
        tone: tone,
        onTap: onTap,
        child: Row(
          children: [
            IconBubble(icon, color: context.palette.of(tone)),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleSmall),
                  if (text != null) Text(text, style: context.text.bodySmall),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right_rounded, color: context.palette.of(tone)),
          ],
        ),
      );
    },
  );
}
