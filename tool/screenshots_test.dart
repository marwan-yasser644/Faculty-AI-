/// Draws the screens with the real test data into docs/screenshots/screens.
///
///   flutter test tool/screenshots_test.dart --update-goldens
library;

import 'dart:io';

import 'package:ai_faculty_app/app.dart';
import 'package:ai_faculty_app/core/router/routes.dart';
import 'package:ai_faculty_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support.dart';

const _folder = '../docs/screenshots/screens';

Future<void> _loadIcons() async {
  final flutter = File(Platform.resolvedExecutable).parent.path.split(RegExp(r'[\\/]bin[\\/]')).first;
  final file = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  await (FontLoader('MaterialIcons')
        ..addFont(file.readAsBytes().then(ByteData.sublistView)))
      .load();
}

void main() {
  setUpAll(() async {
    await loadFonts();
    await _loadIcons();
  });

  Future<void> save(WidgetTester tester, String name) =>
      expectLater(find.byType(CollegeApp), matchesGoldenFile('$_folder/$name.png'));

  Future<void> loadLogo(WidgetTester tester) async {
    await tester.runAsync(
      () async {
        final context = tester.element(find.byType(Scaffold).first);
        await Future.wait([
          precacheImage(LogoCard.university, context),
          precacheImage(LogoCard.faculty, context),
        ]);
      },
    );
    await settle(tester);
  }

  for (final (name, size, language, theme) in [
    ('small-ar-light', const Size(360, 640), 'ar', 'light'),
    ('large-ar-dark', const Size(412, 915), 'ar', 'dark'),
    ('large-en-light', const Size(412, 915), 'en', 'light'),
    ('small-en-dark', const Size(360, 640), 'en', 'dark'),
    ('tablet-ar-light', const Size(1000, 800), 'ar', 'light'),
  ]) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      useScreen(tester, size);
      final settings = {'locale': language, 'theme_mode': theme};
      final guest = await TestPhone.create(settings: settings);
      await guest.open(tester);
      await loadLogo(tester);
      await save(tester, '$name-login');
      await tester.pumpWidget(const SizedBox());

      final phone = await TestPhone.create(signedIn: true, settings: settings);
      phone.server
        ..on('GET', '/api/attendance/absences', (_) => (200, fixture('absences_5')))
        ..on('GET', '/api/student/tasks', (_) => (200, fixture('tasks_5')));
      await phone.open(tester);
      await save(tester, '$name-home');
      for (final tab in [Routes.schedule, Routes.courses, Routes.more]) {
        Routes.open(tester.element(find.byType(Scaffold).first), tab);
        await settle(tester);
        await save(tester, '$name${tab.replaceAll('/', '-')}');
      }
      for (final screen in [
        Routes.exams,
        Routes.grades,
        Routes.gpaCalculator,
        Routes.attendance,
        Routes.requests,
        Routes.newRequest,
        Routes.help,
        Routes.notifications,
        Routes.notificationSettings,
        Routes.profile,
        Routes.settings,
      ]) {
        await goTo(tester, screen);
        await save(tester, '$name${screen.replaceAll('/', '-')}');
      }
      debugDisableShadows = true;
    });
  }
}
