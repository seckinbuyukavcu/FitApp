import 'package:flutter/material.dart';

/// Label, "value / goal unit" and a progress bar, e.g. Protein 120 / 180 g.
class MacroBar extends StatelessWidget {
  const MacroBar({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
    this.unit = 'g',
    this.color,
  });

  final String label;
  final double value;
  final num goal;
  final String unit;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '${value.round()} / $goal $unit',
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: goal == 0 ? 0 : (value / goal).clamp(0.0, 1.0),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          color: color ?? colors.primary,
          backgroundColor: colors.surfaceContainerHighest,
        ),
      ],
    );
  }
}
