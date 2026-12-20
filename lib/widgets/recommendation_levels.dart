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
import 'recommendation_gauge.dart';
import 'recommendation_theme.dart';
import 'responsive.dart';

typedef _RangeText = ({String low, String high});

class _RecommendationPalette {
  const _RecommendationPalette({
    this.night = false,
    required this.neutral,
    required this.forest,
    required this.risk,
    required this.reward,
    required this.dial,
    required this.outline,
    required this.chevronFill,
    required this.chevronInk,
  });

  // Only the Home palette opts in. The lesson uses its own gauge styling.
  final bool night;
  final Color neutral;
  final Color forest;
  final Color risk;
  final Color reward;
  final Color dial;
  final Color outline;
  final Color chevronFill;
  final Color chevronInk;

  static _RecommendationPalette of(BuildContext context) {
    final theme = Theme.of(context);
    final local = theme.extension<RecommendationInk>();
    if (local != null) {
      final t = context.tokens;
      final night = theme.brightness == Brightness.dark;
      return _RecommendationPalette(
        night: night,
        neutral: t.surfaceRaised,
        forest: local.targetSurface,
        risk: t.negativeText,
        reward: night ? t.positive : t.positiveText,
        dial: t.surfaceSunken,
        outline: t.hairline,
        chevronFill: t.accentSoft,
        chevronInk: t.accentInk,
      );
    }
    // The numbered exercise in Learn shares the gauge, but keeps its
    // existing artwork and colours outside the recommendation area.
    return theme.brightness == Brightness.dark
          ? const _RecommendationPalette(
              neutral: Color(0xFF202C26),
              forest: Color(0xFF10382D),
              risk: Color(0xFFFF898F),
              reward: Color(0xFF71E6A9),
              dial: Color(0xFF15231E),
              outline: Color(0xFF34483E),
              chevronFill: Color(0xFF304A3D),
              chevronInk: Color(0xFFB9F0D2),
            )
          : const _RecommendationPalette(
              neutral: Color(0xFFF9FBFA),
              forest: Color(0xFF0F3D2E),
              risk: Color(0xFFAF1830),
              reward: Color(0xFF08643E),
              dial: Color(0xFFECF1E6),
              outline: Color(0xFFDCE5DE),
              chevronFill: Color(0xFFE2EFE7),
              chevronInk: Color(0xFF0F4936),
            );
  }
}

/// Only the published bounds and stop are displayed on Home.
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
    final colors = _RecommendationPalette.of(context);
    final onForest = Theme.of(context).extension<RecommendationInk>();
    final ranges = [entry, exit].nonNulls;
    final hasPaise = ranges.any((r) => r.low % 1 != 0 || r.high % 1 != 0);
    final decimals = hasPaise ? 2 : 0;

    _RangeText? format(SignalPriceRange? bounds) => bounds == null
        ? null
        : (
            low: '₹${formatPrice(bounds.low, decimals: decimals)}',
            high: '₹${formatPrice(bounds.high, decimals: decimals)}',
          );

    final entryText = format(entry);
    final targetText = format(exit);
    final amounts = [
      for (final r in [entryText, targetText].nonNulls) ...[r.low, r.high],
    ];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.forest,
        borderRadius: AppShape.field,
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: t.hairline),
        borderRadius: AppShape.field,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Both ranges share one size and one centre column, including
          // when a price crosses a digit boundary or text is enlarged.
          final connector = AppTypo.bodyStrong(t);
          final middleWidth =
              singleLineTextWidth(context, 'to', connector) + 2 * AppSpace.xs;
          final sideWidth =
              (constraints.maxWidth - 2 * AppSpace.sm - middleWidth) / 2;
          bool fits(TextStyle style) => amounts.every(
            (amount) =>
                singleLineTextWidth(context, amount, style) <= sideWidth,
          );

          final regular = AppTypo.levelPrice(t).copyWith(height: 1.15);
          final compact = !fits(regular);
          final priceStyle = compact ? regular.copyWith(fontSize: 17) : regular;
          final stacked = compact && !fits(priceStyle);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (amounts.isNotEmpty) ...[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.neutral,
                    gradient: colors.night ? RecommendationInk.nightEntry : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpace.md),
                      _RangeCaption(
                        label: 'Entry range',
                        icon: AyreGlyph.entry,
                        labelColor: colors.night ? t.accentInk : t.textPrimary,
                        bounds: entryText,
                        priceStyle: priceStyle,
                        connectorStyle: connector.copyWith(
                          color: colors.night
                              ? Color.lerp(t.foregroundMuted, t.textPrimary, .35)!
                              : t.foregroundMuted,
                        ),
                        stacked: stacked,
                      ),
                      SizedBox(
                        height: AppSpace.s34,
                        child: CustomPaint(
                          painter: _MarketDivider(
                            forest: colors.forest,
                            accent: colors.night
                                ? RecommendationInk.nightCandles
                                : t.accentInk,
                            rim: colors.night ? RecommendationInk.nightRim : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                _RangeCaption(
                  label: 'Target',
                  icon: AyreGlyph.target,
                  labelColor: onForest?.target ?? const Color(0xFF93F1BE),
                  bounds: targetText,
                  priceStyle: priceStyle.copyWith(
                    color: onForest?.price ?? t.mastHome.ink,
                  ),
                  connectorStyle: connector.copyWith(
                    color: onForest?.connector ?? t.mastHome.muted,
                  ),
                  stacked: stacked,
                ),
                const SizedBox(height: AppSpace.md),
              ] else if (showRanges)
                Padding(
                  padding: const EdgeInsets.all(AppSpace.md),
                  child: Text(
                    'Entry and target ranges unavailable',
                    style: AppTypo.hint(t, color: colors.night ? t.foregroundMuted : (onForest?.price ?? t.mastHome.ink)),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (stop case final price?) _StopFooter(price: price),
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
    final pair = bounds;
    return Semantics(
      label: pair == null
          ? '$label unavailable'
          : '$label, ${pair.low} to ${pair.high}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AyreIcon(icon, size: 19, color: labelColor, strokeWidth: 2.1),
                const SizedBox(width: AppSpace.xxs),
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    style: AppTypo.label(
                      context.tokens,
                      fontSize: 13,
                      color: labelColor,
                    ).copyWith(letterSpacing: .8),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xxs),
            if (pair == null)
              Text('Unavailable', style: connectorStyle)
            else if (stacked)
              Text.rich(
                TextSpan(
                  style: priceStyle,
                  children: [
                    TextSpan(text: '${pair.low}\n'),
                    TextSpan(text: 'to\u00a0', style: connectorStyle),
                    TextSpan(text: pair.high),
                  ],
                ),
                textAlign: TextAlign.center,
              )
            else
              Row(
                textDirection: TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      pair.low,
                      style: priceStyle,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                    child: Text('to', style: connectorStyle),
                  ),
                  Expanded(
                    child: Text(
                      pair.high,
                      style: priceStyle,
                      textAlign: TextAlign.left,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StopFooter extends StatelessWidget {
  const _StopFooter({required this.price});

  final num price;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final colors = _RecommendationPalette.of(context);
    final amount = '₹${formatPrice(price, decimals: price % 1 == 0 ? 0 : 2)}';

    return Semantics(
      label: 'Stop loss, $amount',
      excludeSemantics: true,
      child: ColoredBox(
        color: colors.night ? t.negativeSoft : colors.neutral,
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
                    color: colors.risk,
                    size: 19,
                    strokeWidth: 2.1,
                  ),
                  const SizedBox(width: AppSpace.xxs),
                  Flexible(
                    child: Text(
                      'Stop loss',
                      style: AppTypo.bodyStrong(
                        t,
                        color: colors.night
                            ? Color.lerp(colors.risk, t.textPrimary, .40)!
                            : colors.risk,
                      )
                          .copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              Text(
                amount,
                style: AppTypo.levelPrice(t, color: colors.risk)
                    .copyWith(fontSize: 18),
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
    this.interactive = true,
    this.animateDial = true,
  });

  final double rewardRatio;
  final bool interactive;
  final bool animateDial;

  @override
  State<RecommendationRiskReward> createState() => _RiskRewardState();
}

class _RiskRewardState extends State<RecommendationRiskReward> {
  static const _title = 'Risk to reward';
  bool _expanded = false;
  bool _opened = false;

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      _opened = true;
    });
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
    final colors = _RecommendationPalette.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced ? Duration.zero : AppMotion.expand;
    final open = _expanded || !widget.interactive;
    final amount = formatPrice(widget.rewardRatio);
    final roundsToZero = widget.rewardRatio < 0.005;
    final ratio = switch (amount) {
      _ when roundsToZero => '<0.01',
      _ when amount.contains('e') => amount,
      _ => amount.replaceFirst(RegExp(r'\.?0{1,2}$'), ''),
    };
    final spokenRatio = roundsToZero ? 'less than 0.01' : ratio;
    final gain = roundsToZero ? 'less than ₹0.01' : '₹$amount';
    final lesson = widget.interactive
        ? LearningScope.maybeOf(context)?.find('levels')
        : null;

    final heading = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          widget.interactive ? 0 : AppSpace.s13,
          AppSpace.xs,
          AppSpace.sm,
          AppSpace.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpace.xs,
                runSpacing: AppSpace.xxs,
                children: [
                  Text(_title, style: AppTypo.bodyStrong(t)),
                  Text.rich(
                    TextSpan(
                      style: AppTypo.value(t, fontSize: 17),
                      children: [
                        TextSpan(
                          text: '1',
                          style: TextStyle(color: colors.risk),
                        ),
                        TextSpan(
                          text: ' : ',
                          style: TextStyle(color: t.foregroundMuted),
                        ),
                        TextSpan(
                          text: ratio,
                          style: TextStyle(color: colors.reward),
                        ),
                      ],
                    ),
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
            ),
            if (widget.interactive) ...[
              const SizedBox(width: AppSpace.xs),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.chevronFill,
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
                      color: colors.chevronInk,
                      strokeWidth: 2.2,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Material(
      color: colors.neutral,
      shape: RoundedRectangleBorder(
        borderRadius: AppShape.field,
        side: BorderSide(color: colors.outline),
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
                  message:
                      'For every ₹1 of planned risk, the potential gain is $gain. '
                      'The ratio doesn’t predict the outcome.',
                  onLearnMore: lesson == null
                      ? null
                      : () => openLearnLesson(context, lesson, lab: true),
                ),
                Expanded(
                  child: Semantics(
                    label: '$_title, 1 to $spokenRatio',
                    button: true,
                    expanded: open,
                    onTap: _toggle,
                    excludeSemantics: true,
                    child: InkWell(onTap: _toggle, child: heading),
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
                        gain: gain,
                        animate: widget.animateDial && !reduced,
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

class _RiskRewardDetails extends StatelessWidget {
  const _RiskRewardDetails({
    required this.rewardRatio,
    required this.gain,
    required this.animate,
  });

  final double rewardRatio;
  final String gain;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final colors = _RecommendationPalette.of(context);
    final onForest = Theme.of(context).extension<RecommendationInk>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(color: colors.outline, child: const SizedBox(height: 1)),
        ColoredBox(
          color: colors.dial,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.s13),
            child: RecommendationRangeGauge(
              // The entry divides the full span into one unit of risk
              // and rewardRatio units of potential gain.
              position: 1 / (1 + rewardRatio),
              riskColor: colors.risk,
              rewardColor: colors.reward,
              glowOpacity: colors.night ? .11 : .25,
              animate: animate,
            ),
          ),
        ),
        ColoredBox(
          // Keep the emphasis on the two amounts when the dial is open.
          color: colors.forest,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.s13,
            ),
            child: Text.rich(
              TextSpan(
                style: AppTypo.bodyStrong(
                  t,
                  color: colors.night
                      ? RecommendationInk.nightBody
                      : onForest?.price ?? t.mastHome.ink,
                ),
                children: [
                  const TextSpan(text: 'For every '),
                  TextSpan(
                    text: '₹1',
                    style: AppTypo.value(
                      t,
                      fontSize: 16,
                      color: onForest?.risk ?? const Color(0xFFFF9C9C),
                    ),
                  ),
                  const TextSpan(text: ' at risk,\nthe potential gain is '),
                  TextSpan(
                    text: gain,
                    style: AppTypo.value(
                      t,
                      fontSize: 16,
                      color: colors.night
                          ? colors.reward
                          : onForest?.target ?? const Color(0xFF93F1BE),
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              semanticsLabel: 'For every ₹1 at risk, the potential gain is $gain.',
            ),
          ),
        ),
      ],
    );
  }
}

/// Mirrored clusters frame the prices without depicting a stock's history.
class _MarketDivider extends CustomPainter {
  const _MarketDivider({required this.forest, required this.accent, this.rim});

  final Color forest;
  final Color accent;
  final Color? rim;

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
      paint.color = accent.withValues(alpha: .36 - .04 * i);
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
    if (rim case final stroke?) {
      canvas.drawPath(
        edge,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    edge
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(edge, paint..color = forest);
  }

  @override
  bool shouldRepaint(_MarketDivider old) =>
      forest != old.forest || accent != old.accent || rim != old.rim;
}
