import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'responsive.dart';

/// A semicircle showing entry's position between the stop loss and exit price.
class RecommendationRangeGauge extends StatefulWidget {
  const RecommendationRangeGauge({
    super.key,
    required this.position,
    required this.riskColor,
    required this.rewardColor,
    required this.animate,
  });

  final double position;
  final Color riskColor;
  final Color rewardColor;
  final bool animate;

  @override
  State<RecommendationRangeGauge> createState() => _RangeGaugeState();
}

class _RangeGaugeState extends State<RecommendationRangeGauge>
    with SingleTickerProviderStateMixin {
  static const _maxRadius = 102.0;
  static const _exitLabel = 'Exit price';
  static const _stopLabel = 'Stop loss';

  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.rangeDraw + AppMotion.controlChange,
  );
  late final _labelOpacity = _controller.drive(
    CurveTween(curve: const Interval(0.42, 1, curve: AppMotion.ease)),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (!_started) {
      _started = true;
      if (widget.animate && !reduced) {
        _controller.forward();
        return;
      }
    }
    if (reduced || !widget.animate || !_controller.isAnimating) {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(RecommendationRangeGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.animate && oldWidget.animate) _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final percent = (widget.position * 100).round();
    final labelStyle = AppTypo.bodyStrong(t).copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w800,
    );
    final preferredLabelWidth = math.max(
      singleLineTextWidth(context, _exitLabel, labelStyle),
      singleLineTextWidth(context, _stopLabel, labelStyle),
    );
    final wrappedLabelWidth = singleLineTextWidth(
      context,
      'price',
      labelStyle,
    );

    return Semantics(
      label:
          '$_stopLabel on the left. $_exitLabel on the right. '
          'The entry is $percent percent of the way from the stop loss to the exit price.',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wrapLabels = preferredLabelWidth > constraints.maxWidth * 0.42;
          final labelWidth = wrapLabels
              ? math.min(
                  wrappedLabelWidth,
                  math.max(0.0, (constraints.maxWidth - AppSpace.s8) / 2),
                )
              : preferredLabelWidth;
          final radius = math.min(
            _maxRadius,
            (constraints.maxWidth - labelWidth) / 2,
          );

          Widget endpointLabel(String label, Color color) => SizedBox(
            width: labelWidth,
            child: Text(
              wrapLabels ? label.replaceFirst(' ', '\n') : label,
              style: labelStyle.copyWith(color: color),
              textAlign: TextAlign.center,
            ),
          );

          // The arc spans the distance between the two label centers.
          return Center(
            child: SizedBox(
              width: 2 * radius + labelWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: radius + _RangeGaugePainter.stroke,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _RangeGaugePainter(
                          position: widget.position,
                          animation: _controller,
                          tokens: t,
                          riskColor: widget.riskColor,
                          rewardColor: widget.rewardColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s8),
                  FadeTransition(
                    opacity: _labelOpacity,
                    child: Row(
                      textDirection: TextDirection.ltr,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        endpointLabel(_stopLabel, t.negativeText),
                        endpointLabel(_exitLabel, t.positiveText),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RangeGaugePainter extends CustomPainter {
  _RangeGaugePainter({
    required this.position,
    required this.animation,
    required this.tokens,
    required this.riskColor,
    required this.rewardColor,
  }) : super(repaint: animation);

  static const stroke = 10.0;
  static const _arcCurve = Interval(0, 0.78, curve: AppMotion.ease);
  static const _needleCurve = Interval(0.18, 1, curve: AppMotion.easeInOut);
  static const _needleFade = Interval(0.18, 0.48, curve: AppMotion.ease);

  final double position;
  final Animation<double> animation;
  final AppThemeTokens tokens;
  final Color riskColor;
  final Color rewardColor;

  @override
  void paint(Canvas canvas, Size size) {
    const sweep = math.pi;
    final center = Offset(size.width / 2, size.height - stroke / 2);
    final radius = size.height - stroke;
    if (radius <= 0) return;

    final arc = Rect.fromCircle(center: center, radius: radius);
    final reveal = _arcCurve.transform(animation.value);
    final split = sweep * position;
    final gap = math.min(1.5 / radius, math.min(split, sweep - split) / 2);
    final cap = stroke / 2 / radius;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arc, math.pi, sweep, false, paint..color = tokens.surfaceRaised);

    void drawSegment(double from, double to, Color color) {
      final end = math.min(to, sweep * reveal);
      final span = end - from;
      if (span <= 0) return;
      final round = span > 2 * cap;
      final startInset = round && from > 0 ? cap : 0.0;
      final endInset = round && end < sweep ? cap : 0.0;
      canvas.drawArc(
        arc,
        math.pi + from + startInset,
        span - startInset - endInset,
        false,
        paint
          ..color = color
          ..strokeCap = round ? StrokeCap.round : StrokeCap.butt,
      );
    }

    drawSegment(0, split - gap, riskColor);
    drawSegment(split + gap, sweep, rewardColor);

    final needleProgress = _needleCurve.transform(animation.value);
    final needleColor = tokens.textPrimary.withValues(
      alpha: _needleFade.transform(animation.value),
    );
    final angle = math.pi + split * needleProgress;
    final direction = Offset(math.cos(angle), math.sin(angle));
    final length = math.min(20.0, radius * 0.25);
    final tip = center + direction * (length * 1.4);
    final base = tip - direction * length;
    final wing = Offset(-direction.dy, direction.dx) * (length * 0.25);
    final notch = base + direction * (length * 0.26);
    final pointer = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base.dx + wing.dx, base.dy + wing.dy)
      ..lineTo(notch.dx, notch.dy)
      ..lineTo(base.dx - wing.dx, base.dy - wing.dy)
      ..close();
    canvas.drawPath(pointer, Paint()..color = needleColor);
  }

  @override
  bool shouldRepaint(_RangeGaugePainter old) =>
      position != old.position ||
      animation != old.animation ||
      riskColor != old.riskColor ||
      rewardColor != old.rewardColor ||
      tokens != old.tokens;
}
