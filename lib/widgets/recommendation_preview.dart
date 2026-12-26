import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../learning/learning_repository.dart';
import '../onboarding/onboarding_sample_data.dart';
import '../theme/app_theme.dart';
import 'ayre_icons.dart';
import 'pressable_scale.dart';
import 'recommendation_levels.dart';
import 'recommendation_style.dart';
import 'responsive.dart';

/// A compact, tappable excerpt from the fictional pick used in Learn.
/// Only public sample data belongs here, even if the store is offline.
class RecommendationPreview extends StatelessWidget {
  const RecommendationPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bands = RecommendationRangeStyle(
      t,
      highContrast: MediaQuery.highContrastOf(context),
    );
    const sample = OnboardingSamples.recommendation;
    final entry = recommendationPrice(sample.entry!);
    final target = recommendationPrice(sample.exitPrice!);
    final stop = recommendationPrice(sample.stop!);
    final lesson = LearningScope.maybeOf(context)
        ?.find(LearnContext.recommendations.key);

    void openExample() {
      if (lesson == null) {
        showLearnGuide(context, LearnContext.recommendations);
      } else {
        openLearnLesson(context, lesson, lab: lesson.hasLab);
      }
    }

    // Line up all three amounts. At larger sizes the label and amount
    // wrap together inside their own band, without shrinking the text.
    final caption = AppTypo.bodyStrong(t);
    final price = AppTypo.levelPrice(t).copyWith(height: 1.2);
    final width = AppSpace.s26 +
        singleLineTextWidth(context, 'Stop loss', caption) +
        AppSpace.lg +
        [entry, target, stop]
            .map((s) => singleLineTextWidth(context, s, price))
            .reduce((a, b) => a > b ? a : b);

    Widget level(
      AyreGlyph icon,
      String label,
      String amount,
      Color labelInk,
      Color priceInk,
    ) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
      child: Center(
        child: SizedBox(
          width: width,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.s8,
            runSpacing: AppSpace.xxs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AyreIcon(icon, size: 18, color: priceInk),
                  const SizedBox(width: AppSpace.s8),
                  Flexible(
                    child: Text(label, style: caption.copyWith(color: labelInk)),
                  ),
                ],
              ),
              AyreText(
                amount,
                style: price.copyWith(color: priceInk),
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: 'Fictional example. Entry $entry. Target $target. '
          'Stop loss $stop. How it works.',
      onTap: openExample,
      child: PressableScale(
        onTap: openExample,
        shape: AppShape.field,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.s8,
              runSpacing: AppSpace.xxs,
              children: [
                Text(
                  'Fictional example',
                  style: AppTypo.fieldLabel(t, color: t.highlightText),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'How it works',
                        style: AppTypo.fieldLabel(t, color: t.link)
                            .copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                    const SizedBox(width: AppSpace.xxs),
                    AyreIcon(AyreGlyph.forward, size: 14, color: t.link),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: bands.targetFill,
                borderRadius: AppShape.field,
              ),
              foregroundDecoration: BoxDecoration(
                border: Border.all(color: bands.border),
                borderRadius: AppShape.field,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(gradient: bands.entryGradient),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpace.sm),
                        level(AyreGlyph.entry, 'Entry', entry,
                            bands.entryCaption, t.accentInk),
                        RecommendationDivider(bands: bands),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  level(AyreGlyph.target, 'Target', target,
                      bands.targetCaption, t.mast.ink),
                  const SizedBox(height: AppSpace.sm),
                  Divider(height: 1, thickness: 1, color: bands.stopDivider),
                  ColoredBox(
                    color: bands.stopFill,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                      child: level(AyreGlyph.shield, 'Stop loss', stop,
                          t.mast.ink, bands.stopInk),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
