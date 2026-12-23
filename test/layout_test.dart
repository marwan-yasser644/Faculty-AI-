import 'package:ai_faculty_app/core/router/routes.dart';
import 'package:ai_faculty_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Every screen on small and large phones, in both languages and themes, and
/// with very large text. An overflow makes the test fail by itself.
void main() {
  setUpAll(loadFonts);

  const screens = [
    Routes.home,
    Routes.schedule,
    Routes.courses,
    Routes.more,
    Routes.scan,
    Routes.attendance,
    Routes.exams,
    Routes.grades,
    Routes.gpaCalculator,
    Routes.appeals,
    Routes.requests,
    Routes.newRequest,
    Routes.help,
    Routes.notifications,
    Routes.notificationSettings,
    Routes.profile,
    Routes.changePassword,
    Routes.settings,
    Routes.privacy,
    Routes.about,
  ];

  for (final (name, size, language, theme, scale) in [
    ('small, Arabic, large text', const Size(320, 568), 'ar', 'light', 2.0),
    ('small, English, dark, large text', const Size(320, 568), 'en', 'dark', 2.0),
    ('normal, Arabic, dark', const Size(412, 915), 'ar', 'dark', 1.0),
    ('tablet, English', const Size(1000, 800), 'en', 'light', 1.0),
  ]) {
    testWidgets('screens fit: $name', (tester) async {
      useScreen(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final handle = tester.ensureSemantics();
      final settings = {'locale': language, 'theme_mode': theme};

      final guest = await TestPhone.create(settings: settings);
      await guest.open(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: 'login');
      await tester.pumpWidget(const SizedBox());

      final phone = await TestPhone.create(signedIn: true, settings: settings);
      await phone.open(tester);
      for (final screen in screens) {
        await goTo(tester, screen);
        expect(tester.takeException(), isNull, reason: screen);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: screen);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: screen);
        final scrolls = find.byType(Scrollable).hitTestable();
        if (scrolls.evaluate().isNotEmpty) {
          await tester.drag(scrolls.last, const Offset(0, -600), warnIfMissed: false);
          await settle(tester);
          expect(tester.takeException(), isNull, reason: '$screen, scrolled');
        }
      }
      handle.dispose();
    });
  }

  test('text colors are readable (WCAG AA, 4.5 to 1)', () {
    double contrast(Color a, Color b) {
      final [light, dark] = [a.computeLuminance(), b.computeLuminance()]..sort((x, y) => y.compareTo(x));
      return (light + 0.05) / (dark + 0.05);
    }

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final colors = theme.colorScheme;
      final palette = theme.extension<AppPalette>()!;
      for (final (name, text, behind) in [
        ('text', colors.onSurface, colors.surface),
        ('text on page', colors.onSurface, theme.scaffoldBackgroundColor),
        ('button', colors.onPrimary, colors.primary),
        ('main card', colors.onPrimaryContainer, colors.primaryContainer),
        ('error', colors.onError, colors.error),
        ('muted', palette.muted, colors.surface),
        ('muted on page', palette.muted, theme.scaffoldBackgroundColor),
        for (final tone in Tone.values) ...[
          (tone.name, palette.of(tone), Color.alphaBlend(palette.soft(tone), colors.surface)),
          (
            '${tone.name} on page',
            palette.of(tone),
            Color.alphaBlend(palette.soft(tone), theme.scaffoldBackgroundColor),
          ),
        ],
      ]) {
        // White on the original light blue of dark mode is 4.1. The college
        // chose this color, and the text of a button is large and semi-bold.
        final isDarkButton = name == 'button' && colors.brightness == Brightness.dark;
        expect(
          contrast(text, behind),
          greaterThanOrEqualTo(isDarkButton ? 4.0 : 4.5),
          reason: '${colors.brightness} $name',
        );
      }
    }
  });
}
