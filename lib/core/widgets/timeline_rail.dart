import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The line at the side of a timeline, with one dot. It fills the height of
/// its row, so the row needs an [IntrinsicHeight] and stretched children.
class TimelineRail extends StatelessWidget {
  const TimelineRail({
    super.key,
    required this.color,
    required this.isFirst,
    required this.isLast,
    this.isFilled = false,
    this.dotAt = 26,
  });

  final Color color;
  final bool isFirst;
  final bool isLast;
  final bool isFilled;

  /// The middle of the dot, from the top.
  final double dotAt;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: Gap.lg,
    child: CustomPaint(
      painter: _RailPainter(
        line: Theme.of(context).dividerTheme.color!,
        dot: color,
        isFilled: isFilled,
        isFirst: isFirst,
        isLast: isLast,
        y: dotAt,
      ),
    ),
  );
}

class _RailPainter extends CustomPainter {
  const _RailPainter({
    required this.line,
    required this.dot,
    required this.isFilled,
    required this.isFirst,
    required this.isLast,
    required this.y,
  });

  final Color line;
  final Color dot;
  final bool isFilled;
  final bool isFirst;
  final bool isLast;
  final double y;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 2;
    if (!isFirst) canvas.drawLine(Offset(x, 0), Offset(x, y - 8), stroke);
    if (!isLast) canvas.drawLine(Offset(x, y + 8), Offset(x, size.height), stroke);
    canvas.drawCircle(
      Offset(x, y),
      5,
      Paint()
        ..color = dot
        ..strokeWidth = 2
        ..style = isFilled ? PaintingStyle.fill : PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      line != old.line ||
      dot != old.dot ||
      isFilled != old.isFilled ||
      isFirst != old.isFirst ||
      isLast != old.isLast ||
      y != old.y;
}
