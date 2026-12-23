import 'package:ai_faculty_app/core/config/app_config.dart';
import 'package:ai_faculty_app/core/error/failure.dart';
import 'package:ai_faculty_app/core/links/attendance_link.dart';
import 'package:ai_faculty_app/core/utils/format.dart';
import 'package:ai_faculty_app/core/utils/json.dart';
import 'package:ai_faculty_app/features/attendance/domain/attendance.dart';
import 'package:ai_faculty_app/features/auth/domain/student.dart';
import 'package:ai_faculty_app/features/courses/domain/course.dart';
import 'package:ai_faculty_app/features/notifications/domain/notification.dart';
import 'package:ai_faculty_app/features/schedule/domain/schedule.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const uuid = '0f8b2c1e-1111-4222-8333-abcdefabcdef';

void main() {
  test('time left counts calendar days, and hours on the last day', () {
    final fmt = Fmt(lookupAppLocalizations(const Locale('en')));
    final exam = DateTime(2026, 12, 28, 13);
    expect(fmt.until(exam, DateTime(2026, 12, 23, 15)), '5 days');
    expect(fmt.until(exam, DateTime(2026, 12, 23, 9)), '5 days');
    expect(fmt.until(exam, DateTime(2026, 12, 27, 9)), '1 day');
    expect(fmt.until(exam, DateTime(2026, 12, 27, 15)), '22 h 0 min');
  });

  group('server address', () {
    test('debug uses the emulator address, release needs a real one', () {
      expect(AppConfig.resolveBaseUrl('', isRelease: false), 'http://10.0.2.2:5000');
      expect(AppConfig.resolveBaseUrl('', isRelease: true), isNull);
      expect(AppConfig.resolveBaseUrl('not an address', isRelease: true), isNull);
      expect(AppConfig.resolveBaseUrl('https://a.edu/', isRelease: true), 'https://a.edu');
    });
  });

  group('attendance link', () {
    test('accepts the web link, the app link and the bare id', () {
      for (final text in [
        uuid,
        uuid.toUpperCase(),
        ' $uuid\n',
        'https://college.test/attend/$uuid',
        'http://192.168.1.5:5000/attend/$uuid?next=http://evil.test#x',
        'aifaculty://attend/$uuid',
        'aifaculty://attend/$uuid/?host=evil.test',
      ]) {
        expect(attendanceSessionFrom(text), uuid, reason: text);
      }
    });

    test('refuses everything else', () {
      for (final text in [
        '',
        'hello',
        'https://college.test/attend/',
        'https://college.test/attend/123',
        'https://college.test/other/$uuid',
        'https://college.test/x/attend/$uuid',
        'aifaculty://login/$uuid',
        'other://attend/$uuid',
        'javascript:alert(1)//attend/$uuid',
        '$uuid-extra',
      ]) {
        expect(attendanceSessionFrom(text), isNull, reason: text);
      }
    });
  });

  group('models read real answers', () {
    test('times become local time', () {
      final time = parseTime('2026-10-04T10:00:00+03:00')!;
      expect(time.isUtc, isFalse);
      expect(time.toUtc(), DateTime.utc(2026, 10, 4, 7));
      expect(parseTime(null), isNull);
      expect(parseTime('soon'), isNull);
    });

    test('student, with empty fields as null', () {
      final student = Student.fromJson(
        Map.from(fixture('login')['student'] as Map)..['department'] = '',
      );
      expect(student.code, '2024001');
      expect(student.phone, isNull);
      expect(student.department, isNull);
      expect(student.mustChangePassword, isFalse);
    });

    test('weekly schedule', () {
      final week = WeekSchedule.fromJson(fixture('week'));
      expect(week.days, hasLength(7));
      expect(week.days.first.date.weekday, DateTime.saturday);
      final classes = week.days.expand((day) => day.classes).toList();
      expect(classes, isNotEmpty);
      expect(classes.every((item) => item.end.isAfter(item.start)), isTrue);
      expect(classes.every((item) => !item.start.isUtc), isTrue);

      final other = WeekSchedule.fromJson(fixture('week_5'));
      expect(other.missingGroups, isNotEmpty);
    });

    test('attendance, notifications and switches', () {
      expect(AttendanceStats.fromJson(fixture('stats')).courses, hasLength(1));
      expect(fixture('history').list('records', AttendanceEntry.fromJson), hasLength(4));
      final items = fixture('notifications').list('notifications', AppNotification.fromJson);
      expect(items, hasLength(2));
      expect(items.first.sentAt, isNotNull);
      expect(switchesFrom(fixture('preferences')).values, everyElement(isTrue));
    });

    test('a course is full only when it has a limit', () {
      Course course(int capacity, int registered) =>
          Course.fromJson({'capacity': capacity, 'registered_count': registered});
      expect(course(0, 500).isFull, isFalse);
      expect(course(0, 500).freeSeats, isNull);
      expect(course(30, 29).isFull, isFalse);
      expect(course(30, 30).isFull, isTrue);
      expect(course(30, 31).freeSeats, 0);
    });
  });

  group('requests', () {
    test('requests that run together wait for one refresh', () async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.secure.load();
      phone.server
        ..on('GET', '/api/exams', (r) {
          final ok = r.headers['Authorization'] == 'Bearer access-2';
          return ok ? (200, fixture('exams')) : (401, {'code': 'session_expired'});
        })
        ..on('POST', '/api/auth/refresh', (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return (200, {'access_token': 'access-2', 'refresh_token': 'refresh-2'});
        });

      final answers = await Future.wait([for (var i = 0; i < 5; i++) phone.api.get('/api/exams')]);

      expect(answers, hasLength(5));
      expect(phone.server.sent('POST', '/api/auth/refresh'), hasLength(1));
      expect(phone.secure.refreshToken, 'refresh-2');
    });

    test('a refused refresh ends the login', () async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.secure.load();
      phone.server
        ..on('GET', '/api/exams', (_) => (401, {'code': 'session_expired'}))
        ..on('POST', '/api/auth/refresh', (_) => (401, {'code': 'session_expired'}));
      final ended = phone.api.onSessionExpired.first;

      await expectLater(
        phone.api.get('/api/exams'),
        throwsA(isA<Failure>().having((f) => f.kind, 'kind', FailureKind.session)),
      );
      await ended;
      expect(phone.secure.refreshToken, isNull);
    });

    test('no internet during the refresh keeps the login', () async {
      final phone = await TestPhone.create(signedIn: true);
      await phone.secure.load();
      phone.server.on('GET', '/api/exams', (_) {
        phone.server.isOffline = true;
        return (401, {'code': 'session_expired'});
      });

      await expectLater(
        phone.api.get('/api/exams'),
        throwsA(isA<Failure>().having((f) => f.isOffline, 'offline', isTrue)),
      );
      expect(phone.secure.refreshToken, 'refresh-1');
    });

    test('a failed login does not refresh', () async {
      final phone = await TestPhone.create();
      phone.server.on('POST', '/api/auth/login', (_) => (401, {'code': 'invalid_credentials'}));
      await expectLater(
        phone.api.postPublic('/api/auth/login', {}),
        throwsA(isA<Failure>().having((f) => f.code, 'code', 'invalid_credentials')),
      );
      expect(phone.server.sent('POST', '/api/auth/refresh'), isEmpty);
    });

    test('the device id is random and stays the same', () async {
      final phone = await TestPhone.create();
      final id = await phone.secure.deviceId();
      expect(id, hasLength(32));
      expect(await phone.secure.deviceId(), id);
    });
  });
}
