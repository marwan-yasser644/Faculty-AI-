import 'package:flutter/material.dart';

import '../error/failure.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_button.dart';

/// A message in the middle of a screen, with at most one main action.
class MessageState extends StatelessWidget {
  const MessageState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.tone = Tone.info,
    this.action,
    this.onAction,
    this.isBusy = false,
    this.secondary,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Tone tone;
  final String? action;
  final VoidCallback? onAction;
  final bool isBusy;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Gap.xl),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(Gap.xl),
          decoration: BoxDecoration(color: context.palette.soft(tone), shape: BoxShape.circle),
          child: Icon(icon, size: Sizes.iconLarge, color: context.palette.of(tone)),
        ),
        const SizedBox(height: Gap.xl),
        Text(title, style: context.text.titleLarge, textAlign: TextAlign.center),
        if (message != null) ...[
          const SizedBox(height: Gap.sm),
          Text(
            message!,
            style: context.text.bodyLarge?.copyWith(color: context.palette.muted),
            textAlign: TextAlign.center,
          ),
        ],
        if (action != null) ...[
          const SizedBox(height: Gap.xl),
          AppButton(label: action!, onPressed: onAction, isLoading: isBusy),
        ],
        if (secondary != null) ...[const SizedBox(height: Gap.sm), secondary!],
      ],
    ),
  );
}

/// Different pictures for "no internet" and "the server failed".
class ErrorState extends StatelessWidget {
  const ErrorState(this.error, {super.key, this.onRetry, this.isBusy = false, this.secondary});

  final Object error;
  final VoidCallback? onRetry;
  final bool isBusy;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final failure = error;
    final isOffline = failure is Failure && failure.isOffline;
    return MessageState(
      icon: isOffline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
      tone: isOffline ? Tone.warning : Tone.danger,
      title: isOffline ? context.l10n.offlineTitle : context.l10n.errorTitle,
      message: context.fmt.problem(error),
      action: onRetry == null ? null : context.l10n.retry,
      onAction: onRetry,
      isBusy: isBusy,
      secondary: secondary,
    );
  }
}

/// Centers a message and still scrolls when the text is very large.
class CenteredScroll extends StatelessWidget {
  const CenteredScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
        child: Center(child: child),
      ),
    ),
  );
}

/// Shown above data from the phone when the last refresh failed.
class SavedCopyBanner extends StatelessWidget {
  const SavedCopyBanner({super.key, required this.updatedAt, required this.problem});

  final DateTime updatedAt;
  final Failure problem;

  @override
  Widget build(BuildContext context) {
    final color = context.palette.of(Tone.warning);
    return Material(
      color: context.palette.soft(Tone.warning),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.sm),
        child: Row(
          children: [
            Icon(
              problem.isOffline ? Icons.wifi_off_rounded : Icons.sync_problem_rounded,
              size: Sizes.iconSmall,
              color: color,
            ),
            const SizedBox(width: Gap.sm),
            Expanded(
              child: Text(
                context.l10n.savedCopy(context.fmt.dateTime(updatedAt)),
                style: context.text.bodySmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
