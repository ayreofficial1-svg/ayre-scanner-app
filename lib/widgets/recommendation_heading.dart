import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../theme/app_theme.dart';

/// Let the information button take only its own tap target. This long,
/// single-word heading gets the rest of the row at every text scale.
class RecommendationHeading extends StatelessWidget {
  const RecommendationHeading({super.key, this.withInfo = false});

  final bool withInfo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: withInfo ? AppSpace.xxs : AppSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: FittedBox(
                alignment: AlignmentDirectional.centerStart,
                fit: BoxFit.scaleDown,
                child: Text(
                  'Recommendations',
                  maxLines: 1,
                  softWrap: false,
                  style: AppTypo.sectionTitle(context.tokens),
                ),
              ),
            ),
          ),
          if (withInfo)
            const ContextualLearning(
              LearnContext.recommendations,
              iconOnly: true,
            ),
        ],
      ),
    );
  }
}
