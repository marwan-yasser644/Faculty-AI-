import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/providers.dart';
import 'core/storage/local_store.dart';
import 'features/notifications/presentation/push_setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.apiBaseUrl == null) {
    runApp(const MissingAddressApp());
    return;
  }

  final store = await LocalStore.open();
  final firebase = startFirebase(); // Not awaited: it must not delay the start.

  runApp(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        firebaseReadyProvider.overrideWith((ref) => firebase),
      ],
      child: const CollegeApp(),
    ),
  );
}
