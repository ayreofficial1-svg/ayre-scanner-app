import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'responsive.dart';

/// A semicircle showing entry's position between the stop loss and target.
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
  static const _targetLabel = 'Target';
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
    final targetWidth = singleLineTextWidth(context, _targetLabel, labelStyle);
    final preferredLabelWidth = math.max(
      targetWidth,
      singleLineTextWidth(context, _stopLabel, labelStyle),
    );

    return Semantics(
      label:
          '$_stopLabel on the left. $_targetLabel on the right. '
          'The entry is $percent percent of the way from the stop loss to the target.',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wrapLabels = preferredLabelWidth > constraints.maxWidth * 0.42;
          final labelWidth = wrapLabels
              ? math.min(
                  targetWidth,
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
                        endpointLabel(
                          _stopLabel,
                          t.isDark ? widget.riskColor : t.negativeText,
                        ),
                        endpointLabel(
                          _targetLabel,
                          t.isDark ? widget.rewardColor : t.positiveText,
                        ),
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
    final dark = tokens.isDark;
    if (dark) {
      // Warm the centre behind the needle. The outside blends into the card.
      final interior = RadialGradient(
        colors: [tokens.surfaceRaised, tokens.surface],
      ).createShader(arc);
      canvas.drawArc(arc, math.pi, sweep, true, Paint()..shader = interior);
    }

    final reveal = _arcCurve.transform(animation.value);
    final split = sweep * position;
    final gap = math.min(1.5 / radius, math.min(split, sweep - split) / 2);
    final cap = stroke / 2 / radius;
    // Anchor the contact shadow at the inner edge of the stroke. Keeping
    // it inside each sector leaves the split and the needle unobscured.
    final shadowBounds = arc.deflate(math.min(stroke / 2, radius / 2));
    final shadowBase = dark ? tokens.background : tokens.shadowColor;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      arc,
      math.pi,
      sweep,
      false,
      paint..color = tokens.surfaceRaised,
    );

    void drawSegment(double from, double to, Color color) {
      final end = math.min(to, sweep * reveal);
      final span = end - from;
      if (span <= 0) return;

      // A narrow shaded edge fades into a softer cast of the segment's
      // colour. A single radial shader follows the reveal without a blur pass.
      final contact = Color.lerp(color, shadowBase, dark ? .55 : .25)!;
      final shadow = RadialGradient(
        colors: [
          color.withValues(alpha: 0),
          color.withValues(alpha: dark ? .05 : .065),
          color.withValues(alpha: dark ? .16 : .185),
          color.withValues(alpha: dark ? .20 : .23),
          contact.withValues(alpha: .31),
        ],
        stops: const [.54, .70, .89, .96, 1],
      ).createShader(shadowBounds);
      canvas.drawArc(arc, math.pi + from, span, true, Paint()..shader = shadow);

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

    // Reveal the ivory divider in the gap, without shifting either endpoint.
    final divider = math.min(2 * gap, sweep * reveal - (split - gap));
    if (dark && divider > 0) {
      canvas.drawArc(
        arc,
        math.pi + split - gap,
        divider,
        false,
        paint
          ..strokeCap = StrokeCap.butt
          ..color = tokens.textPrimary,
      );
    }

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
