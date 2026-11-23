import 'package:flutter/material.dart';

/// Circular goal ring with any widget in its center.
class StatRing extends StatelessWidget {
  const StatRing({
    super.key,
    required this.progress,
    required this.child,
    this.size = 96,
    this.strokeWidth = 9,
    this.color,
  });

  /// 0 = empty, 1 = full. Values above 1 show a full ring.
  final double progress;
  final Widget child;
  final double size;
  final double strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            strokeWidth: strokeWidth,
            strokeCap: StrokeCap.round,
            color: color ?? colors.primary,
            backgroundColor: colors.surfaceContainerHighest,
          ),
        ),
        child,
      ],
    );
  }
}
