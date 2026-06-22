import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Static gradient background — no continuous animation to keep scrolling smooth.
class AnimatedBackground extends StatelessWidget {
  const AnimatedBackground({super.key, required this.isDark, required this.child});

  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.topLeft,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      AppColors.darkBgTop,
                      AppColors.darkBgMid,
                      AppColors.darkBgBottom,
                    ]
                  : const [
                      AppColors.lightBgTop,
                      AppColors.lightBgMid,
                      AppColors.lightBgBottom,
                    ],
            ),
          ),
        ),
        if (isDark) ...[
          Positioned(
            top: -60,
            right: -40,
            child: _GlowOrb(
              color: AppColors.accent.withValues(alpha: 0.14),
              size: 200,
            ),
          ),
          Positioned(
            bottom: 80,
            left: -30,
            child: _GlowOrb(
              color: AppColors.secondaryAccent.withValues(alpha: 0.08),
              size: 160,
            ),
          ),
        ] else
          Positioned(
            top: 48,
            right: -16,
            child: _GlowOrb(
              color: AppColors.accent.withValues(alpha: 0.08),
              size: 180,
            ),
          ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0),
            ],
            stops: const [0.2, 1],
          ),
        ),
      ),
    );
  }
}
