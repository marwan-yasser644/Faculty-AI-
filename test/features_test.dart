import 'package:ai_faculty_app/core/router/routes.dart';
import 'package:ai_faculty_app/core/services/file_service.dart';
import 'package:ai_faculty_app/core/utils/format.dart';
import 'package:ai_faculty_app/core/utils/json.dart';
import 'package:ai_faculty_app/features/courses/domain/registration.dart';
import 'package:ai_faculty_app/features/exams/domain/exam.dart';
import 'package:ai_faculty_app/features/exams/presentation/exams_screen.dart';
import 'package:ai_faculty_app/features/grades/domain/grades.dart';
import 'package:ai_faculty_app/features/reminders/domain/reminder_plan.dart';
import 'package:ai_faculty_app/features/schedule/domain/schedule.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'support.dart';

ClassTime classAt(DateTime start, {ClassStatus status = ClassStatus.scheduled, String id = '1'}) =>
    ClassTime(
      id: id,
      nameEn: 'AI',
      nameAr: 'ذكاء',
      instructor: 'Dr. A',
      room: 'Hall 1',
      start: start,
      end: start.add(const Duration(hours: 2)),
      status: status,
    );

void main() {
  setUpAll(() async {
    await loadFonts();
    await initializeDateFormatting();
  });

  group('schedule rules', () {
    test('the week starts on Saturday', () {
      expect(weekStart(DateTime(2026, 10, 3)), DateTime(2026, 10, 3)); // Saturday
      expect(weekStart(DateTime(2026, 10, 4, 15)), DateTime(2026, 10, 3));
      expect(weekStart(DateTime(2026, 10, 9)), DateTime(2026, 10, 3)); // Friday
      expect(weekStart(DateTime(2027, 1, 1)), DateTime(2026, 12, 26));
    });

    test('the next class is a real one, or the one that is running', () {
      final now = DateTime(2026, 10, 4, 11);
      final running = classAt(DateTime(2026, 10, 4, 10));
      final later = classAt(DateTime(2026, 10, 4, 13));
      expect(nextClass([later, running], now), running);
      expect(
        nextClass([
          classAt(DateTime(2026, 10, 4, 12), status: ClassStatus.cancelled),
          classAt(DateTime(2026, 10, 4, 12), status: ClassStatus.movedAway),
          later,
        ], now),
        later,
      );
      expect(nextClass([classAt(DateTime(2026, 10, 4, 8))], now), isNull);
    });
  });

  group('reminders', () {
    final now = DateTime(2026, 10, 4, 9);
    final l10n = lookupAppLocalizations(const Locale('ar'));
    final exams = [
      Exam.fromJson({
        'course_name': 'AI',
        'course_name_ar': 'ذكاء',
        'start_time': DateTime(2026, 10, 5, 8).toIso8601String(),
        'end_time': DateTime(2026, 10, 5, 9).toIso8601String(),
        'room': 'Hall 1',
        'seat_number': 14,
      }),
    ];

    test('before held classes, one day and two hours before exams', () {
      final plan = planReminders(
        classes: [
          classAt(DateTime(2026, 10, 4, 10)),
          classAt(DateTime(2026, 10, 4, 9, 20)), // Its reminder time has passed.
          classAt(DateTime(2026, 10, 4, 12), status: ClassStatus.cancelled),
        ],
        classMinutes: 30,
        exams: exams,
        remindExams: true,
        now: now,
        fmt: Fmt(l10n),
      );
      expect(plan.map((item) => item.at), [
        DateTime(2026, 10, 4, 9, 30),
        DateTime(2026, 10, 5, 6), // One day before is already in the past.
      ]);
      expect(plan.last.payload, 'exam_reminder');
      expect(plan.last.body, contains('14'));
      expect(plan.map((item) => item.id).toSet(), hasLength(2));
    });

    test('respects both switches and the limit of the phone', () {
      final many = [for (var i = 1; i < 90; i++) classAt(now.add(Duration(hours: i)))];
      List<Object> plan(int minutes, bool forExams) => planReminders(
        classes: many,
        classMinutes: minutes,
        exams: exams,
        remindExams: forExams,
        now: now,
        fmt: Fmt(l10n),
      );
      expect(plan(0, false), isEmpty);
      expect(plan(0, true), hasLength(1));
      expect(plan(15, true), hasLength(50));
    });

    testWidgets('are planned after a choice and removed on logout', (tester) async {
      useScreen(tester, const Size(412, 2000));
      final phone = await TestPhone.create(signedIn: true);
      await phone.open(tester);
      final before = phone.reminders.planned.length;
      await goTo(tester, Routes.notificationSettings);
      await tapText(tester, '30 دقيقة');
      expect(phone.reminders.planned.length, greaterThan(before));
      expect(phone.store.getInt('class_reminder_minutes'), 30);

      await tester.tap(find.byType(BackButton));
      await settle(tester);
      await tapText(tester, 'المزيد');
      await tapText(tester, 'تسجيل الخروج');
      await tapText(tester, 'تسجيل الخروج');
      expect(phone.reminders.planned, isEmpty);
      expect(phone.store.saved('dashboard'), isNull);
    });

    testWidgets('a blocked phone says so and keeps the old choice', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      phone.reminders.isAllowed = false;
      await phone.open(tester);
      await goTo(tester, Routes.notificationSettings);
      await tapText(tester, '15 دقيقة');
      expect(find.textContaining('الإشعارات مغلقة'), findsOneWidget);
      expect(phone.store.getInt('class_reminder_minutes'), isNull);
    });
  });

  group('GPA', () {
    test('matches the backend and follows each repeat rule', () {
      final grades = Grades.fromJson(fixture('grades'));
      expect(gpaOf(grades.attempts, grades.repeatRule), grades.cumulativeGpa);

      const attempts = [Attempt('1', 2, 3), Attempt('2', 3.7, 4), Attempt('1', 1, 3)];
      expect(gpaOf(attempts, 'best'), 2.97); // (2x3 + 3.7x4) / 7 = 2.971
      expect(gpaOf(attempts, 'latest'), 2.54); // (1x3 + 3.7x4) / 7 = 2.543
      expect(gpaOf(attempts, 'average'), 2.38);
      expect(gpaOf(const [], 'best'), isNull);
    });

    test('rounds half up', () {
      expect(gpaOf(const [Attempt('1', 2.33, 1), Attempt('2', 2.34, 1)], 'best'), 2.34);
      expect(gpaOf(const [Attempt('1', 1.01, 1), Attempt('2', 1, 1)], 'best'), 1.01);
    });

    test('an estimate replaces the old attempt only as the rule says', () {
      final grades = Grades.fromJson(fixture('grades'));
      final open = grades.undecided;
      expect(open, isNotEmpty);
      final estimate = grades.estimate({open.first.courseId: 0});
      expect(estimate, lessThan(grades.cumulativeGpa!));
      expect(grades.estimate({}), grades.cumulativeGpa);
    });
  });

  group('home', () {
    testWidgets('shows the next class, its room and the tasks', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.open(tester);
      final today = ClassTime.listFrom(fixture('dashboard'), 'today_lectures').single;
      expect(find.text(today.nameAr), findsWidgets);
      expect(find.text(today.room), findsWidgets);
      final task = (fixture('tasks')['tasks'] as List).first as Map;
      await tapText(tester, task['title'] as String);
      expect(find.text('مقرراتي'), findsOneWidget);
    });

    testWidgets('shows the exam within seven days, not a later one', (tester) async {
      useScreen(tester, const Size(412, 3000));
      final phone = await TestPhone.create(signedIn: true);
      await phone.open(tester);
      expect(find.text('الامتحان القادم'), findsOneWidget);

      final late = fixture('exams');
      ((late['exams'] as List).single as Map)
        ..['start_time'] = phone.now.add(const Duration(days: 8)).toUtc().toIso8601String()
        ..['end_time'] = phone.now.add(const Duration(days: 8, hours: 1)).toUtc().toIso8601String();
      final other = await TestPhone.create(signedIn: true);
      other.server.on('GET', '/api/exams', (_) => (200, late));
      await tester.pumpWidget(const SizedBox());
      await other.open(tester);
      expect(find.text('الامتحان القادم'), findsNothing);
    });
  });

  group('schedule screen', () {
    testWidgets('starts today and loads other weeks from Saturday', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.open(tester);
      await tapText(tester, 'الجدول');
      final saturday = weekStart(phone.now);
      String asked() =>
          phone.server.sent('GET', '/api/schedule/weekly').last.queryParameters['week_start']
              as String;
      expect(asked(), dateParam(saturday));
      await tester.tap(find.byTooltip('الأسبوع التالي'));
      await settle(tester);
      expect(asked(), dateParam(addDays(saturday, 7)));
      await tapText(tester, 'اليوم');
      expect(find.text(Fmt(lookupAppLocalizations(const Locale('ar'))).day(phone.now)), findsOne);
    });

    testWidgets('marks a cancelled class with its reason', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      final week = fixture('week');
      for (final day in week['days'] as List) {
        for (final item in (day as Map)['lectures'] as List) {
          (item as Map)
            ..['status'] = 'cancelled'
            ..['reason'] = 'سفر الأستاذ';
        }
      }
      phone.server.on('GET', '/api/schedule/weekly', (_) => (200, week));
      await phone.open(tester);
      await tapText(tester, 'الجدول');
      expect(find.text('ملغاة'), findsWidgets);
      expect(find.textContaining('سفر الأستاذ'), findsWidgets);
    });

    testWidgets('says what to do about a missing group', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      phone.server.on('GET', '/api/schedule/weekly', (_) => (200, fixture('week_5')));
      await phone.open(tester);
      await tapText(tester, 'الجدول');
      expect(find.textContaining('لم تُحدَّد مجموعتك'), findsOneWidget);
      await tapText(tester, 'اختر المجموعة');
      expect(find.text('مقرراتي'), findsOneWidget);
    });
  });

  group('registration', () {
    test('my own group or the only open one is chosen at the start', () {
      final groups = CourseGroups.fromJson(fixture('groups'));
      expect(groups.startingChoice.keys, ['lecture', 'section']);
      final json = fixture('groups');
      for (final group in json['groups'] as List) {
        (group as Map)['is_mine'] = false;
      }
      expect(CourseGroups.fromJson(json).startingChoice.keys, ['lecture']);
    });

    testWidgets('the course list shows seats and exact reasons', (tester) async {
      useScreen(tester, const Size(412, 3000));
      final phone = await TestPhone.create(signedIn: true);
      final json = fixture('available');
      ((json['courses'] as List)[1] as Map)
        ..['is_available'] = false
        ..['reasons'] = [
          {'code': 'missing_prerequisite', 'message': 'يجب اجتياز: AI100'},
        ];
      phone.server.on('GET', '/api/courses/available', (_) => (200, json));
      await phone.open(tester);
      await tapText(tester, 'المقررات');
      await tapText(tester, 'إضافة مقرر');
      // Two courses have a limit. The third has none: no seats and never "full".
      expect(find.text('30 مكانًا متاحًا'), findsNWidgets(2));
      expect(find.text('0 من 30 مكانًا محجوزة'), findsNWidgets(2));
      expect(find.text('متاح'), findsNWidgets(2));
      expect(find.text('غير متاح'), findsOneWidget);
      expect(find.text('المقرر مكتمل'), findsNothing);
      expect(find.text('يجب اجتياز: AI100'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'تسجيل'), findsNWidgets(2));
    });

    testWidgets('registering sends one group of each type', (tester) async {
      useScreen(tester, const Size(412, 3000));
      final phone = await TestPhone.create(signedIn: true);
      final groups = fixture('groups');
      for (final group in groups['groups'] as List) {
        (group as Map)['is_mine'] = false;
      }
      final courses = fixture('available');
      phone.server
        ..on('GET', '/api/courses/available', (_) => (200, courses))
        ..on('GET', '/api/courses/4/groups', (_) => (200, groups))
        ..on(
          'POST',
          '/api/courses/register',
          (_) => (201, {'message': 'ok', 'status': 'pending'}),
        );
      await phone.open(tester);
      await tapText(tester, 'المقررات');
      await tapText(tester, 'إضافة مقرر');
      await tester.tap(find.widgetWithText(FilledButton, 'تسجيل').first);
      await settle(tester);

      FilledButton submit() =>
          tester.widget(find.widgetWithText(FilledButton, 'تأكيد التسجيل'));
      expect(submit().onPressed, isNull); // The section is not chosen yet.
      await tapText(tester, 'Section 2'); // Full.
      expect(submit().onPressed, isNull);
      expect(find.text('انضم إلى قائمة الانتظار'), findsOneWidget);
      await tapText(tester, 'Section 1');
      await tapText(tester, 'تأكيد التسجيل');
      expect(phone.server.sent('POST', '/api/courses/register').single.data, {
        'course_id': '4',
        'group_ids': ['1', '2'],
      });
      expect(find.textContaining('في انتظار موافقة المرشد'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('dropping asks first', (tester) async {
      useScreen(tester, const Size(412, 2000));
      final phone = await TestPhone.create(signedIn: true);
      phone.server.on('DELETE', '/api/courses/drop/1', (_) => (200, {'message': 'ok'}));
      await phone.open(tester);
      await tapText(tester, 'المقررات');
      await tester.ensureVisible(find.text('حذف المقرر').first);
      await tester.tap(find.text('حذف المقرر').first);
      await settle(tester);
      await tapText(tester, 'إلغاء');
      expect(phone.server.sent('DELETE', '/api/courses/drop/1'), isEmpty);
      await tester.tap(find.text('حذف المقرر').first);
      await settle(tester);
      await tapText(tester, 'حذف المقرر');
      expect(phone.server.sent('DELETE', '/api/courses/drop/1'), hasLength(1));
      await tester.pump(const Duration(seconds: 5));
    });

    for (final (state, text) in [
      ('not_open', 'يبدأ التسجيل بعد'),
      ('open', 'التسجيل مفتوح'),
      ('closed', 'التسجيل مغلق'),
    ]) {
      testWidgets('the banner shows $state', (tester) async {
        final phone = await TestPhone.create(signedIn: true);
        final json = fixture('registration');
        (json['period'] as Map)
          ..['state'] = state
          ..['opens_at'] = phone.now.add(const Duration(days: 3)).toUtc().toIso8601String();
        phone.server.on('GET', '/api/registration', (_) => (200, json));
        await phone.open(tester);
        await tapText(tester, 'المقررات');
        expect(find.textContaining(text), findsWidgets);
      });
    }
  });

  group('exams', () {
    testWidgets('shows room, seat and countdown, also without internet', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.store.save('exams', fixture('exams'), at: phone.now);
      phone.server.isOffline = true;
      await phone.open(tester);
      await goTo(tester, Routes.exams);
      expect(find.text('AI - Hall 1'), findsOneWidget);
      expect(find.text('1'), findsWidgets);
      expect(find.textContaining('بعد 4 أيام'), findsOneWidget);
      expect(find.textContaining('بيانات محفوظة'), findsOneWidget);
    });

    test('a wrong phone clock does not change the countdown', () {
      final list = ExamList.fromJson(fixture('exams'));
      final loadedAt = list.serverTime!.subtract(const Duration(hours: 5));
      expect(list.clockError(loadedAt), const Duration(hours: 5));
    });

    testWidgets('an exam notification opens this screen', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.open(tester);
      phone.reminders.tap!('exam_reminder');
      await settle(tester);
      expect(find.byType(ExamsScreen), findsOneWidget);
    });
  });

  group('grades', () {
    testWidgets('an unpublished mark is "not announced", never zero', (tester) async {
      useScreen(tester, const Size(412, 3000));
      final phone = await TestPhone.create(signedIn: true);
      await phone.open(tester);
      await goTo(tester, Routes.grades);
      expect(find.text('4.00'), findsOneWidget);
      final course = Grades.fromJson(fixture('grades')).terms.first.courses.first;
      await tapText(tester, course.nameAr);
      expect(find.text('لم تُعلن بعد'), findsAtLeast(3));
      expect(find.textContaining('0 من'), findsNothing);
      expect(phone.store.saved('grades'), isNull); // Marks stay off the phone.
    });

    testWidgets('the calculator is marked as an estimate', (tester) async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.open(tester);
      await goTo(tester, Routes.gpaCalculator);
      expect(find.textContaining('تقديري'), findsWidgets);
      await tester.ensureVisible(find.text('F').first);
      await tester.tap(find.text('F').first);
      await settle(tester);
      expect(find.text('4.00'), findsNothing);
    });

    testWidgets('an appeal is sent with its text', (tester) async {
      useScreen(tester, const Size(412, 3000));
      final phone = await TestPhone.create(signedIn: true);
      final json = fixture('grades');
      final course = (((json['terms'] as List).last as Map)['courses'] as List).first as Map;
      course
        ..['can_appeal'] = true
        ..['result_id'] = '15';
      phone.server
        ..on('GET', '/api/grades', (_) => (200, json))
        ..on('POST', '/api/grades/appeals', (_) => (201, {'message': 'ok'}));
      await phone.open(tester);
      await goTo(tester, Routes.grades);
      await tapText(tester, course['course_name_ar'] as String);
      await tapText(tester, 'تقديم تظلم');
      await tapText(tester, 'إرسال التظلم');
      expect(phone.server.sent('POST', '/api/grades/appeals'), isEmpty);
      await tester.enterText(field('سبب التظلم'), 'راجعوا السؤال الثاني');
      await tapText(tester, 'إرسال التظلم');
      expect(phone.server.sent('POST', '/api/grades/appeals').single.data, {
        'result_id': '15',
        'text': 'راجعوا السؤال الثاني',
      });
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('requests', () {
    Map<String, dynamic> request(String status) => {
      'id': '7',
      'type_id': '1',
      'type_name': 'شهادة قيد',
      'status': status,
      'staff_note': 'أرسل صورة أوضح',
      'text': 'أحتاج شهادة',
      'files': [
        {'id': '3', 'name': 'card.jpg', 'content_type': 'image/jpeg', 'size': 2048},
      ],
      'history': [
        {'status': 'received', 'note': null, 'by_student': true, 'at': '2026-10-04T10:00:00+03:00'},
      ],
    };

    testWidgets('a new request needs its files, then sends a form', (tester) async {
      useScreen(tester, const Size(412, 2000));
      final phone = await TestPhone.create(signedIn: true);
      phone.server.on(
        'POST',
        '/api/requests',
        (_) => (201, {'message': 'ok', 'request': request('received')}),
      );
      await phone.open(tester);
      await goTo(tester, Routes.requests);
      await tapText(tester, 'طلب جديد');
      final type = (fixture('request_types')['types'] as List).first as Map;
      await tapText(tester, type['name'] as String);
      await tester.enterText(field('تفاصيل الطلب'), 'أحتاج شهادة');
      await tapText(tester, 'إرسال الطلب');
      expect(find.textContaining('يجب إرفاق ملف واحد'), findsOneWidget);

      phone.files.next = [PickedFile('big.pdf', 6 * 1024 * 1024, () async => Uint8List(0))];
      await tapText(tester, 'إرفاق ملف');
      expect(find.text('big.pdf'), findsNothing);
      phone.files.next = [PickedFile('card.jpg', 3, () async => Uint8List.fromList([1, 2, 3]))];
      await tapText(tester, 'إرفاق ملف');
      expect(find.text('card.jpg'), findsOneWidget);

      await tapText(tester, 'إرسال الطلب');
      final form = phone.server.sent('POST', '/api/requests').single.data as FormData;
      expect(Map.fromEntries(form.fields), {'type_id': type['id'], 'text': 'أحتاج شهادة'});
      expect(form.files.single.value.filename, 'card.jpg');
      expect(find.text('ماذا تحتاج؟'), findsNothing); // Back at the list.
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('shows status and history, takes a reply and opens a file', (tester) async {
      useScreen(tester, const Size(412, 2000));
      final phone = await TestPhone.create(signedIn: true);
      phone.server
        ..on('GET', '/api/requests/7', (_) => (200, request('needs_info')))
        ..on('GET', '/api/requests/7/files/3', (_) => (200, 'x'))
        ..on('POST', '/api/requests/7/reply', (_) => (200, {'message': 'ok'}));
      await phone.open(tester);
      await goTo(tester, Routes.forNotification('student_request', '7'));
      expect(find.text('مطلوب معلومات'), findsOneWidget);
      expect(find.text('أرسل صورة أوضح'), findsOneWidget);
      await tapText(tester, 'card.jpg');
      expect(phone.files.opened, ['card.jpg']);
      await tester.enterText(field('ردك'), 'هذه الصورة');
      await tapText(tester, 'إرسال الرد');
      expect(phone.server.sent('POST', '/api/requests/7/reply'), hasLength(1));
      await tester.pump(const Duration(seconds: 5));
    });
  });

  testWidgets('absences left are shown', (tester) async {
    final phone = await TestPhone.create(signedIn: true);
    phone.server.on('GET', '/api/attendance/absences', (_) => (200, fixture('absences_5')));
    await phone.open(tester);
    await goTo(tester, Routes.attendance);
    expect(find.text('الغياب المتبقي لك'), findsOneWidget);
    expect(find.text('إنذار أول'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('a read notification opens its screen', (tester) async {
    final phone = await TestPhone.create(signedIn: true);
    phone.server
      ..on(
        'GET',
        '/api/notifications',
        (_) => (
          200,
          {
            'notifications': [
              {
                'id': 'p1',
                'type': 'exam_reminder',
                'title': 'موعد امتحان',
                'body': '',
                'sent_at': '2026-10-04T08:00:00+03:00',
                'is_read': false,
                'related_entity_id': '1',
              },
            ],
          },
        ),
      )
      ..on('PATCH', '/api/notifications/p1/read', (_) => (200, {'message': 'ok'}));
    await phone.open(tester);
    await goTo(tester, Routes.notifications);
    await tapText(tester, 'موعد امتحان');
    expect(phone.server.sent('PATCH', '/api/notifications/p1/read'), hasLength(1));
    expect(find.byType(ExamsScreen), findsOneWidget);
  });
}
