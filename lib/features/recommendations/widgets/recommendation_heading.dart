import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Put the guide next to the heading if the current text size allows it.
class RecommendationHeading extends StatelessWidget {
  const RecommendationHeading({super.key, this.guide = false});

  final bool guide;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.s8),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpace.s8,
      children: [
        Semantics(
          header: true,
          // At large accessibility sizes keep the final letter with the word.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'Recommendations',
              style: AppTypo.sectionTitle(context.tokens)
                  .copyWith(fontSize: 19),
            ),
          ),
        ),
        if (guide) const CardLessonLink.recommendation(compact: true),
      ],
    ),
  );
}
