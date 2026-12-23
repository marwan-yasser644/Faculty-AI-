import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A short state. It always has text, so the color is never the only sign.
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.tone = Tone.neutral, this.icon});

  final String label;
  final Tone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = context.palette.of(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.sm, vertical: Gap.xs),
      decoration: BoxDecoration(
        color: context.palette.soft(tone),
        borderRadius: BorderRadius.circular(Corner.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: Gap.xs),
          ],
          Flexible(
            child: Text(label, style: context.text.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
