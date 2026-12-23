import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../network/api.dart';
import '../services/device_permissions.dart';
import '../services/file_service.dart';
import '../services/location_service.dart';
import '../services/reminder_service.dart';
import '../storage/local_store.dart';
import '../storage/secure_store.dart';

/// Opened in main() before the first screen.
final localStoreProvider = Provider<LocalStore>(
  (ref) => throw UnimplementedError('Override localStoreProvider in main()'),
);

final secureStoreProvider = Provider((ref) => SecureStore());

final apiProvider = Provider(
  (ref) => Api(baseUrl: AppConfig.apiBaseUrl!, store: ref.watch(secureStoreProvider)),
);

final permissionsProvider = Provider((ref) => DevicePermissions());
final locationServiceProvider = Provider((ref) => LocationService());
final fileServiceProvider = Provider((ref) => FileService());
final reminderServiceProvider = Provider<ReminderService>((ref) => LocalReminderService());

/// Whether Firebase is configured in this build. Replaced in main().
final firebaseReadyProvider = Provider<Future<bool>>((ref) async => false);

/// The clock. Tests replace it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
