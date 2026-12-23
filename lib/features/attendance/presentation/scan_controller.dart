import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/links/attendance_link.dart';
import '../../../core/links/link_listener.dart';
import '../../../core/services/device_permissions.dart';
import '../data/attendance_repository.dart';

sealed class ScanState {
  const ScanState();
}

class ScanOpening extends ScanState {
  const ScanOpening();
}

class ScanNeedsCamera extends ScanState {
  const ScanNeedsCamera({required this.isBlocked});
  final bool isBlocked;
}

class ScanReady extends ScanState {
  const ScanReady({this.wrongCode = false});

  /// The last QR was not an attendance QR. The camera keeps looking.
  final bool wrongCode;
}

class ScanSending extends ScanState {
  const ScanSending();
}

class ScanDone extends ScanState {
  const ScanDone(this.sessionId, this.result);
  final String sessionId;
  final SubmitResult result;
}

final attendanceRepositoryProvider = Provider(
  (ref) => AttendanceRepository(
    ref.watch(apiProvider),
    ref.watch(locationServiceProvider),
    ref.watch(secureStoreProvider),
  ),
);

/// One flow for both ways: the scanner in the app and a link from outside.
class ScanController extends AutoDisposeNotifier<ScanState> {
  bool _isAlive = true;

  @override
  ScanState build() {
    ref.onDispose(() => _isAlive = false);
    // A link can also arrive while this screen is open.
    ref.listen(pendingAttendanceProvider, (_, next) {
      if (next != null) Future.microtask(_takePending);
    });
    Future.microtask(() async {
      if (_isAlive && !_takePending()) await openCamera();
    });
    return const ScanOpening();
  }

  /// Takes the link out of the waiting place, so it is sent only once.
  bool _takePending() {
    if (!_isAlive) return false;
    final waiting = ref.read(pendingAttendanceProvider);
    if (waiting == null) return false;
    ref.read(pendingAttendanceProvider.notifier).state = null;
    send(waiting);
    return true;
  }

  Future<void> openCamera() async {
    final access = await ref.read(permissionsProvider).camera();
    if (!_isAlive || state is ScanSending || state is ScanDone) return;
    state = access == Access.granted
        ? const ScanReady()
        : ScanNeedsCamera(isBlocked: access == Access.blocked);
  }

  Future<void> scanAgain() {
    state = const ScanOpening();
    return openCamera();
  }

  void onCode(String text) {
    if (state is! ScanReady) return;
    final session = attendanceSessionFrom(text);
    if (session == null) {
      state = const ScanReady(wrongCode: true);
    } else {
      send(session);
    }
  }

  Future<void> send(String sessionId) async {
    if (state is ScanSending) return;
    state = const ScanSending();
    final result = await ref.read(attendanceRepositoryProvider).submit(sessionId);
    if (_isAlive) state = ScanDone(sessionId, result);
  }
}

final scanProvider = AutoDisposeNotifierProvider<ScanController, ScanState>(ScanController.new);
