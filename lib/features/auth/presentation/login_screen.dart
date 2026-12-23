import 'dart:async';
import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/links/link_listener.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/settings_controller.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _isBusy = false;
  bool _wasChecked = false;

  /// "Wrong code or password", under the password until something is typed.
  String? _wrong;

  /// How far the form card goes up over the header.
  static const _overlap = 40.0;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authProvider);
    if (auth is SignedOut && auth.sessionEnded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showMessage(context, context.l10n.errorSession, isError: true);
      });
    }
  }

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  void _forgetProblem() {
    if (_wrong != null) setState(() => _wrong = null);
  }

  Future<void> _submit() async {
    if (_isBusy) return;
    if (_code.text.trim().isEmpty || _password.text.isEmpty) {
      _form.currentState!.validate();
      setState(() => _wasChecked = true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isBusy = true;
      _wrong = null;
    });
    final problem = await ref
        .read(authProvider.notifier)
        .login(_code.text.trim(), _password.text);
    if (problem == null) {
      TextInput.finishAutofillContext();
      unawaited(HapticFeedback.lightImpact());
    }
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      if (problem?.code == 'invalid_credentials') _wrong = context.fmt.problem(problem!);
    });
    if (problem != null && _wrong == null) {
      showMessage(context, context.fmt.problem(problem), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final screen = media.size.height;
    final top = media.padding.top;
    final names = media.textScaler.scale(14) * 1.5 + media.textScaler.scale(12) * 1.5;
    final brand = LogoCard.height + Gap.md + names;
    // About a third of the screen, but always enough for what is in it.
    final header = max(screen * 0.4, top + Sizes.touch + brand + Gap.xl + _overlap);
    final logosTop = top + Sizes.touch + (header - _overlap - top - Sizes.touch - brand) / 2;

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: header - _overlap),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
              child: _card(context),
            ),
          ),
        ),
        const Spacer(),
        Padding(
          padding: EdgeInsets.only(top: Gap.xl, bottom: media.padding.bottom + Gap.lg),
          child: Text(
            l10n.versionIs(AppConfig.version),
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: context.palette.muted),
          ),
        ),
      ],
    );
    final brandNames = Column(
      children: [
        // The names inside the logos are too small to read.
        _HeaderLine(l10n.facultyName, context.text.titleSmall?.copyWith(color: Colors.white)),
        _HeaderLine(
          l10n.universityName,
          context.text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
        ),
      ],
    );

    // The page opens as the splash: blue everywhere and the logos in the
    // middle. Then the blue goes up to its place and the form comes in.
    final route = ModalRoute.of(context)?.animation;
    final opening = route == null || MediaQuery.disableAnimationsOf(context)
        ? kAlwaysCompleteAnimation
        : route;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: IntrinsicHeight(
                child: AnimatedBuilder(
                  animation: opening,
                  builder: (context, _) {
                    final move = Curves.easeInOutCubic.transform(opening.value);
                    final appear = const Interval(0.45, 1, curve: Curves.easeOut)
                        .transform(opening.value);
                    return Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: lerpDouble(screen, header, move),
                          child: BrandBackground(radius: Gap.xxl * move),
                        ),
                        Positioned(
                          top: lerpDouble((screen - LogoCard.height) / 2, logosTop, move),
                          left: 0,
                          right: 0,
                          child: const Center(child: LogoCard()),
                        ),
                        Positioned(
                          top: logosTop + LogoCard.height + Gap.md,
                          left: 0,
                          right: 0,
                          // Only when the logo card has passed.
                          child: Opacity(
                            opacity: const Interval(0.85, 1).transform(opening.value),
                            child: brandNames,
                          ),
                        ),
                        Transform.translate(
                          offset: Offset(0, Gap.xl * (1 - appear)),
                          child: Opacity(opacity: appear, child: form),
                        ),
                        PositionedDirectional(
                          top: top,
                          end: 0,
                          child: Opacity(opacity: appear, child: const _LanguageSwitch()),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final l10n = context.l10n;
    final hasPendingAttendance = ref.watch(pendingAttendanceProvider) != null;
    // While typing, everything down to the button stays above the keyboard.
    const belowPassword = Sizes.touch + Gap.sm + Sizes.button + Gap.xl;

    return AppCard(
      padding: const EdgeInsets.all(Gap.xl),
      child: AutofillGroup(
        child: Form(
          key: _form,
          autovalidateMode: _wasChecked
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.loginTitle, style: context.text.headlineSmall),
              const SizedBox(height: Gap.xs),
              Text(
                hasPendingAttendance ? l10n.loginThenAttendance : l10n.loginSubtitle,
                style: context.text.bodyMedium?.copyWith(color: context.palette.muted),
              ),
              const SizedBox(height: Gap.xl),
              // The college may give codes with letters, so not only numbers.
              AppTextField(
                controller: _code,
                label: l10n.studentCode,
                icon: Icons.person_outline_rounded,
                isCode: true,
                scrollPadding: Gap.lg + 56 + belowPassword,
                autofillHints: const [AutofillHints.username],
                onChanged: _forgetProblem,
                validator: (value) => value.trim().isEmpty ? l10n.studentCodeRequired : null,
              ),
              const SizedBox(height: Gap.lg),
              AppTextField(
                controller: _password,
                label: l10n.password,
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                isLast: true,
                error: _wrong,
                scrollPadding: belowPassword,
                autofillHints: const [AutofillHints.password],
                onChanged: _forgetProblem,
                onSubmitted: _submit,
                validator: (value) => value.isEmpty ? l10n.passwordRequired : null,
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  // In one line with the edge of the fields.
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                  ),
                  onPressed: _isBusy ? null : () => showMessage(context, l10n.forgotPasswordHelp),
                  child: Text(l10n.forgotPassword),
                ),
              ),
              const SizedBox(height: Gap.sm),
              AppButton(label: l10n.login, onPressed: _submit, isLoading: _isBusy),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line. A long name with very large text gets smaller instead of higher.
class _HeaderLine extends StatelessWidget {
  const _HeaderLine(this.text, this.style);

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
    child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, style: style)),
  );
}

/// Shows the other language, written in itself.
class _LanguageSwitch extends ConsumerWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = context.fmt.isArabic;
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
      ),
      onPressed: () =>
          ref.read(localeProvider.notifier).set(Locale(isArabic ? 'en' : 'ar')),
      icon: const Icon(Icons.language_rounded, size: Sizes.iconSmall),
      label: Text(isArabic ? 'English' : 'العربية'),
    );
  }
}
