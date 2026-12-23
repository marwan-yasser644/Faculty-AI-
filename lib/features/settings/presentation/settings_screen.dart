import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/settings_controller.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: ListView(
          padding: Gap.page,
          children: [
            Text(l10n.language, style: context.text.titleMedium),
            const SizedBox(height: Gap.sm),
            _Choices<String>(
              value: locale?.languageCode ?? '',
              onChanged: (code) => ref
                  .read(localeProvider.notifier)
                  .set(code.isEmpty ? null : Locale(code)),
              // Each language is written in itself, so it can always be found.
              options: {'ar': 'العربية', 'en': 'English', '': l10n.likePhone},
            ),
            SectionTitle(l10n.appearance),
            _Choices<ThemeMode>(
              value: ref.watch(themeModeProvider),
              onChanged: ref.read(themeModeProvider.notifier).set,
              options: {
                ThemeMode.system: l10n.likePhone,
                ThemeMode.light: l10n.lightMode,
                ThemeMode.dark: l10n.darkMode,
              },
            ),
            SectionTitle(l10n.more),
            AppCardList(
              children: [
                LinkTile(
                  icon: Icons.notifications_outlined,
                  title: l10n.notificationSettings,
                  onTap: () => context.push(Routes.notificationSettings),
                ),
                LinkTile(
                  icon: Icons.privacy_tip_outlined,
                  title: l10n.privacy,
                  onTap: () => context.push(Routes.privacy),
                ),
                LinkTile(
                  icon: Icons.info_outline_rounded,
                  title: l10n.about,
                  onTap: () => context.push(Routes.about),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Choices<T> extends StatelessWidget {
  const _Choices({required this.value, required this.options, required this.onChanged});

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: value,
    onChanged: (next) {
      if (next != null) onChanged(next);
    },
    child: AppCardList(
      children: [
        for (final MapEntry(:key, value: label) in options.entries)
          RadioListTile<T>(value: key, title: Text(label)),
      ],
    ),
  );
}
