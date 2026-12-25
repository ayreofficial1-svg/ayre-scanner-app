import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../learning/learning_repository.dart';
import '../onboarding/onboarding_sample_data.dart';
import '../theme/app_theme.dart';
import 'ayre_icons.dart';
import 'figure.dart';
import 'pressable_scale.dart';
import 'recommendation_style.dart';
import 'responsive.dart';

/// A compact view of the same fictional pick used in the interactive lesson.
/// Never accept a live Signal or look one up from the device.
class RecommendationPreview extends StatelessWidget {
  const RecommendationPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = RecommendationRangeStyle(
      t,
      highContrast: MediaQuery.highContrastOf(context),
    );
    const sample = OnboardingSamples.recommendation;
    final levels = [
      (label: 'Entry', amount: sample.entry, ink: t.textPrimary),
      (label: 'Target', amount: sample.exitPrice, ink: t.positiveText),
      (label: 'Stop loss', amount: sample.stop, ink: t.negativeText),
    ];
    final lesson = LearningScope.maybeOf(context)
        ?.find(LearnContext.recommendations.key);
    void openExample() {
      if (lesson == null) {
        showLearnGuide(context, LearnContext.recommendations);
      } else {
        openLearnLesson(context, lesson, lab: lesson.hasLab);
      }
    }

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: [
        'Fictional example',
        for (final level in levels) '${level.label} ${_price(level.amount)}',
        'How it works',
      ].join('. '),
      onTap: openExample,
      child: PressableScale(
        onTap: openExample,
        shape: AppShape.field,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: style.entryGradient,
            borderRadius: AppShape.field,
            border: Border.all(color: style.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.s13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.xxs,
                  children: [
                    AyreText('Fictional example', style: AppTypo.bodyStrong(t)),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: AyreText(
                            'How it works',
                            style: AppTypo.fieldLabel(
                              t,
                              color: t.link,
                            ).copyWith(decoration: TextDecoration.underline),
                          ),
                        ),
                        const SizedBox(width: AppSpace.xxs),
                        AyreIcon(AyreGlyph.forward, size: 14, color: t.link),
                      ],
                    ),
                  ],
                ),
                Divider(
                  height: AppSpace.md,
                  thickness: 1,
                  color: t.accentInk.withValues(alpha: .14),
                ),
                _PreviewLevels(levels: levels, labelColor: style.entryCaption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _price(num? value) => value == null
    ? 'Unavailable'
    : '₹${formatPrice(value, decimals: value % 1 == 0 ? 0 : 2)}';

typedef _Level = ({String label, num? amount, Color ink});

class _PreviewLevels extends StatelessWidget {
  const _PreviewLevels({required this.levels, required this.labelColor});

  final List<_Level> levels;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final caption = AppTypo.fieldLabel(t, color: labelColor);
    final value = AppTypo.levelPrice(t);
    Widget label(_Level level) => AyreText(level.label, style: caption);
    Widget price(_Level level) =>
        AyreText(_price(level.amount), style: value.copyWith(color: level.ink));

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth / levels.length - AppSpace.s8;
        final stack = levels.any(
          (level) =>
              singleLineTextWidth(context, level.label, caption) > width ||
              singleLineTextWidth(context, _price(level.amount), value) > width,
        );
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.s8,
            children: [
              for (final level in levels)
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.s8,
                  children: [label(level), price(level)],
                ),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            children: [
              for (final level in levels) ...[
                if (level != levels.first)
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: t.accentInk.withValues(alpha: .16),
                  ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      label(level),
                      const SizedBox(height: AppSpace.xxs),
                      price(level),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
