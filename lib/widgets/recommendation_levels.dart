import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;

import '../learning/contextual_learning.dart';
import '../learning/learning_repository.dart';
import '../services/market_models.dart';
import '../theme/app_theme.dart';
import 'ayre_components.dart';
import 'ayre_icons.dart';
import 'ayre_tab_scroll.dart';
import 'figure.dart';
import 'pressable_scale.dart';
import 'recommendation_gauge.dart';
import 'recommendation_style.dart';
import 'responsive.dart';

typedef _RangeText = ({String low, String high});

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

/// Published price ranges and single-price picks share the same card.
class RecommendationLevels extends StatelessWidget {
  const RecommendationLevels({
    super.key,
    required this.entry,
    required this.exit,
    required this.showRanges,
    required this.stop,
  });

  final SignalPriceRange? entry;
  final SignalPriceRange? exit;
  final bool showRanges;
  final num? stop;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    final ranges = [entry, exit].nonNulls;
    final hasPaise = ranges.any((r) => r.low % 1 != 0 || r.high % 1 != 0);
    final decimals = hasPaise ? 2 : 0;

    _RangeText? format(SignalPriceRange? bounds) => bounds == null
        ? null
        : (
            low: recommendationPrice(bounds.low, minimumDecimals: decimals),
            high: recommendationPrice(bounds.high, minimumDecimals: decimals),
          );

    final entryText = format(entry);
    final targetText = format(exit);
    final amounts = [
      for (final r in [entryText, targetText].nonNulls) ...[r.low, r.high],
    ];
    // Preserve the standalone stop and unavailable states when no bounds exist.
    final bands = amounts.isEmpty
        ? null
        : RecommendationRangeStyle(
            t,
            highContrast: MediaQuery.highContrastOf(context),
          );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: bands?.targetFill ?? palette.targetFill,
        borderRadius: AppShape.field,
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: bands?.border ?? palette.border),
        borderRadius: AppShape.field,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Measure all four formatted bounds together, including locale,
          // system text scaling and bold text. Keep "to" on the same axis.
          final connector = AppTypo.body(t).copyWith(height: 1.25);
          final middleWidth =
              singleLineTextWidth(context, 'to', connector) + 2 * AppSpace.xs;
          final available = constraints.maxWidth - 2 * AppSpace.sm;
          final regular = AppTypo.levelPrice(t).copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 1.22,
            letterSpacing: -.2,
          );
          final styles = [regular, regular.copyWith(fontSize: 20)];
          TextStyle? fittingStyle(double width) {
            for (final style in styles) {
              if (amounts.every(
                (amount) =>
                    singleLineTextWidth(context, amount, style) <= width,
              )) {
                return style;
              }
            }
            return null;
          }

          final inline = fittingStyle((available - middleWidth) / 2);
          final stacked = inline == null;
          // Restore the larger type when each price has a line to itself.
          final priceStyle = inline ?? fittingStyle(available) ?? styles.last;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (bands != null) ...[
                DecoratedBox(
                  decoration: BoxDecoration(gradient: bands.entryGradient),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpace.md),
                      _RangeCaption(
                        label: 'Entry',
                        icon: AyreGlyph.entry,
                        labelColor: bands.entryCaption,
                        bounds: entryText,
                        priceStyle: priceStyle.copyWith(color: t.accentInk),
                        connectorStyle: connector.copyWith(
                          color: bands.entryCaption,
                        ),
                        stacked: stacked,
                      ),
                      RecommendationDivider(bands: bands),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                _RangeCaption(
                  label: 'Target',
                  icon: AyreGlyph.target,
                  labelColor: bands.targetCaption,
                  bounds: targetText,
                  priceStyle: priceStyle.copyWith(color: t.mast.ink),
                  connectorStyle: connector.copyWith(color: bands.targetCaption),
                  stacked: stacked,
                ),
                const SizedBox(height: AppSpace.md),
              ] else if (showRanges)
                Padding(
                  padding: const EdgeInsets.all(AppSpace.md),
                  child: Text(
                    'Entry and target unavailable',
                    style: AppTypo.hint(t),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (amounts.isNotEmpty || showRanges)
                Divider(
                  height: 1,
                  thickness: 1,
                  color: bands?.stopDivider ?? palette.stopDivider,
                ),
              _StopFooter(price: stop, bands: bands),
            ],
          );
        },
      ),
    );
  }
}

class _RangeCaption extends StatelessWidget {
  const _RangeCaption({
    required this.label,
    required this.icon,
    required this.labelColor,
    required this.bounds,
    required this.priceStyle,
    required this.connectorStyle,
    required this.stacked,
  });

  final String label;
  final AyreGlyph icon;
  final Color labelColor;
  final _RangeText? bounds;
  final TextStyle priceStyle;
  final TextStyle connectorStyle;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final entryIcon = t.isDark && icon == AyreGlyph.entry;
    final pair = bounds;
    Widget price(String amount, [TextAlign align = TextAlign.center]) => AyreText(
      amount,
      style: priceStyle,
      textAlign: align,
      textDirection: TextDirection.ltr,
    );

    return Semantics(
      label: pair == null
          ? '$label unavailable'
          : pair.low == pair.high
          ? '$label, ${pair.low}'
          : '$label, ${pair.low} to ${pair.high}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AyreIcon(
                  icon,
                  size: 18,
                  color: entryIcon ? t.positive : labelColor,
                  strokeWidth: entryIcon ? 1.7 : 2,
                ),
                const SizedBox(width: AppSpace.sectionLabelBelow),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypo.bodyStrong(
                      t,
                      color: labelColor,
                    ).copyWith(height: 1.25),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sectionLabelBelow),
            if (pair == null)
              Text('Unavailable', style: connectorStyle)
            else if (pair.low == pair.high)
              price(pair.low)
            else if (stacked) ...[
              price(pair.low),
              Text('to', style: connectorStyle, textAlign: TextAlign.center),
              price(pair.high),
            ] else
              Row(
                textDirection: TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(child: price(pair.low, TextAlign.right)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                    child: Text('to', style: connectorStyle),
                  ),
                  Expanded(child: price(pair.high, TextAlign.left)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StopFooter extends StatelessWidget {
  const _StopFooter({required this.price, required this.bands});

  final num? price;
  final RecommendationRangeStyle? bands;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ink = bands?.stopInk ?? t.negativeText;
    final value = price;
    final amount = value == null ? 'Unavailable' : recommendationPrice(value);

    return Semantics(
      label: 'Stop loss, $amount',
      excludeSemantics: true,
      child: ColoredBox(
        color: bands?.stopFill ?? RecommendationStyle(t).stopFill,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.sm),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.xs,
            runSpacing: AppSpace.xxs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AyreIcon(
                    AyreGlyph.shield,
                    color: ink,
                    size: 19,
                    strokeWidth: 2.1,
                  ),
                  const SizedBox(width: AppSpace.xxs),
                  Flexible(
                    child: Text(
                      'Stop loss',
                      style: AppTypo.bodyStrong(
                        t,
                        color: bands == null ? t.negativeText : t.mast.ink,
                      ).copyWith(height: 1.25),
                    ),
                  ),
                ],
              ),
              AyreText(
                amount,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                style: AppTypo.levelPrice(t, color: ink).copyWith(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.22,
                  letterSpacing: -.2,
                ),
              ),
            ],
          ),
        ),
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
    return [
      if (example.isFinite && example >= .005)
        'The ratio is $ratio. Risking ₹100 gives a potential gain of about '
            '₹${formatPrice(example, decimals: example % 1 == 0 ? 0 : 2)} before costs.'
      else
        'The ratio is $ratio. Each ₹1 at risk could earn $gain before costs.',
      'The needle marks entry. The gap to the stop is your planned loss. '
          'The gap to the target is your potential gain. Candles are illustrative.',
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpace.s8,
              children: [
                if (prices case final quotes?) ...[
                  Text('Per share before costs', style: AppTypo.meta(t)),
                  _RiskRewardAmounts(prices: quotes),
                ] else
                  AyreText(
                    'Each ₹1 at risk could earn $gain before costs.',
                    style: AppTypo.bodyStrong(t),
                  ),
                Text(
                  'The ratio can’t predict the outcome. You can lose more than planned.',
                  style: AppTypo.hint(t),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Align the two per-share calculations in the expanded recommendation.
class _RiskRewardAmounts extends StatelessWidget {
  const _RiskRewardAmounts({required this.prices});

  final RecommendationPrices prices;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    final labelStyle = AppTypo.bodyStrong(t).copyWith(fontSize: 14);
    final amountStyle = AppTypo.value(t, fontSize: 16);
    final formulaStyle = AppTypo.value(
      t,
      color: t.foregroundMuted,
    ).copyWith(fontWeight: FontWeight.w500);
    String difference(num amount) => amount < .01 - 1e-10
        ? '<₹0.01'
        : '₹${formatPrice(amount, decimals: amount % 1 == 0 ? 0 : 2)}';
    final rows = [
      (
        label: 'Planned loss',
        amount: difference(prices.entry - prices.stop),
        left: recommendationPrice(prices.entry),
        right: recommendationPrice(prices.stop),
        ink: palette.riskInk,
      ),
      (
        label: 'Potential gain',
        amount: difference(prices.target - prices.entry),
        left: recommendationPrice(prices.target),
        right: recommendationPrice(prices.entry),
        ink: palette.rewardInk,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = rows.any(
          (r) =>
              singleLineTextWidth(context, r.label, labelStyle) +
                  AppSpace.s13 +
                  singleLineTextWidth(context, r.amount, amountStyle) >
              constraints.maxWidth,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, r) in rows.indexed) ...[
              if (index > 0)
                Divider(
                  height: AppSpace.md,
                  thickness: 0,
                  color: palette.divider,
                ),
              Semantics(
                excludeSemantics: true,
                label: [
                  r.label,
                  r.amount.replaceFirst('<', 'less than '),
                  '${r.left} minus ${r.right}',
                ].join(', '),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flex(
                      direction: stacked ? Axis.vertical : Axis.horizontal,
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: stacked
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(r.label, style: labelStyle),
                        Text(
                          r.amount,
                          style: amountStyle.copyWith(color: r.ink),
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ),
                    Text(
                      '${r.left} − ${r.right}',
                      textDirection: TextDirection.ltr,
                      style: formulaStyle,
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Use the same candlestick wave on Home's fictional and published levels.
class RecommendationDivider extends StatelessWidget {
  const RecommendationDivider({super.key, required this.bands});

  final RecommendationRangeStyle bands;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox(
      height: AppSpace.s34,
      child: CustomPaint(
        painter: _MarketDivider(
          targetFill: bands.targetFill,
          candleInk: t.isDark ? t.mast.muted : t.accentInk,
          fadeStep: t.isDark ? .02 : .04,
        ),
      ),
    );
  }
}

/// Mirrored clusters frame the prices without depicting a stock's history.
class _MarketDivider extends CustomPainter {
  const _MarketDivider({
    required this.targetFill,
    required this.candleInk,
    required this.fadeStep,
  });

  final Color targetFill;
  final Color candleInk;
  final double fadeStep;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.2;
    final step = (w / 26).clamp(4.0, 13.0).toDouble();

    // The two groups fade towards the centre, below the price text.
    const candles = [
      (6.0, 7.0),
      (2.0, 10.0),
      (7.0, 6.0),
      (9.0, 6.0),
      (5.0, 9.0),
      (9.0, 7.0),
      (13.0, 5.0),
    ];
    for (var i = 0; i < candles.length; i++) {
      final (top, height) = candles[i];
      final inset = step * (i + .8);
      if (inset > w * .32) break;
      paint.color = candleInk.withValues(alpha: .36 - fadeStep * i);
      for (final x in [inset, w - inset]) {
        final bottom = top + 3 + height;
        canvas.drawLine(Offset(x, top), Offset(x, top + 3), paint);
        canvas.drawLine(Offset(x, bottom), Offset(x, bottom + 4), paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, top + 3 + height / 2),
              width: step * .52,
              height: height,
            ),
            const Radius.circular(1.2),
          ),
          paint,
        );
      }
    }

    final edge = Path()
      ..moveTo(0, h * .62)
      ..cubicTo(w * .24, h * .62, w * .30, h, w * .50, h)
      ..cubicTo(w * .70, h, w * .76, h * .62, w, h * .62);
    canvas.drawPath(
      edge,
      Paint()
        ..color = targetFill
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    edge
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(edge, paint..color = targetFill);
  }

  @override
  bool shouldRepaint(_MarketDivider old) =>
      targetFill != old.targetFill ||
      candleInk != old.candleInk ||
      fadeStep != old.fadeStep;
}
