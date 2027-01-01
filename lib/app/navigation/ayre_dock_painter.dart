part of 'ayre_bottom_nav.dart';

/// Keyframes sampled every 50ms from the approved four-tab preview. The
/// crest travels horizontally, but each disc grows and fades in its own slot.
abstract final class _DockMotion {
  static const travel = <double>[
    0,
    .03,
    .082,
    .13,
    .25,
    .38,
    .65,
    .76,
    .88,
    .94,
    .968,
    .982,
    .99,
    .996,
    1,
  ];
  static const home = <double>[
    0,
    .005,
    .03,
    .08,
    .14,
    .25,
    .4,
    .52,
    .67,
    .82,
    .9,
    .94,
    .978,
    .997,
    1,
  ];
  static const lift = <double>[
    0,
    .001,
    .012,
    .04,
    .1,
    .21,
    .42,
    .64,
    .83,
    .93,
    .98,
    .998,
    1,
  ];
  static const grow = <double>[
    0,
    .016,
    .06,
    .12,
    .18,
    .36,
    .52,
    .64,
    .76,
    .86,
    .92,
    .98,
    .99,
    1,
  ];
  static const appear = <double>[0, .04, .14, .3, .52, .90, 1];
  static const shrink = <double>[1, .98, .94, .88, .82, .72];
  static const fade = <double>[1, .91, .7, .39, .17, 0];

  // Monotone interpolation keeps the disc inside its radius at any frame rate.
  static double sample(List<double> values, double ms) {
    if (ms <= 0) return values.first;
    final step = ms / 50;
    final i = step.floor();
    if (i >= values.length - 1) return values.last;
    double slope(int j) {
      if (j == 0 || j == values.length - 1) return 0;
      final a = values[j] - values[j - 1];
      final b = values[j + 1] - values[j];
      return a * b <= 0 ? 0 : 2 * a * b / (a + b);
    }

    final p = step - i;
    final q = 1 - p;
    return mix(values[i], values[i + 1], p * p * (1 + 2 * q)) +
        p * q * (q * slope(i) - p * slope(i + 1));
  }

  static double mix(double a, double b, double t) => a + (b - a) * t;

  static double ease(double ms, int start, int end) {
    final t = ((ms - start) / (end - start)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  static double label(double ms, double from, bool selected) {
    if (!selected) return from * (1 - ease(ms, 0, 90));
    // Let the wave start moving, then rise and fade in over 180ms.
    final t = ((ms - 140) / 180).clamp(0.0, 1.0);
    final remaining = 1 - t;
    return mix(from, 1, 1 - remaining * remaining * remaining);
  }
}

typedef _TabPose = ({
  double size,
  double opacity,
  double lift,
  double label,
  double outline,
  double traceMs,
});

class _DockFrame {
  const _DockFrame(this.position, this.tabs);

  final double position;
  final List<_TabPose> tabs;

  static const _idle = (
    size: 0.0,
    opacity: 0.0,
    lift: 0.0,
    label: 0.0,
    outline: 1.0,
    traceMs: 0.0,
  );
  static const _active = (
    size: 1.0,
    opacity: 1.0,
    lift: 1.0,
    label: 1.0,
    outline: 1.0,
    traceMs: 0.0,
  );

  factory _DockFrame.rest(int index) => _DockFrame(index.toDouble(), [
    for (var i = 0; i < kNavDestinations.length; i++)
      i == index ? _active : _idle,
  ]);

  _DockFrame at(int selected, double progress) {
    if (progress == 1) return _DockFrame.rest(selected);
    if (progress == 0) return this;
    final ms = progress * AppMotion.dockSelection.inMilliseconds;
    final target = kNavDestinations[selected].glyph;
    final travel = target == AyreGlyph.home
        ? _DockMotion.home
        : _DockMotion.travel;
    final fraction = _DockMotion.sample(travel, ms);
    final erase = switch (target) {
      AyreGlyph.home => _DockMotion.ease(ms, 390, 560),
      AyreGlyph.learn => _DockMotion.ease(ms, 0, 140),
      _ => _DockMotion.ease(ms, 70, 260),
    };
    final current = tabs[selected];
    final incoming = (
      size: _DockMotion.mix(
        current.size,
        1,
        _DockMotion.sample(_DockMotion.grow, ms),
      ),
      opacity: _DockMotion.mix(
        current.opacity,
        1,
        _DockMotion.sample(_DockMotion.appear, ms),
      ),
      lift: _DockMotion.mix(
        current.lift,
        1,
        _DockMotion.sample(_DockMotion.lift, ms),
      ),
      label: _DockMotion.label(ms, current.label, true),
      outline: 1 - erase,
      traceMs: ms,
    );
    return _DockFrame(
      _DockMotion.mix(position, selected.toDouble(), fraction),
      [
        for (var i = 0; i < tabs.length; i++)
          if (i == selected) incoming else _release(tabs[i], ms),
      ],
    );
  }

  static _TabPose _release(_TabPose old, double ms) {
    if (ms >= 510 || old == _idle) return _idle;
    return (
      size: ms >= 250
          ? 0.0
          : old.size * _DockMotion.sample(_DockMotion.shrink, ms),
      opacity: old.opacity * _DockMotion.sample(_DockMotion.fade, ms),
      lift: old.lift * (1 - _DockMotion.ease(ms, 75, 510)),
      label: _DockMotion.label(ms, old.label, false),
      outline: _DockMotion.mix(old.outline, 1, _DockMotion.ease(ms, 0, 155)),
      traceMs: old.traceMs,
    );
  }
}

class _DockPainter extends CustomPainter {
  _DockPainter({
    required this.wave,
    required this.timeline,
    required this.start,
    required this.selected,
    required this.dock,
    required this.safe,
    required this.rtl,
    required this.highContrast,
    required this.surface,
    required this.ink,
    required this.dash,
  }) : super(repaint: timeline);

  final Path wave;
  final Animation<double> timeline;
  final _DockFrame start;
  final int selected;
  final AyreDockLayout dock;
  final EdgeInsets safe;
  final bool rtl;
  final bool highContrast;
  final Color surface;
  final Color ink;
  final Color dash;

  // The outer shoulders tighten near the screen edges. Only the position of
  // the crest changes, so the bar never resizes or shifts the content above it.
  void _shapeWave(double x, double width, double height) {
    const y = AyreNavMetrics.crestHeight;
    final left = math.min(124.0, x);
    final right = math.min(124.0, width - x);
    wave
      ..reset()
      ..moveTo(0, y)
      ..lineTo(x - left, y)
      ..cubicTo(
        x - left + math.max(7, left - 72),
        y,
        x - math.min(52, left * .72),
        0,
        x,
        0,
      )
      ..cubicTo(
        x + math.min(52, right * .72),
        0,
        x + right - math.max(7, right - 72),
        y,
        x + right,
        y,
      )
      ..lineTo(width, y)
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
  }

  // The exposed page beside the crest still receives scroll gestures.
  @override
  bool hitTest(Offset position) => wave.contains(position / dock.scale);

  @override
  void paint(Canvas canvas, Size size) {
    final frame = start.at(selected, timeline.value);
    final available = size.width - safe.horizontal;
    final width = math.min(available, dock.width);
    if (width <= 0) return;
    final scale = dock.scale;
    final left = safe.left + (available - width) / 2;
    final step = width / kNavDestinations.length;
    double center(num i) =>
        (left + (rtl ? width - (i + .5) * step : (i + .5) * step)) / scale;

    canvas.save();
    canvas.scale(scale);
    final crest = center(frame.position);
    _shapeWave(crest, size.width / scale, size.height / scale);
    canvas.drawPath(wave, Paint()..color = surface);
    // Stay halfway between the crest and the resting disc. The dash travels
    // with the wave, keeping the same 8 × 2 logical pixels at every width.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(crest, 12.75),
          width: 8 / scale,
          height: 2 / scale,
        ),
        Radius.circular(1 / scale),
      ),
      Paint()..color = dash,
    );
    // On a quick reversal, the previous disc can still be fading as the
    // crest passes it. Keep every stroke on the forest surface.
    if (timeline.value < 1) canvas.clipPath(wave);
    final idleOffset = AyreNavMetrics.dockLabelSpace(dock) / (2 * scale);
    for (var i = 0; i < frame.tabs.length; i++) {
      final pose = frame.tabs[i];
      final x = center(i);
      final discY = 105.5 - 30 * pose.size;
      final radius = 50 * pose.size;
      if (pose.opacity > 0) {
        canvas.drawCircle(
          Offset(x, discY),
          radius,
          Paint()
            ..color = AppThemeTokens.dockSelection.withValues(
              alpha: pose.opacity,
            ),
        );
      }
      canvas.save();
      final glyphY = 93.5 - 17 * pose.lift + idleOffset * (1 - pose.lift);
      canvas.translate(x, glyphY);
      final glyph = _DockGlyphs.icons[kNavDestinations[i].glyph]!;
      // As the disc grows across an icon, invert only the strokes it covers.
      // Skip clipping for idle icons and fully enclosed glyphs (34 unit radius).
      if (pose.opacity < .42) {
        _drawGlyph(canvas, glyph, pose, ink);
      } else if (radius >= 34 + (discY - glyphY).abs()) {
        _drawGlyph(canvas, glyph, pose, surface);
      } else {
        final disc = Path()
          ..addOval(
            Rect.fromCircle(center: Offset(0, discY - glyphY), radius: radius),
          );
        final outside = Path.from(disc)
          ..fillType = PathFillType.evenOdd
          ..addRect(const Rect.fromLTRB(-34, -34, 34, 34));
        canvas.save();
        canvas.clipPath(outside);
        _drawGlyph(canvas, glyph, pose, ink);
        canvas.restore();
        canvas.clipPath(disc);
        _drawGlyph(canvas, glyph, pose, surface);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  void _drawGlyph(
    Canvas canvas,
    _DockGlyphs glyph,
    _TabPose pose,
    Color color,
  ) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = highContrast ? 4 : 3;
    final outline = highContrast ? math.max(.65, pose.outline) : pose.outline;
    if (outline > 0) {
      stroke.color = color.withValues(alpha: outline);
      canvas.drawPath(glyph.path, stroke);
    }
    if (outline < 1) {
      stroke.color = color;
      glyph.trace(canvas, stroke, pose.traceMs);
    }
  }

  @override
  bool shouldRepaint(_DockPainter old) =>
      old.start != start ||
      old.selected != selected ||
      old.timeline != timeline ||
      old.dock != dock ||
      old.safe != safe ||
      old.rtl != rtl ||
      old.highContrast != highContrast ||
      old.surface != surface ||
      old.ink != ink ||
      old.dash != dash;
}

/// Each contour has its own start and finish, e.g. the bars follow the
/// Reports outline. Cache the measured paths instead of measuring every tick.
class _DockGlyphs {
  _DockGlyphs(this.path, this.progress);
  final Path path;
  final double Function(double ms, int contour) progress;
  late final _contours = path.computeMetrics().toList();

  void trace(Canvas canvas, Paint stroke, double ms) {
    for (var i = 0; i < _contours.length; i++) {
      final amount = progress(ms, i);
      if (amount <= 0) continue;
      final line = _contours[i];
      canvas.drawPath(line.extractPath(0, line.length * amount), stroke);
    }
  }

  static final icons = {
    AyreGlyph.home: _DockGlyphs(
      Path()
        ..moveTo(0, -21)
        ..lineTo(20, -5)
        ..quadraticBezierTo(22, -3, 22, 0)
        ..lineTo(22, 16)
        ..quadraticBezierTo(22, 21, 17, 21)
        ..lineTo(7, 21)
        ..lineTo(7, 7)
        ..quadraticBezierTo(7, 4, 4, 4)
        ..lineTo(-4, 4)
        ..quadraticBezierTo(-7, 4, -7, 7)
        ..lineTo(-7, 21)
        ..lineTo(-17, 21)
        ..quadraticBezierTo(-22, 21, -22, 16)
        ..lineTo(-22, 0)
        ..quadraticBezierTo(-22, -3, -20, -5)
        ..close(),
      (ms, _) => _DockMotion.sample(const [
        0,
        .014,
        .031,
        .063,
        .102,
        .156,
        .24,
        .38,
        .61,
        .75,
        .835,
        .92,
        .96,
        .987,
        1,
      ], ms - 200),
    ),
    AyreGlyph.report: _DockGlyphs(
      Path()
        ..moveTo(-10, -22)
        ..lineTo(18, -22)
        ..quadraticBezierTo(22, -22, 22, -18)
        ..lineTo(22, 18)
        ..quadraticBezierTo(22, 22, 18, 22)
        ..lineTo(-18, 22)
        ..quadraticBezierTo(-22, 22, -22, 18)
        ..lineTo(-22, -18)
        ..quadraticBezierTo(-22, -22, -18, -22)
        ..close()
        ..moveTo(-11, 11)
        ..lineTo(-11, 3)
        ..moveTo(0, 11)
        ..lineTo(0, -11)
        ..moveTo(11, 11)
        ..lineTo(11, -4),
      (ms, i) => i == 0
          ? _DockMotion.sample(const [
              0,
              .003,
              .01,
              .02,
              .04,
              .06,
              .1,
              .15,
              .2,
              .29,
              .42,
              .57,
              .68,
              .78,
              .87,
              .925,
              .96,
              .98,
              .994,
              1,
            ], ms)
          : _DockMotion.ease(ms, 180 + i * 85, 530 + i * 100),
    ),
    AyreGlyph.learn: _DockGlyphs(
      Path()
        ..moveTo(0, -13)
        ..quadraticBezierTo(-10, -20, -23, -17)
        ..lineTo(-23, 15)
        ..quadraticBezierTo(-10, 12, 0, 19)
        ..moveTo(0, -13)
        ..quadraticBezierTo(10, -20, 23, -17)
        ..lineTo(23, 15)
        ..quadraticBezierTo(10, 12, 0, 19)
        ..moveTo(0, -13)
        ..lineTo(0, 19),
      (ms, i) => i == 2
          ? _DockMotion.ease(ms, 390, 860)
          : _DockMotion.sample(const [
              0,
              .01,
              .028,
              .06,
              .11,
              .17,
              .29,
              .42,
              .57,
              .72,
              .81,
              .89,
              .935,
              .97,
              .993,
              1,
            ], ms - 150),
    ),
    AyreGlyph.profile: _DockGlyphs(
      Path()
        ..arcTo(
          const Rect.fromLTWH(-10, -22, 20, 20),
          -math.pi / 2,
          math.pi,
          true,
        )
        ..arcTo(
          const Rect.fromLTWH(-10, -22, 20, 20),
          math.pi / 2,
          math.pi,
          false,
        )
        ..close()
        ..moveTo(-20, 20)
        ..cubicTo(-20, 1, 20, 1, 20, 20)
        ..close(),
      (ms, i) => i == 0
          ? _DockMotion.ease(ms, 110, 610)
          : _DockMotion.ease(ms, 300, 880),
    ),
  };
}
