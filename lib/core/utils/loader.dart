import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/providers.dart';
import '../error/failure.dart';
import '../network/api.dart';
import '../storage/local_store.dart';
import 'json.dart';

/// Data for a screen. [problem] is set when a refresh failed and the screen
/// still shows the copy from [updatedAt].
class Loaded<T> {
  const Loaded(this.data, {required this.updatedAt, this.problem});

  final T data;
  final DateTime updatedAt;
  final Failure? problem;
}

typedef LoaderProvider<T> =
    AutoDisposeStateNotifierProvider<Loader<T>, AsyncValue<Loaded<T>>>;

/// Loads one server answer.
///
/// With [saveAs], the last saved copy is shown at once and then refreshed, so
/// the screen also opens without internet.
class Loader<T> extends StateNotifier<AsyncValue<Loaded<T>>> {
  Loader(this._api, this._store, this._path, this._parse, {
    this.query,
    this.saveAs,
    this._now = DateTime.now,
  })
    : super(const AsyncLoading()) {
    // A page left behind with old data must not say "offline" for ever.
    _restored = _api.onRestored.listen((_) {
      final failure = state.hasError ? state.error : state.valueOrNull?.problem;
      if (failure is Failure && failure.isOffline) unawaited(retry());
    });
    _open();
  }

  static LoaderProvider<T> provider<T>(
    String path,
    T Function(Json) parse, {
    String? saveAs,
  }) => StateNotifierProvider.autoDispose<Loader<T>, AsyncValue<Loaded<T>>>(
    (ref) => Loader(
      ref.watch(apiProvider),
      ref.watch(localStoreProvider),
      path,
      parse,
      saveAs: saveAs,
      now: ref.watch(clockProvider),
    ),
  );

  final Api _api;
  final LocalStore _store;
  final String _path;
  final T Function(Json) _parse;
  final Map<String, dynamic>? query;
  final String? saveAs;
  final DateTime Function() _now;

  late final StreamSubscription<void> _restored;

  @override
  void dispose() {
    unawaited(_restored.cancel());
    super.dispose();
  }

  void _open() {
    final saved = saveAs == null ? null : _store.saved(saveAs!);
    if (saved != null) {
      try {
        state = AsyncData(Loaded(_parse(saved.data), updatedAt: saved.savedAt));
      } catch (_) {
        // An old format. The fresh answer replaces it.
      }
    }
    unawaited(refresh());
  }

  Future<void> refresh() async {
    try {
      final json = await _api.get(_path, query: query);
      final data = _parse(json);
      if (saveAs != null && mounted) await _store.save(saveAs!, json, at: _now());
      if (mounted) state = AsyncData(Loaded(data, updatedAt: _now()));
    } catch (error, stack) {
      if (!mounted) return;
      final failure = error is Failure ? error : const Failure(FailureKind.server);
      final shown = state.valueOrNull;
      state = shown == null
          ? AsyncError(failure, stack)
          : AsyncData(Loaded(shown.data, updatedAt: shown.updatedAt, problem: failure));
    }
  }

  /// Shows the loading state again, after an error.
  Future<void> retry() {
    if (state.hasError) state = const AsyncLoading();
    return refresh();
  }
}
