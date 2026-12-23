import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Grey blocks in the shape of the coming content.
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.heights = const [120, 88, 88, 88], this.isInside = false});

  final List<double> heights;

  /// Inside another scrolling page, which has its own spacing.
  final bool isInside;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // People who turned animations off get still blocks.
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _pulse,
    child: ListView(
      padding: widget.isInside ? EdgeInsets.zero : Gap.page,
      shrinkWrap: widget.isInside,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final height in widget.heights)
          Container(
            height: height,
            margin: const EdgeInsets.only(bottom: Gap.md),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(Corner.card),
            ),
          ),
      ],
    ),
  );
}
