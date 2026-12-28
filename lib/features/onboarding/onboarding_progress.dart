import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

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
    // Each coach card is keyed by chapter and enters as a unit. Its markers
    // already appear at the right step, so they need no individual tickers.
    final complete = Color.lerp(t.surface, t.accentInk, .72);
    final upcoming = Color.lerp(t.hairline, t.fieldBorder, .56);
    return Semantics(
      container: true,
      label: 'Step ${page + 1} of $total',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          for (var i = 0; i < total; i++)
            Container(
              width: i == page ? 36 : 14,
              height: 5,
              decoration: BoxDecoration(
                color: i == page ? t.progress : (i < page ? complete : upcoming),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
        ],
      ),
    );
  }
}
