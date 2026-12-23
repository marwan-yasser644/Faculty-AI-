import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/loader.dart';
import 'skeleton.dart';
import 'states.dart';

/// Shows a [Loader]: loading, error, no internet, empty and data, with pull to
/// refresh. Every data screen uses it, so all of them behave the same.
class AsyncView<T> extends ConsumerWidget {
  const AsyncView({
    super.key,
    required this.provider,
    required this.builder,
    this.isEmpty,
    this.empty,
    this.skeleton = const SkeletonList(),
    this.onRefresh,
  });

  final LoaderProvider<T> provider;

  /// Returns a scrolling widget.
  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data)? isEmpty;
  final Widget? empty;
  final Widget skeleton;

  /// Extra work for pull to refresh, for screens with more than one loader.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(provider);
    final loader = ref.read(provider.notifier);

    Widget refreshable(Widget child) => RefreshIndicator(
      onRefresh: () => Future.wait([loader.refresh(), ?onRefresh?.call()]),
      child: child,
    );

    return value.when(
      loading: () => skeleton,
      error: (error, _) => refreshable(
        CenteredScroll(child: ErrorState(error, onRetry: loader.retry)),
      ),
      data: (loaded) {
        final problem = loaded.problem;
        return Column(
          children: [
            if (problem != null) SavedCopyBanner(updatedAt: loaded.updatedAt, problem: problem),
            Expanded(
              child: refreshable(
                empty != null && (isEmpty?.call(loaded.data) ?? false)
                    ? CenteredScroll(child: empty!)
                    : builder(context, loaded.data),
              ),
            ),
          ],
        );
      },
    );
  }
}
