import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Deep blue to the main blue, with faint circuit lines from the emblem of the
/// faculty. Behind the splash and the headers of login and Home.
class BrandBackground extends StatelessWidget {
  const BrandBackground({super.key, this.radius = 0});

  /// The bottom corners.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isLight ? AppColors.header : AppColors.darkHeader,
          ),
        ),
        child: const CustomPaint(painter: _CircuitPainter(), size: Size.infinite),
      ),
    );
  }
}

/// Lines that run in from the side, bend once and end in a dot.
class _CircuitPainter extends CustomPainter {
  const _CircuitPainter();

  /// Start height, first bend, height after the bend, end. In dp.
  static const _lines = [
    (28.0, 72.0, 56.0, 148.0),
    (60.0, 48.0, 84.0, 96.0),
    (112.0, 88.0, 112.0, 128.0),
    (164.0, 40.0, 140.0, 84.0),
    (196.0, 80.0, 172.0, 136.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.08);

    void side() {
      for (final (from, bend, to, end) in _lines) {
        final path = Path()
          ..moveTo(0, from)
          ..lineTo(bend, from)
          ..lineTo(bend + (to - from).abs(), to)
          ..lineTo(end - 4, to);
        canvas
          ..drawPath(path, line)
          ..drawCircle(Offset(end, to), 4, dot);
      }
    }

    side();
    // The other side is the same, turned around and a little lower.
    canvas
      ..save()
      ..translate(size.width, 40)
      ..scale(-1, 1);
    side();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CircuitPainter old) => false;
}

/// Both official logos in one white card, equally high. The native splash
/// shows the same card (tool/make_brand_images.py), so sizes must match.
class LogoCard extends StatelessWidget {
  const LogoCard({super.key});

  static const university = AssetImage('assets/logos/university_logo.png');
  static const faculty = AssetImage('assets/logos/faculty_logo.png');

  static const _logoHeight = 60.0;
  static const height = _logoHeight + 2 * 14;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8)),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // Always in the same order, like the picture of the native splash.
        textDirection: TextDirection.ltr,
        children: [
          Image(
            image: university,
            height: _logoHeight,
            semanticLabel: context.l10n.universityName,
          ),
          Container(
            width: 1,
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: const Color(0xFFDCE2EC),
          ),
          Image(
            image: faculty,
            height: _logoHeight,
            semanticLabel: context.l10n.facultyName,
          ),
        ],
      ),
    ),
  );
}

/// The most important card of a page, in the blue of the header. Text on it is
/// white in both themes.
class BrandCard extends StatelessWidget {
  const BrandCard({super.key, required this.child});

  final Widget child;

  static const muted = Color(0xD9FFFFFF);

  @override
  Widget build(BuildContext context) => Card(
    child: Stack(
      children: [
        const Positioned.fill(child: BrandBackground()),
        SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(Gap.xl),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: child,
            ),
          ),
        ),
      ],
    ),
  );
}
