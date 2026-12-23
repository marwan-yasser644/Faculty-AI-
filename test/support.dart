import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ai_faculty_app/app.dart';
import 'package:ai_faculty_app/core/di/providers.dart';
import 'package:ai_faculty_app/core/links/link_listener.dart';
import 'package:ai_faculty_app/core/network/api.dart';
import 'package:ai_faculty_app/core/services/device_permissions.dart';
import 'package:ai_faculty_app/core/services/file_service.dart';
import 'package:ai_faculty_app/core/services/location_service.dart';
import 'package:ai_faculty_app/core/services/reminder_service.dart';
import 'package:ai_faculty_app/core/storage/local_store.dart';
import 'package:ai_faculty_app/core/storage/secure_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A real answer of the backend, saved from the sample database.
Map<String, dynamic> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync()) as Map<String, dynamic>;

typedef Answer = (int status, Object body);

/// Stands in for the backend. Unknown addresses answer 404.
class FakeServer implements HttpClientAdapter {
  FakeServer() {
    for (final MapEntry(:key, :value) in const {
      '/api/student/dashboard': 'dashboard',
      '/api/schedule/weekly': 'week',
      '/api/registration': 'registration',
      '/api/courses/available': 'available',
      '/api/courses/registered': 'registered',
      '/api/courses/1/groups': 'groups',
      '/api/exams': 'exams',
      '/api/grades': 'grades',
      '/api/grades/appeals': 'appeals',
      '/api/attendance/history': 'history',
      '/api/attendance/stats': 'stats',
      '/api/attendance/absences': 'absences',
      '/api/student/tasks': 'tasks',
      '/api/requests/types': 'request_types',
      '/api/requests': 'requests',
      '/api/help': 'help',
      '/api/notifications': 'notifications',
      '/api/notifications/preferences': 'preferences',
    }.entries) {
      on('GET', key, (_) => (200, fixture(value)));
    }
    on('GET', '/api/student/profile', (_) => (200, fixture('login')['student'] as Object));
    on('POST', '/api/auth/login', (_) => (200, fixture('login')));
    on('POST', '/api/auth/logout', (_) => (200, {'message': 'ok'}));
  }

  final _answers = <String, FutureOr<Answer> Function(RequestOptions)>{};
  final requests = <RequestOptions>[];
  bool isOffline = false;

  void on(String method, String path, FutureOr<Answer> Function(RequestOptions) answer) =>
      _answers['$method $path'] = answer;

  Iterable<RequestOptions> sent(String method, String path) =>
      requests.where((r) => r.method == method && r.path == path);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (isOffline) {
      throw DioException.connectionError(requestOptions: options, reason: 'offline');
    }
    final (status, body) =
        await _answers['${options.method} ${options.path}']?.call(options) ??
        (404, {'message': 'غير موجود', 'code': 'not_found'});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class FakeLocation implements LocationService {
  LocationResult result = (latitude: 31.1, longitude: 30.9, problem: null);

  @override
  Future<LocationResult> current() async => result;

  @override
  Future<void> openLocationSettings() async {}
}

class FakePermissions implements DevicePermissions {
  @override
  Future<Access> camera() async => Access.denied; // There is no camera in tests.

  @override
  Future<void> openSettings() async {}
}

class FakeReminders implements ReminderService {
  List<Reminder> planned = const [];
  bool isAllowed = true;
  void Function(String payload)? tap;

  @override
  Future<void> start(void Function(String payload) onTap) async => tap = onTap;

  @override
  Future<bool> askPermission() async => isAllowed;

  @override
  Future<bool> canBeExact() async => true;

  @override
  Future<void> askExact() async {}

  @override
  Future<void> replaceAll(List<Reminder> reminders, {required String channelName}) async =>
      planned = reminders;

  @override
  Future<void> showNow(Reminder reminder, {required String channelName}) async {}
}

class FakeFiles implements FileService {
  List<PickedFile> next = const [];
  final opened = <String>[];

  @override
  Future<List<PickedFile>> pick() async => next;

  @override
  Future<bool> open(String name, Uint8List bytes) async {
    opened.add(name);
    return true;
  }

  @override
  Future<void> clear() async {}
}

class SlowableStore extends SecureStore {
  Duration delay = Duration.zero;

  @override
  Future<void> load() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    await super.load();
  }
}

/// The whole app with a fake server and phone.
class TestPhone {
  TestPhone._(this.store);

  /// [signedIn] starts with a saved login, [saved] with saved answers.
  static Future<TestPhone> create({
    bool signedIn = false,
    bool hasProfile = true,
    Map<String, Object> settings = const {},
  }) async {
    SharedPreferences.setMockInitialValues(settings);
    FlutterSecureStorage.setMockInitialValues(
      signedIn ? {'access_token': 'access-1', 'refresh_token': 'refresh-1'} : {},
    );
    final phone = TestPhone._(await LocalStore.open());
    if (signedIn && hasProfile) {
      await phone.store.save(
        'student',
        fixture('login')['student'] as Map<String, dynamic>,
      );
    }
    return phone;
  }

  final LocalStore store;
  final secure = SlowableStore();
  final server = FakeServer();
  final location = FakeLocation();
  final reminders = FakeReminders();
  final files = FakeFiles();
  final links = StreamController<String>.broadcast();

  /// The time when the test data was saved.
  DateTime now = DateTime.parse(fixture('exams')['server_time'] as String).toLocal();

  late final Api api = Api(
    baseUrl: 'http://server.test',
    store: secure,
    dio: Dio()..httpClientAdapter = server,
  );

  List<Override> get overrides => [
    localStoreProvider.overrideWithValue(store),
    secureStoreProvider.overrideWithValue(secure),
    apiProvider.overrideWithValue(api),
    locationServiceProvider.overrideWithValue(location),
    permissionsProvider.overrideWithValue(FakePermissions()),
    reminderServiceProvider.overrideWithValue(reminders),
    fileServiceProvider.overrideWithValue(files),
    linkStreamProvider.overrideWithValue(links.stream),
    clockProvider.overrideWithValue(() => now),
  ];

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: const CollegeApp(),
      ),
    );
    // The splash: at most 0.5 seconds for the logos, then the change of page.
    for (var i = 0; i < 4; i++) {
      await settle(tester);
    }
  }
}

/// Skeletons never stop moving, so pumpAndSettle cannot be used while loading.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// Loads the bundled fonts, so that sizes are the same as on a phone.
Future<void> loadFonts() async {
  for (final (family, weights) in [
    ('Inter', ['Regular', 'SemiBold', 'Bold']),
    ('Cairo', ['Regular', 'SemiBold', 'Bold']),
  ]) {
    final loader = FontLoader(family);
    for (final weight in weights) {
      loader.addFont(
        File('assets/fonts/$family-$weight.ttf').readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  }
}

void useScreen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// Opens a screen the way a notification does.
Future<void> goTo(WidgetTester tester, String route) async {
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push(route));
  await settle(tester);
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pump();
  await tester.tap(find.text(text).last);
  await settle(tester);
}

Finder field(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(TextFormField),
);
