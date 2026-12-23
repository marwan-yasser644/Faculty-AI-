import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';

/// True when the splash can be drawn completely. The router leaves the splash
/// only after that. It never depends on the network.
final splashDoneProvider = StateProvider<bool>((ref) => false);

/// The same picture as the native splash: the logo card in the exact middle of
/// the blue. The login page starts from this same picture. There is no fixed wait. The name of the app appears only when the
/// saved login takes a moment to check.
class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView> with SingleTickerProviderStateMixin {
  late final _details = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  bool _isStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isStarted) return;
    _isStarted = true;
    unawaited(_prepare());
  }

  /// The native splash stays until the logos are ready, so the card is never
  /// shown empty. A slow phone does not wait long.
  Future<void> _prepare() async {
    WidgetsBinding.instance.deferFirstFrame();
    try {
      await Future.wait([
        precacheImage(LogoCard.university, context),
        precacheImage(LogoCard.faculty, context),
      ]).timeout(const Duration(milliseconds: 500), onTimeout: () => const []);
    } finally {
      WidgetsBinding.instance.allowFirstFrame();
    }
    // One frame of this page, so that the next page can continue from it.
    await SchedulerBinding.instance.endOfFrame;
    if (!mounted) return;
    unawaited(_details.forward().orCancel.catchError((_) {}));
    ref.read(splashDoneProvider.notifier).state = true;
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.splash,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const BrandBackground(),
            const Center(child: LogoCard()),
            LayoutBuilder(
              builder: (context, box) => Padding(
                padding: EdgeInsets.fromLTRB(
                  Gap.xl,
                  box.maxHeight / 2 + LogoCard.height / 2 + Gap.xl,
                  Gap.xl,
                  0,
                ),
                child: FadeTransition(
                  opacity: CurvedAnimation(parent: _details, curve: const Interval(0.5, 1)),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Text(
                          l10n.appName,
                          textAlign: TextAlign.center,
                          style: context.text.headlineSmall?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: Gap.xl),
                        const SizedBox.square(
                          dimension: Sizes.icon,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
