import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/di/providers.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../data/attendance_repository.dart';
import '../domain/attendance.dart';
import 'scan_controller.dart';

class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(scanProvider);
    final controller = ref.read(scanProvider.notifier);

    ref.listen(scanProvider, (_, next) {
      if (next is ScanDone) {
        next.result.outcome.isGood ? HapticFeedback.mediumImpact() : HapticFeedback.vibrate();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.recordAttendance)),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: Motion.quick,
          child: switch (state) {
            ScanOpening() => const Center(child: CircularProgressIndicator()),
            ScanSending() => CenteredScroll(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: Gap.xl),
                  Text(l10n.recordingAttendance, style: context.text.titleMedium),
                ],
              ),
            ),
            ScanNeedsCamera(:final isBlocked) => CenteredScroll(
              child: MessageState(
                icon: Icons.photo_camera_outlined,
                title: l10n.cameraNeeded,
                message: isBlocked ? l10n.cameraBlocked : l10n.cameraWhy,
                action: isBlocked ? l10n.openSettings : l10n.allowCamera,
                onAction: isBlocked
                    ? ref.read(permissionsProvider).openSettings
                    : controller.scanAgain,
                secondary: isBlocked
                    ? AppButton(
                        label: l10n.retry,
                        kind: ButtonKind.text,
                        onPressed: controller.scanAgain,
                      )
                    : null,
              ),
            ),
            ScanReady(:final wrongCode) => _Scanner(
              key: const ValueKey('scanner'),
              onCode: controller.onCode,
              wrongCode: wrongCode,
            ),
            ScanDone(:final sessionId, :final result) => _Result(
              result: result,
              onRetry: () => controller.send(sessionId),
              onScan: controller.scanAgain,
            ),
          },
        ),
      ),
    );
  }
}

class _Scanner extends StatefulWidget {
  const _Scanner({super.key, required this.onCode, required this.wrongCode});

  final ValueChanged<String> onCode;
  final bool wrongCode;

  @override
  State<_Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<_Scanner> {
  final _camera = MobileScannerController(formats: const [BarcodeFormat.qrCode]);

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.all(Gap.lg),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Corner.sheet),
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _camera,
                  onDetect: (capture) {
                    final text = capture.barcodes.firstOrNull?.rawValue;
                    if (text != null) widget.onCode(text);
                  },
                  errorBuilder: (context, _) => CenteredScroll(
                    child: MessageState(
                      icon: Icons.no_photography_outlined,
                      tone: Tone.danger,
                      title: context.l10n.cameraFailed,
                    ),
                  ),
                ),
                const _Frame(),
              ],
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Gap.xl, 0, Gap.xl, Gap.lg),
        child: Column(
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                widget.wrongCode ? context.l10n.notAttendanceCode : context.l10n.pointAtCode,
                textAlign: TextAlign.center,
                style: context.text.titleSmall?.copyWith(
                  color: widget.wrongCode ? context.colors.error : null,
                ),
              ),
            ),
            AppButton(
              label: context.l10n.torch,
              icon: Icons.flashlight_on_outlined,
              kind: ButtonKind.text,
              isWide: false,
              onPressed: _camera.toggleTorch,
            ),
          ],
        ),
      ),
    ],
  );
}

/// Four corners that show where to hold the code.
class _Frame extends StatelessWidget {
  const _Frame();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Center(
      child: FractionallySizedBox(
        widthFactor: 0.7,
        child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: _FramePainter())),
      ),
    ),
  );
}

class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const length = 36.0;
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final (x, y, dx, dy) in [
      (0.0, 0.0, 1, 1),
      (size.width, 0.0, -1, 1),
      (0.0, size.height, 1, -1),
      (size.width, size.height, -1, -1),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(x + dx * length, y)
          ..lineTo(x + dx * Corner.message, y)
          ..quadraticBezierTo(x, y, x, y + dy * Corner.message)
          ..lineTo(x, y + dy * length),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => false;
}

class _Result extends ConsumerWidget {
  const _Result({required this.result, required this.onRetry, required this.onScan});

  final SubmitResult result;
  final VoidCallback onRetry;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final outcome = result.outcome;
    final needsSettings =
        outcome == SubmitOutcome.locationNeeded && result.location == LocationProblem.blocked;

    final (icon, tone, title, text) = switch (outcome) {
      SubmitOutcome.recorded => (
        Icons.check_circle_outline_rounded,
        Tone.success,
        l10n.attendanceRecorded,
        null,
      ),
      SubmitOutcome.alreadyRecorded => (
        Icons.task_alt_rounded,
        Tone.info,
        l10n.attendanceAlready,
        l10n.attendanceAlreadyText,
      ),
      SubmitOutcome.closed => (
        Icons.timer_off_outlined,
        Tone.danger,
        l10n.attendanceClosed,
        l10n.attendanceClosedText,
      ),
      SubmitOutcome.outsideCampus => (
        Icons.wrong_location_outlined,
        Tone.danger,
        l10n.outsideCampus,
        l10n.outsideCampusText,
      ),
      SubmitOutcome.locationNeeded => (
        Icons.location_off_outlined,
        Tone.warning,
        l10n.locationNeeded,
        switch (result.location) {
          LocationProblem.off => l10n.locationOff,
          LocationProblem.blocked => l10n.locationBlocked,
          LocationProblem.notFound || null => l10n.locationNotFound,
          LocationProblem.denied => l10n.locationDenied,
        },
      ),
      SubmitOutcome.wrongCode => (
        Icons.qr_code_2_rounded,
        Tone.danger,
        l10n.wrongCode,
        l10n.wrongCodeText,
      ),
      SubmitOutcome.offline => (
        Icons.wifi_off_rounded,
        Tone.warning,
        l10n.attendanceNotSent,
        l10n.errorOffline,
      ),
      SubmitOutcome.failed => (
        Icons.error_outline_rounded,
        Tone.danger,
        l10n.attendanceNotSent,
        result.problem == null ? null : context.fmt.problem(result.problem!),
      ),
    };

    final details = [
      ?result.courseName,
      if (outcome.isGood && result.at != null) context.fmt.dateTime(result.at!),
      ?text,
    ].join('\n');

    return CenteredScroll(
      child: MessageState(
        icon: icon,
        tone: tone,
        title: title,
        message: details.isEmpty ? null : details,
        action: outcome.canRetry
            ? l10n.retry
            : outcome.isGood
            ? l10n.done
            : l10n.scanAgain,
        onAction: outcome.canRetry
            ? onRetry
            : outcome.isGood
            ? () => Navigator.pop(context)
            : onScan,
        secondary: needsSettings
            ? AppButton(
                label: l10n.openSettings,
                kind: ButtonKind.text,
                onPressed: ref.read(permissionsProvider).openSettings,
              )
            : result.location == LocationProblem.off && outcome == SubmitOutcome.locationNeeded
            ? AppButton(
                label: l10n.turnOnLocation,
                kind: ButtonKind.text,
                onPressed: ref.read(locationServiceProvider).openLocationSettings,
              )
            : null,
      ),
    );
  }
}
