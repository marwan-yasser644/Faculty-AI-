import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/failure.dart';
import '../data/auth_repository.dart';
import '../domain/student.dart';

sealed class AuthState {
  const AuthState();
}

/// The saved login is being checked. The native splash is still visible.
class AuthChecking extends AuthState {
  const AuthChecking();
}

/// The check failed and there is no saved data to show.
class AuthCheckFailed extends AuthState {
  const AuthCheckFailed(this.failure, {this.isRetrying = false});
  final Failure failure;
  final bool isRetrying;
}

class SignedOut extends AuthState {
  const SignedOut({this.sessionEnded = false});

  /// True when the server ended the login, so the screen can say why.
  final bool sessionEnded;
}

class SignedIn extends AuthState {
  const SignedIn(this.student);
  final Student student;
}

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(
    ref.watch(apiProvider),
    ref.watch(secureStoreProvider),
    ref.watch(localStoreProvider),
  ),
);

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository, {required this._onSignedOut})
    : super(const AuthChecking());

  final AuthRepository _repository;
  final Future<void> Function() _onSignedOut;

  /// Decides the first screen. It always ends: with saved data it does not wait
  /// for the network at all, and without it there is a time limit.
  Future<void> start() async {
    final before = state;
    if (before is AuthCheckFailed) state = AuthCheckFailed(before.failure, isRetrying: true);
    try {
      final loading = _repository.loadLogin();
      try {
        await loading.timeout(const Duration(seconds: 8));
      } on TimeoutException {
        // Only the phone is slow. Say so, and go on when it is ready.
        state = const AuthCheckFailed(Failure(FailureKind.slowPhone));
      }
      if (!await loading) {
        state = const SignedOut();
        return;
      }
      final saved = _repository.savedStudent();
      if (saved != null) {
        state = SignedIn(saved);
        unawaited(refreshProfile());
        return;
      }
      state = SignedIn(await _repository.profile().timeout(const Duration(seconds: 12)));
    } on Failure catch (failure) {
      state = failure.kind == FailureKind.session
          ? const SignedOut(sessionEnded: true)
          : AuthCheckFailed(failure);
    } catch (_) {
      state = const AuthCheckFailed(Failure(FailureKind.offline));
    }
  }

  Future<void> refreshProfile() async {
    try {
      final student = await _repository.profile();
      if (state is SignedIn) state = SignedIn(student);
    } on Failure {
      // The saved profile stays. An ended session arrives as its own event.
    }
  }

  /// Returns the problem, or null when the student is logged in.
  Future<Failure?> login(String code, String password) async {
    try {
      state = SignedIn(await _repository.login(code, password));
      return null;
    } on Failure catch (failure) {
      return failure;
    }
  }

  Future<Failure?> changePassword(String current, String next) async {
    try {
      await _repository.changePassword(current, next);
      final saved = _repository.savedStudent();
      if (saved != null) state = SignedIn(saved);
      return null;
    } on Failure catch (failure) {
      return failure;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    await _onSignedOut();
    state = const SignedOut();
  }

  Future<void> sessionEnded() async {
    if (state is SignedOut) return;
    await _repository.forget();
    await _onSignedOut();
    state = const SignedOut(sessionEnded: true);
  }
}

final authProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final controller = AuthController(
    ref.watch(authRepositoryProvider),
    onSignedOut: () => Future.wait([
      ref.read(reminderServiceProvider).replaceAll(const [], channelName: ''),
      ref.read(fileServiceProvider).clear(),
    ]),
  );
  final events = ref.watch(apiProvider).onSessionExpired.listen((_) => controller.sessionEnded());
  ref.onDispose(events.cancel);
  return controller;
});
