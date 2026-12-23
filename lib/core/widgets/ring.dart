import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A number inside a ring that shows how much of the whole it is.
class Ring extends StatelessWidget {
  const Ring({
    super.key,
    required this.value,
    required this.label,
    required this.color,
    this.size = 72,
    this.labelColor,
  });

  /// From 0 to 1.
  final double value;
  final String label;
  final Color color;
  final double size;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.square(
          dimension: size,
          child: CircularProgressIndicator(
            value: value.clamp(0, 1),
            strokeWidth: size / 11,
            strokeCap: StrokeCap.round,
            color: color,
            backgroundColor: color.withValues(alpha: 0.18),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(size / 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: (size > 80 ? context.text.headlineSmall : context.text.titleSmall)?.copyWith(
                color: labelColor,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
