import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'attendance_link.dart';

/// The attendance session opened from a link and not handled yet. It waits
/// here while the student logs in or changes the password.
final pendingAttendanceProvider = StateProvider<String?>((ref) => null);

/// Links from the phone. Tests replace it.
final linkStreamProvider = Provider<Stream<String>>((ref) => AppLinks().stringLinkStream);

/// Listens for links while the app is closed, in the background or open.
final linkListenerProvider = Provider<void>((ref) {
  String? last;
  DateTime lastAt = DateTime(0);

  void open(String link) {
    final session = attendanceSessionFrom(link);
    if (session == null) return;
    // Some phones send the same link twice for one scan.
    final now = DateTime.now();
    if (session == last && now.difference(lastAt) < const Duration(seconds: 5)) return;
    last = session;
    lastAt = now;
    ref.read(pendingAttendanceProvider.notifier).state = session;
  }

  final subscription = ref.watch(linkStreamProvider).listen(open, onError: (_) {});
  ref.onDispose(subscription.cancel);
});
