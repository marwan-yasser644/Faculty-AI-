import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_controller.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key, this.isForced = false});

  /// A temporary password: nothing else opens until it is changed.
  final bool isForced;

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _again = TextEditingController();
  bool _isBusy = false;

  @override
  void dispose() {
    for (final field in [_current, _next, _again]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isBusy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isBusy = true);
    final done = context.l10n.passwordChanged;
    final problem = await ref
        .read(authProvider.notifier)
        .changePassword(_current.text, _next.text);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (problem != null) {
      showMessage(context, context.fmt.problem(problem), isError: true);
      return;
    }
    showMessage(context, done, isDone: true);
    // When forced, the router opens the next screen.
    if (!widget.isForced) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.changePassword),
        actions: [
          if (widget.isForced)
            TextButton(
              onPressed: ref.read(authProvider.notifier).logout,
              child: Text(l10n.logout),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: Gap.page,
            children: [
              AppCard(
                tone: widget.isForced ? Tone.warning : Tone.info,
                child: InfoLine(
                  Icons.info_outline_rounded,
                  widget.isForced ? l10n.temporaryPassword : l10n.passwordRules,
                ),
              ),
              const SizedBox(height: Gap.xl),
              AppTextField(
                controller: _current,
                label: l10n.currentPassword,
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                validator: (value) => value.isEmpty ? l10n.passwordRequired : null,
              ),
              const SizedBox(height: Gap.lg),
              AppTextField(
                controller: _next,
                label: l10n.newPassword,
                icon: Icons.lock_reset_rounded,
                isPassword: true,
                autofillHints: const [AutofillHints.newPassword],
                validator: (value) => value.length < 8 ? l10n.passwordTooShort : null,
              ),
              const SizedBox(height: Gap.lg),
              AppTextField(
                controller: _again,
                label: l10n.newPasswordAgain,
                icon: Icons.check_circle_outline_rounded,
                isPassword: true,
                isLast: true,
                onSubmitted: _submit,
                validator: (value) => value != _next.text ? l10n.passwordsDiffer : null,
              ),
              const SizedBox(height: Gap.xl),
              AppButton(label: l10n.savePassword, onPressed: _submit, isLoading: _isBusy),
            ],
          ),
        ),
      ),
    );
  }
}
