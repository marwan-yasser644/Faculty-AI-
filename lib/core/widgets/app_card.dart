import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.tone, this.padding = Gap.card});

  final Widget child;
  final VoidCallback? onTap;

  /// A soft background for a card that needs attention.
  final Tone? tone;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final tone = this.tone;
    return Card(
      color: tone == null
          ? null
          : Color.alphaBlend(context.palette.soft(tone), context.colors.surface),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

/// An icon in a soft circle of its own color.
class IconBubble extends StatelessWidget {
  const IconBubble(this.icon, {super.key, required this.color, this.size = 20});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(size / 2),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
    child: Icon(icon, color: color, size: size),
  );
}

/// Several rows in one card with lines between them.
class AppCardList extends StatelessWidget {
  const AppCardList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const Divider(),
          child,
        ],
      ],
    ),
  );
}

/// A row that opens another screen.
class LinkTile extends StatelessWidget {
  const LinkTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: IconBubble(icon, color: context.palette.of(Tone.info), size: 18),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    // Icons.chevron_right turns around by itself in Arabic.
    trailing: trailing ?? Icon(Icons.chevron_right_rounded, color: context.palette.muted),
    onTap: onTap,
  );
}

/// An icon with a value, such as a room or a teacher.
class InfoLine extends StatelessWidget {
  const InfoLine(this.icon, this.text, {super.key, this.isStrong = false, this.tone});

  final IconData icon;
  final String text;
  final bool isStrong;
  final Tone? tone;

  @override
  Widget build(BuildContext context) {
    final color = tone == null ? null : context.palette.of(tone!);
    final style = isStrong ? context.text.titleMedium : context.text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.xs / 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: Gap.xs),
            child: Icon(icon, size: Sizes.iconSmall, color: color ?? context.palette.muted),
          ),
          const SizedBox(width: Gap.sm),
          Expanded(
            child: Text(
              text,
              style: style?.copyWith(color: color),
              textDirection: directionOf(text, or: Directionality.of(context)),
              textAlign: Directionality.of(context) == TextDirection.rtl
                  ? TextAlign.right
                  : TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}

/// Text written by staff. It runs in the direction of its own language, so
/// Arabic stays correct inside the English app.
class StaffText extends StatelessWidget {
  const StaffText(this.text, {super.key, this.style, this.maxLines});

  final String text;
  final int? maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style,
    textDirection: directionOf(text),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    // The action is 48 high, so it brings its own space.
    padding: action == null
        ? const EdgeInsets.only(top: Gap.xl, bottom: Gap.sm)
        : const EdgeInsets.only(top: Gap.md),
    child: Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: context.text.titleMedium)),
        ),
        if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}
