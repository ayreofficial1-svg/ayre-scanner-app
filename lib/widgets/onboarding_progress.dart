import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class OnboardingProgress extends StatelessWidget {
  const OnboardingProgress({
    super.key,
    required this.page,
    required this.total,
  });

  final int page;
  final int total;

  double get width => 36.0 + (total - 1) * 20.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.expand;
    return Semantics(
      container: true,
      label: 'Step ${page + 1} of $total',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: duration,
              curve: AppMotion.easeInOut,
              width: i == page ? 36 : 14,
              height: 5,
              decoration: BoxDecoration(
                color: i == page
                    ? t.accent
                    : i < page
                    ? Color.lerp(t.surface, t.accentInk, .72)
                    : Color.lerp(t.hairline, t.fieldBorder, .56),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
        ],
      ),
    );
  }
}
