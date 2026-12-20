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

  double get width => total * 28.0 + (total - 1) * 4.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      container: true,
      label: 'Step ${page + 1} of $total',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          for (var i = 0; i < total; i++)
            Container(
              width: 28,
              height: 4,
              decoration: BoxDecoration(
                color: i <= page ? t.accent : t.surfaceRaised,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}
