import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sections = [
      (Icons.badge_outlined, l10n.privacyDataTitle, l10n.privacyData),
      (Icons.location_on_outlined, l10n.privacyLocationTitle, l10n.privacyLocation),
      (Icons.smartphone_outlined, l10n.privacyDeviceTitle, l10n.privacyDevice),
      (Icons.photo_camera_outlined, l10n.privacyCameraTitle, l10n.privacyCamera),
      (Icons.download_outlined, l10n.privacySavedTitle, l10n.privacySaved),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacy)),
      body: SafeArea(
        child: ListView(
          padding: Gap.page,
          children: [
            for (final (icon, title, text) in sections)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBubble(icon, color: context.palette.of(Tone.info), size: 18),
                          const SizedBox(width: Gap.md),
                          Expanded(child: Text(title, style: context.text.titleMedium)),
                        ],
                      ),
                      const SizedBox(height: Gap.sm),
                      Text(text),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.about)),
      body: SafeArea(
        child: CenteredScroll(
          child: Padding(
            padding: Gap.page,
            child: Column(
              children: [
                const Center(child: LogoCard()),
                const SizedBox(height: Gap.xl),
                Text(
                  l10n.facultyName,
                  style: context.text.titleLarge,
                  textAlign: TextAlign.center,
                ),
                Text(l10n.universityName, textAlign: TextAlign.center),
                const SizedBox(height: Gap.xl),
                Text(l10n.aboutText, textAlign: TextAlign.center),
                const SizedBox(height: Gap.lg),
                Text(
                  l10n.versionIs(AppConfig.version),
                  style: context.text.bodySmall?.copyWith(color: context.palette.muted),
                ),
                const SizedBox(height: Gap.lg),
                AppButton(
                  label: l10n.licenses,
                  kind: ButtonKind.text,
                  isWide: false,
                  onPressed: () => showLicensePage(context: context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
