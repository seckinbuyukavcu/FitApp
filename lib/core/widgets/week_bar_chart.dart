import 'dart:math';

import 'package:flutter/material.dart';

/// Simple bar chart for 7 days with an optional dashed goal line.
/// The last bar (today) is highlighted.
class WeekBarChart extends StatelessWidget {
  const WeekBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.goal,
    this.height = 170,
  });

  final List<double> values;
  final List<String> labels;
  final double? goal;
  final double height;

  static const _valueLabelSpace = 18.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final maxValue = max(values.fold<double>(0, max), goal ?? 0) * 1.15;
    final scale = maxValue == 0 ? 0.0 : 1 / maxValue;

    return Column(
      children: [
        SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, box) {
              final barArea = box.maxHeight - _valueLabelSpace;
              return Stack(
                children: [
                  if (goal != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: barArea * goal! * scale,
                      child: DashedLine(color: colors.onSurfaceVariant),
                    ),
                  Positioned.fill(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < values.length; i++)
                          Expanded(
                            child: _Bar(
                              value: values[i],
                              height: barArea * values[i] * scale,
                              color: i == values.length - 1
                                  ? colors.primary
                                  : colors.onSurfaceVariant.withValues(
                                      alpha: 0.3,
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        DayLabels(labels: labels),
      ],
    );
  }
}

/// Row of day names under a 7-day chart; the last one (today) is bold.
class DayLabels extends StatelessWidget {
  const DayLabels({super.key, required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Text(
              labels[i],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: i == labels.length - 1
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: i == labels.length - 1
                    ? colors.onSurface
                    : colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.height, required this.color});

  final double value;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (value > 0)
            // Background hides the goal line behind the number.
            ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainer,
              child: Text(
                '${value.round()}',
                style: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 4),
          Container(
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal dashed line, used for goal lines on charts.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        30,
        (i) => Expanded(
          child: Container(
            height: 1,
            color: i.isEven ? color.withValues(alpha: 0.6) : Colors.transparent,
          ),
        ),
      ),
    );
  }
}
