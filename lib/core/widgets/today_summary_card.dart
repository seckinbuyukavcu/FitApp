import 'package:flutter/material.dart';

import 'stat_ring.dart';

class TodaySummaryCard extends StatelessWidget {
  const TodaySummaryCard({
    super.key,
    required this.eatenKcal,
    required this.goalKcal,
    required this.burnedKcal,
    required this.steps,
  });

  final int eatenKcal;
  final int goalKcal;
  final int burnedKcal;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 110),
      child: Material(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              StatRing(
                progress: eatenKcal / goalKcal,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$eatenKcal',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '/ $goalKcal kcal',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  spacing: 10,
                  children: [
                    _StatRow(
                      icon: Icons.restaurant,
                      label: 'Eaten',
                      value: '$eatenKcal kcal',
                    ),
                    _StatRow(
                      icon: Icons.local_fire_department,
                      label: 'Burned',
                      value: '$burnedKcal kcal',
                    ),
                    _StatRow(
                      icon: Icons.directions_walk,
                      label: 'Steps',
                      value: '$steps',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: 8),
        // Expanded + ellipsis: on a narrow phone the label shrinks instead
        // of pushing the number off the card.
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
