import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// The lesson link is rendered once by the section that owns this heading.
class RecommendationHeading extends StatelessWidget {
  const RecommendationHeading({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.s8),
    child: Semantics(
      header: true,
      // At large accessibility sizes keep the final letter with the word.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          'Recommendations',
          style: AppTypo.sectionTitle(context.tokens).copyWith(fontSize: 19),
        ),
      ),
    ),
  );
}
