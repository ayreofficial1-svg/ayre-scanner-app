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
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: i == page ? 1 : 0),
              duration: duration,
              curve: AppMotion.easeInOut,
              builder: (context, selection, _) {
                final inactive = i < page
                    ? Color.lerp(t.surface, t.accentInk, .72)
                    : Color.lerp(t.hairline, t.fieldBorder, .56);
                return Container(
                  width: 14 + 22 * selection,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Color.lerp(inactive, t.progress, selection),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
