part of 'ayre_signals_section.dart';

/// First three beats reveal the rows, then the bar draws over rangeDraw.
final _rowStagger = AppMotion.entranceStagger.inMilliseconds;
final _revealMs = 3 * _rowStagger + AppMotion.rangeDraw.inMilliseconds;

class _SampleRangeBar extends StatelessWidget {
  const _SampleRangeBar({
    required this.signal,
    required this.ratio,
    this.reveal,
  });

  final Signal signal;
  final double ratio;
  final Animation<double>? reveal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final label = RecommendationRiskReward.ratioLabel(ratio);
    final riskShare = (1000 / (1 + ratio)).round().clamp(1, 999).toInt();
    final draw = reveal?.drive(CurveTween(
      curve: Interval(3 * _rowStagger / _revealMs, 1, curve: AppMotion.ease),
    ));
    // Paint one pixel inside each segment to keep the split at its actual
    // position, even when the two colours look identical in grayscale.
    Widget segment(Color color, {required bool first}) {
      if (!t.isDark) return ColoredBox(color: color);
      final edge = BorderSide(color: t.surface);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          border: first ? BorderDirectional(end: edge) : BorderDirectional(start: edge),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyreText(
            'Risk to potential gain · $label',
            style: AppTypo.bodyStrong(t),
          ),
          const SizedBox(height: AppSpace.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: ColoredBox(
              color: t.surfaceSunken,
              child: SizedBox(
                height: AppSpace.s8,
                child: AnimatedBuilder(
                  animation: draw ?? kAlwaysCompleteAnimation,
                  builder: (context, child) => Transform.scale(
                    alignment: AlignmentDirectional.centerStart.resolve(
                      Directionality.of(context),
                    ),
                    scaleX: draw?.value ?? 1,
                    child: child,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: riskShare,
                        child: segment(t.negative, first: true),
                      ),
                      Expanded(
                        flex: 1000 - riskShare,
                        child: segment(t.positive, first: false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          // Only the fictional plan example uses the straight price line.
          // The published recommendation keeps its expandable dial.
          LayoutBuilder(
            builder: (context, constraints) {
              final style = AppTypo.meta(t, color: t.textPrimary);
              final labels = [
                'Stop ${recommendationPrice(signal.stop!)}',
                'Entry ${recommendationPrice(signal.entry!)}',
                'Target ${recommendationPrice(signal.exitPrice!)}',
              ];
              final widths = [
                for (final text in labels)
                  singleLineTextWidth(context, text, style),
              ];
              final split = constraints.maxWidth * riskShare / 1000;
              final before = split - widths[1] / 2 - widths[0];
              final after =
                  constraints.maxWidth - split - widths[1] / 2 - widths[2];
              if (before < AppSpace.xs || after < AppSpace.xs) {
                return Wrap(
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.xxs,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    for (final label in labels) AyreText(label, style: style),
                  ],
                );
              }
              return Row(
                children: [
                  AyreText(labels[0], style: style),
                  SizedBox(width: before),
                  AyreText(labels[1], style: style),
                  const Spacer(),
                  AyreText(labels[2], style: style),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpace.s8),
          Text(
            'The line compares price distances. It doesn’t show the chance of success.',
            style: AppTypo.hint(t),
          ),
        ],
      ),
    );
  }
}

/// Relative price distances for a positive, ordered long setup.
class _RecommendationRange {
  const _RecommendationRange({
    required this.stopPct,
    required this.exitPct,
    required this.rewardRatio,
  });

  final double stopPct;
  final double exitPct;
  final double rewardRatio;

  static _RecommendationRange? fromSignal(Signal signal) {
    final stop = signal.stop;
    final entry = signal.entry;
    final exit = signal.exitPrice;
    if (stop == null ||
        entry == null ||
        exit == null ||
        !stop.isFinite ||
        !entry.isFinite ||
        !exit.isFinite ||
        stop <= 0 ||
        stop >= entry ||
        entry >= exit) {
      return null;
    }

    final risk = (entry - stop).toDouble();
    final reward = (exit - entry).toDouble();
    final stopPct = -risk / entry * 100;
    final exitPct = signal.potentialReturnPct;
    final ratio = reward / risk;
    if (exitPct == null || !ratio.isFinite) return null;
    return _RecommendationRange(
      stopPct: stopPct,
      exitPct: exitPct,
      rewardRatio: ratio,
    );
  }
}

class _Level {
  const _Level(
    this.field,
    this.label,
    this.icon,
    this.tone,
    this.fill,
    this.price, {
    this.change,
  });

  final RecommendationField field;
  final String label;
  final AyreGlyph icon;
  final Color tone;
  final Color fill;
  final String price;
  final double? change;
}

class _WalkthroughLevels extends StatelessWidget {
  const _WalkthroughLevels({
    required this.signal,
    required this.range,
    required this.marker,
    required this.compact,
    this.reveal,
  });

  final Signal signal;
  final _RecommendationRange? range;
  final RecommendationMarker marker;
  final bool compact;
  final Animation<double>? reveal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    String quote(num? value, {int minimumDecimals = 0}) =>
        value == null || !value.isFinite || value <= 0
        ? 'Unavailable'
        : recommendationPrice(value, minimumDecimals: minimumDecimals);
    final prices = <_Level>[
      _Level(
        RecommendationField.entry,
        'Entry price',
        AyreGlyph.entry,
        t.textPrimary,
        palette.entryFill,
        quote(signal.entry, minimumDecimals: 2),
      ),
      _Level(
        RecommendationField.target,
        'Target',
        AyreGlyph.target,
        t.positiveText,
        palette.targetFill,
        quote(signal.exitPrice, minimumDecimals: 2),
        change: range?.exitPct,
      ),
      _Level(
        RecommendationField.stop,
        'Stop loss',
        AyreGlyph.shield,
        t.negativeText,
        palette.stopFill,
        quote(signal.stop, minimumDecimals: 2),
        change: range?.stopPct,
      ),
    ];
    final labelStyle = AppTypo.hint(t).copyWith(fontWeight: FontWeight.w700);
    final priceStyle = AppTypo.value(t, fontSize: 20);
    const iconSize = 18.0;
    const leading = iconSize + AppSpace.xs;
    const inset = AppSpace.s13;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.cardFill,
        borderRadius: AppShape.field,
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: palette.border),
        borderRadius: AppShape.field,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Switch the whole group together so the labels and prices stay
          // aligned even with long prices or larger accessibility text.
          final inline = prices.every((level) {
            final labelWidth = singleLineTextWidth(
              context,
              level.label,
              labelStyle,
            );
            final valueWidth = singleLineTextWidth(
              context,
              level.price,
              priceStyle,
            );
            final deltaWidth = compact || level.change == null
                ? 0.0
                : singleLineTextWidth(
                    context,
                    formatDelta(level.change!),
                    AppTypo.value(t, fontSize: 13),
                  );
            final width = valueWidth > deltaWidth ? valueWidth : deltaWidth;
            return 2 * inset + leading + labelWidth + AppSpace.sm + width <=
                constraints.maxWidth;
          });

          Widget row(_Level level) {
            final entry = t.isDark && level.field == RecommendationField.entry;
            final label = Text(
              level.label,
              style: entry ? labelStyle.copyWith(color: t.textPrimary) : labelStyle,
            );
            final value = Column(
              crossAxisAlignment: inline
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                AyreText(level.price, style: priceStyle.copyWith(color: level.tone)),
                if (!compact && level.change != null)
                  AyreText(
                    formatDelta(level.change!),
                    style: AppTypo.value(t, fontSize: 13, color: level.tone),
                  ),
              ],
            );
            final details = inline
                ? Row(
                    children: [
                      Expanded(child: label),
                      const SizedBox(width: AppSpace.sm),
                      value,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label,
                      const SizedBox(height: AppSpace.xxs),
                      value,
                    ],
                  );
            final content = Padding(
              padding: EdgeInsets.symmetric(
                vertical: compact ? AppSpace.xs : AppSpace.sm,
              ),
              child: Row(
                crossAxisAlignment: inline
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  AyreIcon(
                    level.icon,
                    size: iconSize,
                    color: entry ? t.positive : level.tone,
                    strokeWidth: entry ? 1.7 : null,
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Expanded(child: details),
                ],
              ),
            );
            // Keep Learn's selected marker above the fill and inside the rim.
            final markedRow = ColoredBox(
              color: level.fill,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: inset),
                child: marker(level.field, content),
              ),
            );
            final animation = reveal;
            if (animation == null) return markedRow;
            final start = prices.indexOf(level) * _rowStagger;
            return FadeTransition(
              opacity: animation.drive(CurveTween(
                curve: Interval(start / _revealMs, (start + _rowStagger) / _revealMs),
              )),
              child: markedRow,
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < prices.length; i++) ...[
                if (i > 0)
                  ColoredBox(
                    color: t.isDark && prices[i].field == RecommendationField.stop
                        ? palette.stopDivider
                        : palette.border,
                    child: const SizedBox(height: 1),
                  ),
                row(prices[i]),
              ],
            ],
          );
        },
      ),
    );
  }
}
