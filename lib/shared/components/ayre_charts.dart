// The progress ring used by Learn.
//
// Hand-painted arc, not a chart package. It uses `_ArcGeometry` below rather
// than re-deriving cap compensation, because getting that wrong is invisible
// in code review and obvious on screen.
//
// It draws on over `AppMotion.chartDraw` and snaps to its final state under
// reduced motion. It never carries meaning in colour alone: the ring labels
// its percentage.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/formatting/figure.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

// ─── Shared arc geometry ───────────────────────────────────────────────────

/// Round stroke caps and inter-segment gaps both eat into the arc a segment
/// actually occupies, and they do it in *pixels* while an arc is drawn in
/// *radians* — so the conversion depends on the radius and has to happen once,
/// here, rather than being eyeballed per painter.
///
/// A round cap extends half the stroke width past each end of the arc, so an
/// arc drawn at its nominal sweep is visually `strokeWidth` longer than it
/// should be and its neighbour's gap disappears. Both ends are pulled in by
/// the cap allowance plus half the gap.
class _ArcGeometry {
  const _ArcGeometry(this.radius, this.strokeWidth);

  final double radius;
  final double strokeWidth;

  /// Radians consumed by one round cap.
  double get capRadians => radius <= 0 ? 0 : (strokeWidth / 2) / radius;

  /// Radians consumed by a [gapPixels]-wide gap at this radius.
  double gapRadians(double gapPixels) => radius <= 0 ? 0 : gapPixels / radius;

  /// The sweep actually painted for a segment nominally [sweep] wide, once a
  /// cap at each end and half a gap at each end are taken out. Returns null
  /// when the segment is too small to survive that — a 0.4% slice cannot be
  /// drawn with round caps and a gap, and drawing it anyway produces a
  /// backwards arc, not a tiny one.
  double? inset(double sweep, double gapPixels) {
    final trimmed = sweep - gapRadians(gapPixels) - capRadians * 2;
    return trimmed <= 0 ? null : trimmed;
  }
}

/// Pass the clock straight to a clipper or painter. Labels, legends and
/// chart geometry need no widget rebuilds while a drawing enters.
class ChartDrawOn extends StatefulWidget {
  const ChartDrawOn({super.key, required this.builder});

  final Widget Function(BuildContext context, Animation<double> progress) builder;

  @override
  State<ChartDrawOn> createState() => _ChartDrawOnState();
}

class _ChartDrawOnState extends State<ChartDrawOn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final _progress = _controller.drive(CurveTween(curve: AppMotion.ease));
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.chartDraw,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _controller.value = 1;
    } else if (!_started) {
      _controller.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: widget.builder(context, _progress));
}

/// Cache the complete illustration and move a single hard-edged clip over
/// it. Release the clip at completion so edge markers can extend past it.
class ChartReveal extends StatusTransitionWidget {
  const ChartReveal({super.key, required super.animation, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    clipBehavior: animation.isCompleted ? Clip.none : Clip.hardEdge,
    clipper: _RevealClip(animation),
    child: RepaintBoundary(child: child),
  );
}

class _RevealClip extends CustomClipper<Rect> {
  _RevealClip(this.progress) : super(reclip: progress);

  final Animation<double> progress;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress.value, size.height);

  @override
  bool shouldReclip(_RevealClip oldClipper) {
    return oldClipper.progress != progress;
  }
}

// ─── ProgressRing ──────────────────────────────────────────────────────────

/// Circular course progress uses the same accent at every percentage.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.thickness = 6,
    this.label,
    this.showPercent = true,
  });

  /// 0..1.
  final double value;
  final double size;
  final double thickness;

  /// Replaces the centred percentage entirely (e.g. a check glyph on
  /// completion, a lesson count).
  final Widget? label;

  final bool showPercent;

  double diameterOf(BuildContext context) {
    if (!showPercent || label != null) return size;

    final metrics = measureText(
      context,
      '100%',
      AppTypo.num(
        fontSize: size * 0.24,
        fontWeight: FontWeight.w600,
        height: 1,
      ),
    );
    final diagonal = math.sqrt(
      metrics.width * metrics.width + metrics.height * metrics.height,
    );
    return math.max(size, diagonal + 2 * (thickness + 2));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final clamped = value.clamp(0.0, 1.0);
    final fill = t.progress;

    final caption =
        label ??
        (showPercent
            ? CountUpFigure(
                value: clamped * 100,
                format: (v) => '${v.round()}%',
                fontSize: size * 0.24,
                fontWeight: FontWeight.w600,
                color: t.textPrimary,
                textAlign: TextAlign.center,
                semanticsLabel: '${(clamped * 100).round()} percent complete',
              )
            : null);
    final preferredDiameter = diameterOf(context);

    final chart = LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(preferredDiameter, constraints.maxWidth);
        final fitsInside = diameter >= preferredDiameter;
        final ring = SizedBox.square(
          dimension: diameter,
          child: ChartDrawOn(
            builder: (context, progress) => CustomPaint(
              painter: _RingPainter(
                fraction: clamped,
                progress: progress,
                fill: fill,
                track: t.surfaceRaised,
                thickness: thickness,
              ),
              child: fitsInside ? Center(child: caption) : null,
            ),
          ),
        );
        if (fitsInside || caption == null) return ring;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ring,
            const SizedBox(height: AppSpace.xxs),
            caption,
          ],
        );
      },
    );
    // The percentage caption already speaks the final value. Icon-only rings
    // need the same information independently of their colour and animation.
    if (showPercent && label == null) return chart;
    return Semantics(
      value: '${(clamped * 100).round()} percent complete',
      child: chart,
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fraction,
    required this.progress,
    required this.fill,
    required this.track,
    required this.thickness,
  }) : super(repaint: progress);

  final double fraction;
  final Animation<double> progress;
  final Color fill;
  final Color track;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (math.min(size.width, size.height) - thickness) / 2;
    if (radius <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness,
    );

    final value = fraction * progress.value;
    if (value <= 0) return;
    final geo = _ArcGeometry(radius, thickness);
    // A full ring closes on itself, so it needs no cap allowance; a partial
    // one is pulled in by half a cap at each end so the round ends land where
    // the value says they should rather than overshooting it.
    final full = value >= 0.999;
    final sweep = full
        ? 2 * math.pi
        : math.max(0.0, 2 * math.pi * value - geo.capRadians * 2);
    if (sweep <= 0) {
      // A very small share can't accommodate two full round caps. Grow a
      // single cap within its true angular span until the arc takes over.
      final halfAngle = math.pi * value;
      final midpoint = center +
          Offset(math.sin(halfAngle), -math.cos(halfAngle)) * radius;
      canvas.drawCircle(
        midpoint,
        radius * math.sin(halfAngle),
        Paint()..color = fill,
      );
      return;
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2 + (full ? 0 : geo.capRadians),
      sweep,
      false,
      Paint()
        ..color = fill
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = full ? StrokeCap.butt : StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) {
    return old.fraction != fraction ||
        old.progress != progress ||
        old.fill != fill ||
        old.track != track ||
        old.thickness != thickness;
  }
}
