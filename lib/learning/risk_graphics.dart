import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_charts.dart' show ChartReveal;
import '../widgets/figure.dart';
import '../widgets/responsive.dart';
import 'learn_design.dart';

export 'lesson_stage.dart';

/// A set of evenly spaced observations. The label also describes its line in
/// words for readers who cannot distinguish the chart colours.
class RiskSeries {
  const RiskSeries(this.values, this.color, this.label, {this.dashed = false});

  final List<double> values;
  final Color color;
  final String label;
  final bool dashed;
}

class RiskPlot extends StatelessWidget {
  const RiskPlot({
    super.key,
    required this.series,
    required this.description,
    required this.axis,
    required this.format,
    this.cursor,
    this.reveal = 1,
    this.entrance,
    this.onSelect,
    this.pointLabel,
    this.highlightLoss = false,
    this.square,
    this.diamond,
    this.drop,
  });

  final List<RiskSeries> series;
  final String description;
  final String axis;
  final String Function(double) format;

  /// Fraction of the horizontal axis, from 0 to 1.
  final double? cursor;
  final double reveal;
  final Animation<double>? entrance;
  final ValueChanged<double>? onSelect;
  final String Function(int)? pointLabel;
  final bool highlightLoss;

  /// Coordinates are observation index and unscaled value.
  final Offset? square;
  final Offset? diamond;
  final ({int period, double peak, double trough})? drop;

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final values = series.expand((s) => s.values);
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final minimum = low == high ? math.min(0.0, low - 1) : low;
    final maximum = low == high ? high + 1 : high;
    final label = colors.meta;
    final steps = series.first.values.length - 1;
    final adjustable = onSelect != null && cursor != null && steps > 0;
    final index = ((cursor ?? 0) * steps).round().clamp(0, steps);
    String reading(int i) {
      final label = pointLabel?.call(i) ?? 'Point ${i + 1} of ${steps + 1}';
      return '$label. ${series.map((line) => format(line.values[i])).join(', ')}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.xxs,
      children: [
        AyreText(format(maximum), style: label),
        Semantics(
          container: true,
          image: !adjustable,
          slider: adjustable,
          label: description,
          value: adjustable ? reading(index) : null,
          increasedValue: adjustable && index < steps
              ? reading(index + 1)
              : null,
          decreasedValue: adjustable && index > 0 ? reading(index - 1) : null,
          onIncrease: adjustable && index < steps
              ? () => onSelect!((index + 1) / steps)
              : null,
          onDecrease: adjustable && index > 0
              ? () => onSelect!((index - 1) / steps)
              : null,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              void select(Offset position) {
                if (width <= 16) return;
                onSelect?.call(
                  ((position.dx - 8) / (width - 16)).clamp(0.0, 1.0),
                );
              }

              // The entrance clips a retained plot, including dashed paths
              // and measured labels. The hit area stays available throughout.
              final drawing = CustomPaint(
                size: Size(width, width.clamp(162.0, 236.0)),
                painter: _PlotPainter(
                  this,
                  colors,
                  minimum,
                  maximum,
                  MediaQuery.textScalerOf(context),
                ),
              );
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: onSelect == null
                    ? null
                    : (e) => select(e.localPosition),
                onHorizontalDragUpdate: onSelect == null
                    ? null
                    : (e) => select(e.localPosition),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.sunken,
                    borderRadius: AppShape.field,
                    border: Border.all(color: adjustable ? colors.fieldBorder : colors.line),
                  ),
                  child: entrance == null
                      ? RepaintBoundary(child: drawing)
                      : ChartReveal(animation: entrance!, child: drawing),
                ),
              );
            },
          ),
        ),
        AyreText(format(minimum), style: label),
        AyreText(axis, style: label, textAlign: TextAlign.center),
        const SizedBox(height: AppSpace.xxs),
        for (final line in series)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 9, end: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    for (var i = 0; i < (line.dashed ? 3 : 1); i++)
                      ColoredBox(
                        color: line.color,
                        child: SizedBox(width: line.dashed ? 6 : 24, height: 3),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: AyreText(line.label, style: AppTypo.body(context.tokens)),
              ),
            ],
          ),
      ],
    );
  }
}

class _PlotPainter extends CustomPainter {
  const _PlotPainter(this.plot, this.colors, this.low, this.high, this.scaler);

  final TextScaler scaler;

  final RiskPlot plot;
  final LearnColors colors;
  final double low;
  final double high;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 16) return;
    final grid = (Offset.zero & size).deflate(8);
    final steps = plot.series.first.values.length - 1;
    double x(num index) => grid.left + grid.width * index / steps;
    double y(double value) =>
        grid.bottom - grid.height * (value - low) / (high - low);
    Offset point(Offset data) => Offset(x(data.dx), y(data.dy));

    final guide = Paint()..color = colors.line;
    for (var row = 0; row <= 4; row++) {
      final top = grid.top + grid.height * row / 4;
      canvas.drawLine(Offset(grid.left, top), Offset(grid.right, top), guide);
    }
    if (plot.highlightLoss && low < 0 && high > 0) {
      final above = Rect.fromLTRB(grid.left, grid.top, grid.right, y(0));
      canvas.drawRect(
        above,
        Paint()..color = colors.gain.withValues(alpha: .1),
      );
      final below = Rect.fromLTRB(grid.left, y(0), grid.right, grid.bottom);
      canvas.drawRect(
        below,
        Paint()..color = colors.loss.withValues(alpha: .1),
      );
      canvas.save();
      canvas.clipRect(below);
      final hatch = Paint()..color = colors.loss.withValues(alpha: .24);
      for (var i = below.left; i <= below.right + below.height; i += 10) {
        canvas.drawLine(
          Offset(i, below.top),
          Offset(i - below.height, below.bottom),
          hatch,
        );
      }
      canvas.restore();
    }
    if (low <= 0 && high >= 0) {
      canvas.drawLine(
        Offset(grid.left, y(0)),
        Offset(grid.right, y(0)),
        Paint()..color = colors.muted,
      );
    }

    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, 0, x(plot.reveal * steps) + 2, size.height),
    );
    for (final line in plot.series) {
      final path = Path()..moveTo(x(0), y(line.values.first));
      for (var i = 1; i <= steps; i++) {
        path.lineTo(x(i), y(line.values[i]));
      }
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.7
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = line.color;
      if (line.dashed) {
        for (final metric in path.computeMetrics()) {
          for (var start = 0.0; start < metric.length; start += 11) {
            canvas.drawPath(metric.extractPath(start, start + 5), stroke);
          }
        }
      } else {
        canvas.drawPath(path, stroke);
      }
    }

    canvas.restore();

    if (plot.cursor case final cursor?) {
      final index = (cursor * steps).round();
      final pos = x(index);
      canvas.drawLine(
        Offset(pos, grid.top),
        Offset(pos, grid.bottom),
        Paint()..color = colors.muted,
      );
      for (final line in plot.series) {
        final marker = Offset(pos, y(line.values[index]));
        canvas.drawCircle(marker, 6, Paint()..color = colors.paper);
        canvas.drawCircle(marker, 4, Paint()..color = line.color);
      }
    }

    if (plot.drop case final drop?) {
      final peak = Offset(x(drop.period), y(drop.peak));
      final trough = Offset(x(drop.period), y(drop.trough));
      final pen = Paint()
        ..color = colors.loss
        ..strokeWidth = 2;
      canvas.drawLine(Offset(x(drop.period - 1), peak.dy), peak, pen);
      canvas.drawLine(peak, trough, pen);
      if (peak.dy + 8 < trough.dy) {
        canvas.drawLine(trough - const Offset(4, 6), trough, pen);
        canvas.drawLine(trough - const Offset(-4, 6), trough, pen);
      }

      if (drop.peak > drop.trough && drop.trough > 0) {
        final amount = drop.peak - drop.trough;
        final down = (100 * amount / drop.peak).round();
        final up = (100 * amount / drop.trough).toStringAsFixed(1);
        // The dashed guide marks the old high. It is independent of the
        // observed path, which need not recover within these eight periods.
        final marker = Offset(x(drop.period + 1), peak.dy);
        pen
          ..color = colors.gain
          ..strokeWidth = 1.5;
        for (var dx = peak.dx; dx < grid.right; dx += 8) {
          canvas.drawLine(
            Offset(dx, peak.dy),
            Offset(math.min(dx + 4, grid.right), peak.dy),
            pen,
          );
        }
        canvas.drawCircle(marker, 5, pen);
        canvas.drawCircle(marker, 2.5, pen..color = colors.paper);
        void tag(String text, Color color, bool right) {
          final run = AyreText.layout(text, colors.meta.copyWith(color: color), scaler);
          final tp = TextPainter(
            text: run.span,
            textDirection: TextDirection.ltr,
            textScaler: run.scaler,
          )..layout();
          // The same figures are always shown in the full-size key below.
          final left = right ? peak.dx + 8 : peak.dx - tp.width - 8;
          if (left - 3 >= grid.left &&
              left + tp.width + 3 <= grid.right &&
              tp.height + 8 <= grid.height) {
            final top = ((peak.dy + trough.dy - tp.height) / 2).clamp(
              grid.top,
              grid.bottom - tp.height,
            );
            final rect = Rect.fromLTWH(
              left,
              top,
              tp.width,
              tp.height,
            ).inflate(3);
            canvas.drawRRect(
              RRect.fromRectAndRadius(rect, const Radius.circular(5)),
              Paint()..color = colors.paper,
            );
            tp.paint(canvas, Offset(left, top));
          }
          tp.dispose();
        }

        tag('↓ −$down%', colors.loss, false);
        tag('↑ +$up% to recover', colors.gain, true);
      }
    }
    if (plot.square case final square?) {
      final p = point(square);
      final pen = Paint()..color = colors.ink;
      for (var i = grid.top; i < p.dy; i += 6) {
        canvas.drawLine(Offset(p.dx, i), Offset(p.dx, i + 3), pen);
      }
      canvas.drawRect(Rect.fromCenter(center: p, width: 10, height: 10), pen);
    }
    if (plot.diamond case final diamond?) {
      final p = point(diamond);
      final rhombus = Path()
        ..moveTo(p.dx, p.dy - 7)
        ..relativeLineTo(7, 7)
        ..relativeLineTo(-7, 7)
        ..relativeLineTo(-7, -7)
        ..close();
      canvas.drawPath(rhombus, Paint()..color = colors.ink);
    }
  }

  @override
  bool shouldRepaint(_PlotPainter oldDelegate) =>
      oldDelegate.plot != plot ||
      oldDelegate.colors != colors ||
      oldDelegate.scaler != scaler;
}

class RiskResult extends StatelessWidget {
  const RiskResult(this.label, this.value, {super.key, this.roll = true});

  final String label;
  final String value;
  final bool roll;

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.xxs,
      children: [
        AyreText(label, style: colors.kicker),
        LayoutBuilder(
          builder: (context, constraints) {
            final style = AppTypo.ticker(
              fontSize: 30,
              fontWeight: FontWeight.w700,
            );
            return Figure(
              value,
              color: colors.ink,
              fontWeight: FontWeight.w700,
              fontSize: 30,
              roll:
                  roll &&
                  !MediaQuery.disableAnimationsOf(context) &&
                  singleLineTextWidth(context, value, style) < constraints.maxWidth,
            );
          },
        ),
      ],
    );
  }
}

class RiskControls extends StatelessWidget {
  const RiskControls({super.key, required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LearnDisclosure(
    title: label,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.sm,
      children: children,
    ),
  );
}

/// Pixel coordinates match the centres of the three independently movable
/// handles. Keep even a very thin band visible by painting its boundary last.
class PriceLadderPainter extends CustomPainter {
  const PriceLadderPainter({
    required this.stop,
    required this.entry,
    required this.exit,
    required this.active,
    required this.colors,
  });

  final double stop;
  final double entry;
  final double exit;
  final int active;
  final LearnColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint();
    canvas.drawRect(Offset.zero & size, pen..color = colors.sunken);
    // Mark gain and loss distances on opposite edges, with a dashed loss
    // band so a colour-blind reader can distinguish them at a glance.
    pen.strokeWidth = 4;
    canvas.drawLine(
      Offset(size.width - 2, exit),
      Offset(size.width - 2, entry),
      pen..color = colors.gain,
    );
    for (double y = entry; y < stop; y += 9) {
      canvas.drawLine(
        Offset(2, y),
        Offset(2, math.min(y + 5, stop)),
        pen..color = colors.loss,
      );
    }
    pen.strokeWidth = 1;
    for (var i = 0; i <= 20; i++) {
      final y = 30 + (size.height - 60) * i / 20;
      canvas.drawLine(
        Offset(0, y),
        Offset(i % 5 == 0 ? 11 : 5, y),
        pen..color = colors.muted,
      );
    }
    for (final (index, y) in [stop, entry, exit].indexed) {
      pen
        ..strokeWidth = index == active ? 2.5 : 1.3
        ..color = [colors.loss, colors.ink, colors.gain][index];
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
  }

  @override
  bool shouldRepaint(PriceLadderPainter old) =>
      old.stop != stop ||
      old.entry != entry ||
      old.exit != exit ||
      old.active != active ||
      old.colors != colors;
}
