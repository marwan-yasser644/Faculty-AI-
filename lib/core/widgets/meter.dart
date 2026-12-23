import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A bar that shows a part of a whole. The numbers are always written next to
/// it, so a screen reader can skip it.
class Meter extends StatelessWidget {
  const Meter(this.value, {super.key, this.tone = Tone.info});

  /// From 0 to 1.
  final double value;
  final Tone tone;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: Gap.sm,
      color: context.palette.of(tone),
      backgroundColor: context.palette.soft(tone),
      borderRadius: BorderRadius.circular(Gap.xs),
    ),
  );
}
