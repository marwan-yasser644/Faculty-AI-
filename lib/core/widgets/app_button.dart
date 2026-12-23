import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum ButtonKind { primary, secondary, danger, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = ButtonKind.primary,
    this.isLoading = false,
    this.isWide = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonKind kind;
  final bool isLoading;

  /// Fills the width of its parent.
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final onTap = isLoading ? null : onPressed;
    final content = Row(
      mainAxisSize: isWide ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox.square(
            dimension: Sizes.iconSmall + 2,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: kind == ButtonKind.primary ? context.colors.onPrimary : null,
            ),
          )
        else if (icon != null)
          Icon(icon, size: Sizes.iconSmall + 2),
        if (isLoading || icon != null) const SizedBox(width: Gap.sm),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    return switch (kind) {
      ButtonKind.primary => FilledButton(
        onPressed: onTap,
        // Busy is not the same as "not allowed", so the button stays blue.
        style: isLoading
            ? FilledButton.styleFrom(
                disabledBackgroundColor: context.colors.primary,
                disabledForegroundColor: context.colors.onPrimary,
              )
            : null,
        child: content,
      ),
      ButtonKind.secondary => OutlinedButton(onPressed: onTap, child: content),
      ButtonKind.danger => FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: context.colors.error,
          foregroundColor: context.colors.onError,
        ),
        child: content,
      ),
      ButtonKind.text => TextButton(onPressed: onTap, child: content),
    };
  }
}
