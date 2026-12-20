import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The lesson link is rendered once by the section that owns this heading.
class RecommendationHeading extends StatelessWidget {
  const RecommendationHeading({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.sm),
    child: Semantics(
      header: true,
      child: Text(
        'Recommendations',
        style: AppTypo.sectionTitle(context.tokens),
      ),
    ),
  );
}
