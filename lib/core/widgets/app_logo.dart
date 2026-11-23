import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Logo badge (gradient square with a runner icon) + "FitApp" wordmark.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});

  /// Size of the badge; the wordmark scales with it.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.3),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.lime, AppColors.mint],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.lime.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.directions_run_rounded,
            size: size * 0.62,
            color: colors.onPrimary,
          ),
        ),
        SizedBox(width: size * 0.3),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Fit',
                style: TextStyle(color: colors.onSurface),
              ),
              TextSpan(
                text: 'App',
                style: TextStyle(color: colors.primary),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: size * 0.62,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1,
          ),
        ),
      ],
    );
  }
}
