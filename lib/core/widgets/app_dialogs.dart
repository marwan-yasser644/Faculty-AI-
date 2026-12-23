import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_button.dart';

/// A short result at the bottom of the screen. [isDone] is for something that
/// worked: it has a check mark, and the phone answers with a light touch.
void showMessage(
  BuildContext context,
  String text, {
  bool isError = false,
  bool isDone = false,
}) {
  if (isDone) HapticFeedback.lightImpact();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.error : null,
        content: Row(
          children: [
            if (isError || isDone) ...[
              Icon(
                isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                color: isError ? Colors.white : context.colors.onInverseSurface,
              ),
              const SizedBox(width: Gap.md),
            ],
            Expanded(
              child: Text(text, style: isError ? const TextStyle(color: Colors.white) : null),
            ),
          ],
        ),
      ),
    );
}

/// Asks before something that is hard to undo. True means yes.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool isDanger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(message),
        actions: [
          AppButton(
            label: context.l10n.cancel,
            kind: ButtonKind.text,
            isWide: false,
            onPressed: () => Navigator.pop(context, false),
          ),
          AppButton(
            label: action,
            kind: isDanger ? ButtonKind.danger : ButtonKind.primary,
            isWide: false,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    ) ??
    false;

/// A bottom sheet that scrolls and stays above the keyboard.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Gap.xl, 0, Gap.xl, Gap.xl),
        child: builder(context),
      ),
    ),
  ),
);
