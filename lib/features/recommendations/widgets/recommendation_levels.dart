import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;

import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_scroll.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'recommendation_gauge.dart';
import 'recommendation_style.dart';

/// A quoted midpoint can carry half-paise precision. Don't round a published
/// input to the display precision used for calculated amounts.
String recommendationPrice(num value, {int minimumDecimals = 0}) {
  final raw = value.toString();
  if (raw.contains('e') || raw.length > 21) return '₹$raw';
  final point = raw.indexOf('.');
  final places = point < 0 || value % 1 == 0 ? 0 : raw.length - point - 1;
  final decimals = math.max(minimumDecimals, places == 1 ? 2 : places);
  return '₹${formatPrice(value, decimals: decimals)}';
}

typedef RecommendationPrices = ({num entry, num target, num stop});

/// Round only the displayed levels. The risk panel uses the original quotes.
String recommendationLevelPrice(num value) =>
    value < 0.5 ? '<₹1' : '₹${formatPrice(value, decimals: 0)}';

/// The live pick and the fictional Home example share these three rows.
class RecommendationLevels extends StatelessWidget {
  const RecommendationLevels({super.key, required this.signal});

  final Signal signal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    // Show the published bounds even when the dial uses a single price.
    SignalPriceRange? quote(SignalPriceRange? bounds, num? price) {
      if (bounds != null &&
          bounds.low.isFinite &&
          bounds.high.isFinite &&
          bounds.low > 0 &&
          bounds.high >= bounds.low) {
        return bounds;
      }
      if (price == null || !price.isFinite || price <= 0) return null;
      return (low: price, high: price);
    }

    final entry = quote(signal.entryRange, signal.entry);
    final target = quote(signal.exitRange, signal.exitPrice);
    final stop = quote(null, signal.stop);
    ({String label, AyreGlyph icon, String value, bool isRange}) levelData(
      String label,
      AyreGlyph icon,
      SignalPriceRange? q,
    ) {
      final low = q == null ? 'Unavailable' : recommendationLevelPrice(q.low);
      final high = q == null ? null : recommendationLevelPrice(q.high);
      final isRange = high != null && high != low;
      return (
        label: label,
        icon: icon,
        value: isRange ? '$low – $high' : low,
        isRange: isRange,
      );
    }

    final rows = [
      levelData('Entry', AyreGlyph.entry, entry),
      levelData('Target', AyreGlyph.target, target),
      levelData('Stop loss', AyreGlyph.shield, stop),
    ];
    final minHeight = RecommendationStyle.levelHeight(context);

    return ClipRRect(
      borderRadius: RecommendationStyle.rowsRadius,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Size to the inside of this card, also used in the Plans sheet.
          final width = constraints.maxWidth;
          final (inset, iconSize, iconGap, priceSize) = switch (width) {
            < 284 => (10.0, 16.0, 5.0, 16.0),
            < 304 => (AppSpace.sm, 18.0, 6.0, 16.0),
            < 360 => (AppSpace.sm, 18.0, 6.0, 17.0),
            _ => (AppSpace.md, 20.0, AppSpace.s8, 18.0),
          };
          final labelStyle = width >= 360
              ? AppTypo.rowLabel(t)
              : AppTypo.bodyStrong(t);
          final priceStyle = AppTypo.levelPrice(t).copyWith(
            fontSize: priceSize,
            height: 1.25,
            letterSpacing: -.3,
          );

          final contentWidth = width - 2 * inset;
          final room = contentWidth - iconSize - iconGap - AppSpace.s8;
          final labels = [
            for (final row in rows)
              singleLineTextWidth(context, row.label, labelStyle),
          ];
          List<double> measurePrices(TextStyle style) => [
            for (final row in rows)
              singleLineTextWidth(context, row.value, style),
          ];

          // Keep all three prices at the requested size when text is enlarged.
          final enlarged = MediaQuery.textScalerOf(context).scale(14) >= 14.75;
          var valueStyle = priceStyle;
          var prices = measurePrices(valueStyle);
          bool fits(int i) => labels[i] + prices[i] <= room;
          if (!enlarged && rows.asMap().keys.any((i) => !fits(i))) {
            valueStyle = priceStyle.copyWith(fontSize: priceSize - 1);
            prices = measurePrices(valueStyle);
          }

          // Pair the range layouts. A long target needn't move a single
          // stop price to a separate line.
          final stackRanges = rows.asMap().keys.any(
            (i) => rows[i].isRange && !fits(i),
          );

          Widget level(int i) {
            final (:icon, :label, :value, :isRange) = rows[i];
            var display = value;
            var amountWidth = prices[i];
            var stacked = !fits(i) || (stackRanges && isRange);
            if (isRange && (amountWidth > contentWidth || (enlarged && stacked))) {
              // Keep each endpoint whole. Use two lines beside the label
              // before moving the label above the range.
              final split = value.replaceFirst(' – ', '\nto ');
              final splitWidth = measureText(context, split, valueStyle).width;
              final beside = labels[i] + splitWidth <= room;
              if (beside || amountWidth > contentWidth) {
                display = split;
                amountWidth = splitWidth;
                stacked = !beside;
              }
            }
            final highlighted = icon == AyreGlyph.target;
            final ink = highlighted ? t.mast.ink : t.textPrimary;
            final heading = Row(
              children: [
                AyreIcon(icon, size: iconSize, color: ink),
                SizedBox(width: iconGap),
                Expanded(
                  child: AyreText(label, style: labelStyle.copyWith(color: ink)),
                ),
              ],
            );
            final amountText = AyreText(
              display,
              style: valueStyle.copyWith(
                color: icon == AyreGlyph.shield && stop != null
                    ? t.negativeText
                    : ink,
              ),
              textAlign: TextAlign.end,
              textDirection: TextDirection.ltr,
              softWrap: false,
            );
            // At extreme system sizes a single endpoint can exceed even
            // the entire card. Keep its digits together and reachable.
            final needsScroll = amountWidth > contentWidth;
            return Semantics(
              label: '$label, ${value.replaceFirst(' – ', ' to ')}',
              excludeSemantics: true,
              child: Container(
                color: highlighted ? t.mast.fill : t.accentSoft,
                constraints: BoxConstraints(minHeight: minHeight),
                padding: EdgeInsets.symmetric(
                  horizontal: inset,
                  vertical: AppSpace.xs,
                ),
                child: stacked
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          heading,
                          const SizedBox(height: AppSpace.xxs),
                          if (needsScroll)
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: amountText,
                            )
                          else
                            amountText,
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: heading),
                          const SizedBox(width: AppSpace.s8),
                          amountText,
                        ],
                      ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i++) level(i),
            ],
          );
        },
      ),
    );
  }
}

/// Home opens the dial on demand. The numbered Learn example leaves it
/// open so the walkthrough can handle taps on the entire example.
class RecommendationRiskReward extends StatefulWidget {
  const RecommendationRiskReward({
    super.key,
    required this.rewardRatio,
    this.prices,
    this.interactive = true,
    this.animateDial = true,
  });

  final double rewardRatio;
  final RecommendationPrices? prices;
  final bool interactive;
  final bool animateDial;

  /// The compact sample and the help sheet both put one unit of risk first.
  static String ratioLabel(double ratio) {
    if (ratio < .005) return '1 to less than 0.01';
    final units = ratio.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    return '1:$units';
  }

  @override
  State<RecommendationRiskReward> createState() => _RiskRewardState();
}

class _RiskRewardState extends State<RecommendationRiskReward> {
  static const _title = 'Risk vs potential gain';
  bool _expanded = false;
  bool _opened = false;

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      _opened = true;
    });
  }

  String _explanation(String gain) {
    // Scale the original price ratio before rounding the example to paise.
    final example = widget.rewardRatio * 100;
    final ratio = RecommendationRiskReward.ratioLabel(widget.rewardRatio);
    final prices = widget.prices;
    return [
      if (example.isFinite && example >= .005)
        'The ratio is $ratio. Risking ₹100 gives a potential gain of about '
            '₹${formatPrice(example, decimals: example % 1 == 0 ? 0 : 2)} before costs.'
      else
        'The ratio is $ratio. Each ₹1 at risk could earn $gain before costs.',
      if (prices != null)
        'The needle marks entry. Both amounts are per share, before costs.\n'
            'Loss at stop · ${recommendationPrice(prices.entry)} − '
            '${recommendationPrice(prices.stop)}\n'
            'Gain at target · ${recommendationPrice(prices.target)} − '
            '${recommendationPrice(prices.entry)}'
      else
        'The needle marks entry. The gap to the stop is your planned loss. '
            'The gap to the target is your potential gain.',
      'The ratio can’t tell you how likely a gain is. If you sell below '
          'the stop, you can lose more than planned.',
    ].join('\n\n');
  }

  void _revealIfNeeded() {
    if (!_expanded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_expanded) return;
      final panel = context.findRenderObject();
      final scroll = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
      if (panel is! RenderBox ||
          !panel.attached ||
          !panel.hasSize ||
          scroll == null ||
          scroll.isScrollingNotifier.value) {
        return;
      }

      // Clear the bottom dock without pushing the toggle off the top.
      final room = scroll.viewportDimension - panel.size.height;
      if (room <= 0) return;
      final viewport = RenderAbstractViewport.of(panel);
      final end = viewport.getOffsetToReveal(panel, 1).offset;
      final padding = AyreTabScroll.bottomPaddingOf(context).clamp(0.0, room);
      final target = (end + padding)
          .clamp(scroll.minScrollExtent, scroll.maxScrollExtent)
          .toDouble();
      if (target <= scroll.pixels) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        scroll.jumpTo(target);
      } else {
        scroll.animateTo(
          target,
          duration: AppMotion.controlChange,
          curve: AppMotion.ease,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced ? Duration.zero : AppMotion.expand;
    final open = _expanded || !widget.interactive;
    final ratio = widget.rewardRatio;
    final gain = ratio < .005 ? '<₹0.01' : '₹${formatPrice(ratio)}';
    final spokenGain = gain.replaceFirst('<', 'less than ');
    final lesson = widget.interactive
        ? LearningScope.maybeOf(context)?.find('levels')
        : null;

    final heading = _RiskRewardSummary(
      gain: gain,
      interactive: widget.interactive,
      open: open,
      duration: duration,
    );

    return Material(
      color: palette.riskPanel,
      shape: RoundedRectangleBorder(
        borderRadius: AppShape.field,
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.interactive)
            Row(
              children: [
                SectionInfoButton(
                  title: _title,
                  message: _explanation(spokenGain),
                  strongTerms: [
                    'ratio is ${RecommendationRiskReward.ratioLabel(ratio)}',
                    'needle marks entry',
                    'lose more than planned',
                  ],
                  onLearnMore: lesson == null
                      ? null
                      : () => openLearnLesson(context, lesson, lab: true),
                ),
                Expanded(
                  child: Semantics(
                    label: 'Risk ₹1. Potential gain $spokenGain.',
                    button: true,
                    expanded: open,
                    onTap: _toggle,
                    excludeSemantics: true,
                    child: PressableScale(
                      onTap: _toggle,
                      scale: 1,
                      shape: AppShape.field,
                      child: heading,
                    ),
                  ),
                ),
              ],
            )
          else
            heading,
          // Mount the dial on first expansion. Keeping it mounted avoids
          // replaying the needle animation when the same card is reopened.
          ExcludeSemantics(
            excluding: !open,
            child: ClipRect(
              child: AnimatedAlign(
                alignment: Alignment.topCenter,
                heightFactor: open ? 1 : 0,
                curve: AppMotion.easeInOut,
                duration: duration,
                onEnd: _revealIfNeeded,
                child: _opened || open
                    ? _RiskRewardDetails(
                        rewardRatio: widget.rewardRatio,
                        prices: widget.prices,
                        gain: spokenGain,
                        animate: open && widget.animateDial && !reduced,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Matching edge slots keep the dividing line on the dial's centre axis.
/// Both values change layout together so a long gain never wraps on its own.
class _RiskRewardSummary extends StatelessWidget {
  const _RiskRewardSummary({
    required this.gain,
    required this.interactive,
    required this.open,
    required this.duration,
  });

  final String gain;
  final bool interactive;
  final bool open;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    final labelStyle = AppTypo.bodyStrong(t)
        .copyWith(fontSize: 13, height: 1.2);
    final amountStyle = AppTypo.levelPrice(t).copyWith(height: 1.2);

    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final half = (width - 1) / 2 - AppSpace.xs;
                final gainWidth = singleLineTextWidth(
                  context,
                  gain,
                  amountStyle,
                );
                final labelWidth = math.max(
                  singleLineTextWidth(context, 'Potential gain', labelStyle),
                  singleLineTextWidth(context, 'Risk', labelStyle),
                );
                final stacked = gainWidth > half || labelWidth > half;
                final inline =
                    stacked && labelWidth + AppSpace.xs + gainWidth <= width;

                Widget amount(String label, String value, Color ink) {
                  final caption = Text(label, style: labelStyle);
                  final figure = AyreText(
                    value,
                    style: amountStyle.copyWith(color: ink),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                  );
                  if (inline) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [caption, figure],
                    );
                  }
                  return Column(
                    children: [
                      caption,
                      const SizedBox(height: AppSpace.xxs),
                      figure,
                    ],
                  );
                }

                final risk = amount('Risk', '₹1', palette.riskInk);
                final reward = amount(
                  'Potential gain',
                  gain,
                  palette.rewardInk,
                );
                if (stacked) {
                  return Column(
                    children: [
                      risk,
                      Divider(height: AppSpace.md, color: palette.divider),
                      reward,
                    ],
                  );
                }
                return Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Expanded(child: risk),
                    ColoredBox(
                      color: palette.divider,
                      child: const SizedBox(width: 1, height: AppSpace.s34),
                    ),
                    Expanded(child: reward),
                  ],
                );
              },
            ),
          ),
        ),
        if (interactive)
          SizedBox.square(
            dimension: AppSpace.minTarget,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.dialFill,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.xxs),
                  child: AnimatedRotation(
                    turns: open ? .5 : 0,
                    duration: duration,
                    curve: AppMotion.easeInOut,
                    child: AyreIcon(
                      AyreGlyph.down,
                      color: t.accentInk,
                      strokeWidth: 2.2,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RiskRewardDetails extends StatelessWidget {
  const _RiskRewardDetails({
    required this.rewardRatio,
    required this.prices,
    required this.gain,
    required this.animate,
  });

  final double rewardRatio;
  final RecommendationPrices? prices;
  final String gain;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);

    return ColoredBox(
      color: palette.dialFill,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(height: 1, thickness: 1, color: palette.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.s13,
              AppSpace.lg,
              AppSpace.s13,
              AppSpace.md,
            ),
            child: RecommendationRangeGauge(
              // Entry divides the span into one unit of planned risk and
              // rewardRatio units of potential gain.
              position: 1 / (1 + rewardRatio),
              riskColor: t.negative,
              rewardColor: t.positive,
              animate: animate,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.s13,
              0,
              AppSpace.s13,
              AppSpace.md,
            ),
            child: _RiskRewardAmounts(prices: prices, gain: gain),
          ),
        ],
      ),
    );
  }
}

/// Two lines below the gauge. The info sheet keeps the full arithmetic.
class _RiskRewardAmounts extends StatelessWidget {
  const _RiskRewardAmounts({required this.prices, required this.gain});

  final RecommendationPrices? prices;
  final String gain;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    final labelStyle = AppTypo.bodyStrong(t).copyWith(fontSize: 14);
    final amountStyle = AppTypo.value(t, fontSize: 16);
    final unitStyle = AppTypo.meta(t);
    final quotes = prices;
    String difference(num amount) => amount < .01 - 1e-10
        ? '<₹0.01'
        : '₹${formatPrice(amount, decimals: amount % 1 == 0 ? 0 : 2)}';
    final rows = [
      (
        label: quotes == null ? 'Risk' : 'Loss at stop',
        short: 'Risk',
        amount: quotes == null ? '₹1' : difference(quotes.entry - quotes.stop),
        ink: palette.riskInk,
      ),
      (
        label: quotes == null ? 'Potential gain' : 'Gain at target',
        short: 'Gain',
        amount: quotes == null ? gain : difference(quotes.target - quotes.entry),
        ink: palette.rewardInk,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final widestAmount = rows
            .map((r) => singleLineTextWidth(context, r.amount, amountStyle))
            .reduce(math.max);
        double needed(bool short, String unit) {
          final labelWidth = rows.map((r) {
            final text = short ? r.short : r.label;
            return singleLineTextWidth(context, text, labelStyle);
          }).reduce(math.max);
          final suffix = unit.isEmpty
              ? 0.0
              : AppSpace.xxs + singleLineTextWidth(context, unit, unitStyle);
          return labelWidth + AppSpace.sm + widestAmount + suffix;
        }

        var unit = quotes == null ? '' : 'per share';
        if (quotes != null && needed(false, unit) > available) unit = '/share';
        final short = needed(false, unit) > available;
        final minimum = needed(short, unit);
        final width = math.max(available, minimum);
        final lines = SizedBox(
          width: width,
          child: Column(
            spacing: AppSpace.s8,
            children: [
              for (final r in rows)
                Semantics(
                  excludeSemantics: true,
                  label: [
                    r.label,
                    r.amount.replaceFirst('<', 'less than '),
                    if (quotes != null) 'per share',
                    'before costs',
                  ].join(' '),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(short ? r.short : r.label, style: labelStyle),
                      const Spacer(),
                      Text(
                        r.amount,
                        style: amountStyle.copyWith(color: r.ink),
                        textDirection: TextDirection.ltr,
                      ),
                      if (unit.isNotEmpty) ...[
                        const SizedBox(width: AppSpace.xxs),
                        Text(unit, style: unitStyle),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
        // Keep both amounts intact and aligned even under extreme scaling.
        if (width <= available) return lines;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: lines,
        );
      },
    );
  }
}
