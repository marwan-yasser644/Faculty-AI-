import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';

/// Every action has the same look. Color is only for things that have a status.
class QuickAction extends StatelessWidget {
  const QuickAction({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(vertical: Gap.md, horizontal: Gap.sm),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconBubble(icon, color: context.palette.of(Tone.info), size: 22),
        const SizedBox(height: Gap.sm),
        // A long word gets a little smaller instead of being cut.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: context.text.labelMedium, maxLines: 1),
        ),
      ],
    ),
  );
}

/// "Nothing here" inside a page that has other content.
class InlineEmpty extends StatelessWidget {
  const InlineEmpty(this.icon, this.text, {super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: Gap.lg),
    child: Row(
      children: [
        Icon(icon, color: context.palette.muted),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Text(
            text,
            style: context.text.bodyMedium?.copyWith(color: context.palette.muted),
          ),
        ),
      ],
    ),
  );
}
