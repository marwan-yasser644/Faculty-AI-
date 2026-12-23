import 'dart:async';

import 'package:ai_faculty_app/core/router/routes.dart';
import 'package:ai_faculty_app/features/auth/domain/student.dart';
import 'package:ai_faculty_app/features/auth/presentation/auth_controller.dart';
import 'package:ai_faculty_app/features/auth/presentation/login_screen.dart';
import 'package:ai_faculty_app/features/auth/presentation/splash_view.dart';
import 'package:ai_faculty_app/features/home/presentation/home_screen.dart';
import 'package:ai_faculty_app/features/attendance/presentation/scan_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const uuid = '0f8b2c1e-1111-4222-8333-abcdefabcdef';
const link = 'https://college.test/attend/$uuid';
const submit = '/api/attendance/submit';

Student student({bool mustChange = false}) => Student.fromJson({
  ...fixture('login')['student'] as Map<String, dynamic>,
  'must_change_password': mustChange,
});

Finder tab(String name) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(name));

Future<void> logIn(WidgetTester tester) async {
  await tester.enterText(field('كود الطالب'), '2024001');
  await tester.enterText(field('كلمة المرور'), 'Sample-pass-1');
  await tester.tap(find.widgetWithText(FilledButton, 'دخول'));
  await settle(tester);
}

void main() {
  setUpAll(loadFonts);

  group('where to go', () {
    String? go(AuthState auth, String path, {bool pending = false}) =>
        redirectFor(auth, path, hasPendingAttendance: pending);

    test('login first, then the password, then the attendance link', () {
      expect(go(const AuthChecking(), '/home'), Routes.start);
      expect(go(const SignedOut(), '/home', pending: true), Routes.login);
      expect(go(const SignedOut(), '/login'), isNull);
      final forced = SignedIn(student(mustChange: true));
      expect(go(forced, '/login', pending: true), Routes.forcedPassword);
      expect(go(forced, '/courses'), Routes.forcedPassword);
      final ready = SignedIn(student());
      expect(go(ready, Routes.forcedPassword, pending: true), Routes.scan);
      expect(go(ready, Routes.start), Routes.home);
      expect(go(ready, Routes.courses), isNull);
    });
  });

  group('start', () {
    testWidgets('without a login it opens the login screen', (tester) async {
      final phone = await TestPhone.create();
      await phone.open(tester);
      expect(find.byType(SplashView), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('with a login and no internet it opens the saved data', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.store.save('dashboard', fixture('dashboard'));
      phone.server.isOffline = true;
      await phone.open(tester);
      expect(find.byType(SplashView), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.textContaining('بيانات محفوظة'), findsOneWidget);
    });

    testWidgets('Home refreshes by itself when another page finds the internet', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.store.save('dashboard', fixture('dashboard'));
      phone.server
        ..on('GET', '/api/student/dashboard', (_) => (200, fixture('dashboard')))
        ..isOffline = true;
      await phone.open(tester);
      expect(find.textContaining('بيانات محفوظة'), findsOneWidget);

      phone.server.isOffline = false;
      await tester.tap(tab('الجدول'));
      await settle(tester);
      await tester.tap(tab('الرئيسية'));
      await settle(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.textContaining('بيانات محفوظة'), findsNothing);
    });

    testWidgets('a server that never answers does not hang the splash', (tester) async {
      final phone = await TestPhone.create(signedIn: true, hasProfile: false);
      final never = Completer<Answer>();
      phone.server.on('GET', '/api/student/profile', (_) => never.future);
      await phone.open(tester);
      expect(find.byType(SplashView), findsOneWidget);
      await tester.pump(const Duration(seconds: 13));
      await settle(tester);
      expect(find.byType(SplashView), findsNothing);
      expect(find.text('لا يوجد اتصال'), findsOneWidget);

      phone.server.on(
        'GET',
        '/api/student/profile',
        (_) => (200, fixture('login')['student'] as Object),
      );
      await tester.tap(find.text('حاول مرة أخرى'));
      await settle(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      never.complete((200, {}));
      await tester.pump(const Duration(seconds: 20));
    });
  });

  testWidgets('the app is light and Arabic at first, also on a dark phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final phone = await TestPhone.create();
    await phone.open(tester);
    final context = tester.element(find.byType(LoginScreen));
    expect(Theme.of(context).brightness, Brightness.light);
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('a link that arrives during the splash opens after it', (tester) async {
    final phone = await TestPhone.create(signedIn: true);
    phone.server.on('POST', submit, (_) => (409, {'code': 'duplicate', 'message': '-'}));
    final opening = phone.open(tester);
    phone.links.add(link);
    await opening;
    await settle(tester);
    expect(find.text('حضورك مسجّل من قبل'), findsOneWidget);
    expect(phone.server.sent('POST', submit), hasLength(1));
  });

  testWidgets('logout asks first', (tester) async {
    final phone = await TestPhone.create(signedIn: true);
    await phone.open(tester);
    await tester.tap(tab('المزيد'));
    await settle(tester);
    await tester.drag(find.byType(Scrollable).hitTestable().last, const Offset(0, -600));
    await settle(tester);
    await tapText(tester, 'تسجيل الخروج');
    expect(find.text('هل تريد تسجيل الخروج من التطبيق؟'), findsOneWidget);
    await tapText(tester, 'إلغاء');
    expect(find.byType(LoginScreen), findsNothing);
    expect(phone.secure.refreshToken, 'refresh-1');
  });

  testWidgets('a slow phone is not called "no internet" and the app goes on', (tester) async {
    final phone = await TestPhone.create(signedIn: true);
    phone.secure.delay = const Duration(seconds: 20);
    await phone.open(tester);
    expect(find.byType(SplashView), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    await settle(tester);
    expect(find.byType(SplashView), findsNothing);
    expect(find.text('لا يوجد اتصال'), findsNothing);
    expect(find.textContaining('يستغرق الهاتف'), findsOneWidget);
    await tester.pump(const Duration(seconds: 12));
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  group('login', () {
    testWidgets('success opens home and sends the code', (tester) async {
      final phone = await TestPhone.create();
      await phone.open(tester);
      await logIn(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(phone.server.sent('POST', '/api/auth/login').single.data, {
        'username': '2024001',
        'password': 'Sample-pass-1',
      });
      expect(phone.secure.refreshToken, 'refresh-1');
    });

    testWidgets('a wrong password shows the message and stays', (tester) async {
      final phone = await TestPhone.create();
      phone.server.on(
        'POST',
        '/api/auth/login',
        (_) => (401, {'message': 'بيانات خاطئة', 'code': 'invalid_credentials'}),
      );
      await phone.open(tester);
      await logIn(tester);
      expect(
        find.descendant(of: field('كلمة المرور'), matching: find.text('بيانات خاطئة')),
        findsOneWidget,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
      // It goes away while typing, and the student can try again.
      await tester.enterText(field('كلمة المرور'), 'Sample-pass-2');
      await settle(tester);
      expect(find.text('بيانات خاطئة'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'دخول'));
      await settle(tester);
      expect(phone.server.sent('POST', '/api/auth/login'), hasLength(2));
    });

    testWidgets('the language switch changes the page and stays', (tester) async {
      final phone = await TestPhone.create();
      await phone.open(tester);
      await tapText(tester, 'English');
      expect(find.text('Welcome back'), findsOneWidget);
      expect(phone.store.getString('locale'), 'en');
      await tapText(tester, 'العربية');
      expect(find.text('Welcome back'), findsNothing);
    });

    testWidgets('the button stays above the keyboard on a small phone', (tester) async {
      useScreen(tester, const Size(360, 640));
      final phone = await TestPhone.create();
      await phone.open(tester);
      for (final label in ['كود الطالب', 'كلمة المرور']) {
        await tester.tap(field(label));
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await settle(tester);
        final button = tester.getRect(find.widgetWithText(FilledButton, 'دخول'));
        expect(button.bottom, lessThanOrEqualTo(360), reason: label);
        tester.view.viewInsets = FakeViewPadding.zero;
        await settle(tester);
      }
    });

    testWidgets('without internet it says so in a floating message', (tester) async {
      final phone = await TestPhone.create();
      phone.server.isOffline = true;
      await phone.open(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      await logIn(tester);
      expect(
        find.descendant(of: find.byType(SnackBar), matching: find.textContaining('الإنترنت')),
        findsOneWidget,
      );
    });

    testWidgets('empty fields are not sent', (tester) async {
      final phone = await TestPhone.create();
      await phone.open(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'دخول'));
      await settle(tester);
      expect(find.text('اكتب كود الطالب'), findsOneWidget);
      expect(phone.server.requests, isEmpty);
    });

    testWidgets('an ended session returns to login and clears the data', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      phone.server
        ..on('GET', '/api/student/dashboard', (_) => (401, {'code': 'session_expired'}))
        ..on('POST', '/api/auth/refresh', (_) => (401, {'code': 'session_expired'}));
      await phone.open(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.textContaining('انتهت جلستك'), findsOneWidget);
      expect(phone.store.saved('student'), isNull);
    });
  });

  group('password', () {
    testWidgets('a wrong current password does not log out', (tester) async {
      useScreen(tester, const Size(412, 1000));
      final phone = await TestPhone.create(signedIn: true);
      phone.server.on(
        'POST',
        '/api/auth/change-password',
        (_) => (400, {'message': 'كلمة المرور الحالية خاطئة', 'code': 'wrong_password'}),
      );
      await phone.open(tester);
      await tester.tap(find.text('المزيد'));
      await settle(tester);
      await tester.tap(find.text('الملف الشخصي'));
      await settle(tester);
      await tester.ensureVisible(find.text('تغيير كلمة المرور'));
      await tester.tap(find.text('تغيير كلمة المرور'));
      await settle(tester);
      await tester.enterText(field('كلمة المرور الحالية'), 'wrong');
      await tester.enterText(field('كلمة المرور الجديدة'), 'newpass12');
      await tester.enterText(field('أعد كتابة كلمة المرور الجديدة'), 'newpass12');
      await tester.tap(find.text('حفظ كلمة المرور'));
      await settle(tester);
      expect(find.text('كلمة المرور الحالية خاطئة'), findsOneWidget);
      expect(phone.secure.refreshToken, 'refresh-1');
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('attendance link', () {
    Answer recorded(_) => (
      201,
      {
        'accepted': true,
        'code': null,
        'message': 'تم',
        'course_name': 'AI',
        'submitted_at': '2026-10-04T10:05:00+03:00',
      },
    );

    testWidgets('waits for login and the new password, then is sent once', (tester) async {
      final phone = await TestPhone.create();
      final login = fixture('login');
      (login['student'] as Map)['must_change_password'] = true;
      phone.server
        ..on('POST', '/api/auth/login', (_) => (200, login))
        ..on(
          'POST',
          '/api/auth/change-password',
          (_) => (200, {'access_token': 'access-2', 'refresh_token': 'refresh-2'}),
        )
        ..on('POST', submit, recorded);
      await phone.open(tester);
      phone.links
        ..add(link)
        ..add(link); // Some phones send it twice.
      await settle(tester);
      expect(find.textContaining('سنسجّل حضورك'), findsOneWidget);

      await logIn(tester);
      expect(phone.server.sent('POST', submit), isEmpty);
      await tester.enterText(field('كلمة المرور الحالية'), 'Sample-pass-1');
      await tester.enterText(field('كلمة المرور الجديدة'), 'newpass12');
      await tester.enterText(field('أعد كتابة كلمة المرور الجديدة'), 'newpass12');
      await tester.tap(find.text('حفظ كلمة المرور'));
      await settle(tester);

      expect(find.text('تم تسجيل حضورك'), findsOneWidget);
      final sent = phone.server.sent('POST', submit).single;
      expect((sent.data as Map)['qr_token'], uuid);
      expect((sent.data as Map)['latitude'], 31.1);
      expect((sent.data as Map)['device_id'], hasLength(32));
      expect(sent.uri.host, 'server.test');
      expect(phone.secure.refreshToken, 'refresh-2');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('works while the app is open, and "back" goes home', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      phone.server.on('POST', submit, recorded);
      await phone.open(tester);
      phone.links.add('aifaculty://attend/$uuid');
      await settle(tester);
      expect(find.text('تم تسجيل حضورك'), findsOneWidget);
      await tester.tap(find.text('تم'));
      await settle(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(ScanScreen), findsNothing);
      expect(phone.server.sent('POST', submit), hasLength(1));
    });

    for (final (code, status, title) in [
      ('duplicate', 409, 'حضورك مسجّل من قبل'),
      ('closed', 410, 'انتهى وقت تسجيل الحضور'),
      ('expired', 410, 'انتهى وقت تسجيل الحضور'),
      ('outside_campus', 422, 'أنت خارج نطاق الكلية'),
      ('location_required', 422, 'نحتاج إلى موقعك'),
      ('invalid', 404, 'رمز الحضور غير صحيح'),
    ]) {
      testWidgets('shows $code clearly', (tester) async {
        final phone = await TestPhone.create(signedIn: true);
        phone.server.on('POST', submit, (_) => (status, {'code': code, 'message': '-'}));
        await phone.open(tester);
        phone.links.add(link);
        await settle(tester);
        expect(find.text(title), findsOneWidget);
      });
    }

    testWidgets('no internet: retry sends the same session', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      phone.server.on('POST', submit, recorded);
      await phone.open(tester);
      phone.server.isOffline = true;
      phone.links.add(link);
      await settle(tester);
      expect(find.text('لم يتم تسجيل الحضور'), findsOneWidget);
      phone.server.isOffline = false;
      await tester.tap(find.text('حاول مرة أخرى'));
      await settle(tester);
      expect(find.text('تم تسجيل حضورك'), findsOneWidget);
    });
  });

  testWidgets('scanning is one tap from every main screen', (tester) async {
    final phone = await TestPhone.create(signedIn: true);
    await phone.open(tester);
    for (final tab in ['الرئيسية', 'الجدول', 'المقررات', 'المزيد']) {
      await tester.tap(
        find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
      );
      await settle(tester);
      await tester.tap(
        find.descendant(of: find.byType(NavigationBar), matching: find.text('الحضور')),
      );
      await settle(tester);
      expect(find.byType(ScanScreen), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await settle(tester);
    }
  });
}
