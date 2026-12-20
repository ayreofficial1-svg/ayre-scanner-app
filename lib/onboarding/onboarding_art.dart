import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Three views of the same analyst's desk. The page supplies the narration
/// and controls the reveal, including the still frame for reduced motion.
class OnboardingArt extends StatelessWidget {
  const OnboardingArt({
    super.key,
    required this.index,
    required this.reveal,
  }) : assert(index >= 0 && index < 3);

  final int index;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _DeskPainter(index, reveal, context.tokens),
        ),
      ),
    ),
  );
}

Color _mix(Color a, Color b, double amount) => Color.lerp(a, b, amount)!;

/// Paper picks up a little of the ambient surface tone. The printed gain
/// and loss inks sit on that light paper in both themes.
class _Materials {
  _Materials(AppThemeTokens t)
    : paper = _mix(t.mast.ink, t.surfaceRaised, .22),
      ink = t.mast.fill,
      sage = t.mast.muted,
      saffron = t.notch,
      shade = Color.alphaBlend(t.scrim, t.mast.fill),
      gain = _mix(AppTheme.lightTokens.positive, t.mast.fill, .32),
      loss = _mix(AppTheme.lightTokens.negative, t.mast.fill, .22);

  final Color paper;
  final Color ink;
  final Color sage;
  final Color saffron;
  final Color shade;
  final Color gain;
  final Color loss;
  late final Color cloth = _mix(ink, sage, .28);
  late final Color rule = _mix(ink, paper, .57);
  late final Color edge = _mix(ink, paper, .78);
  late final Color vellum = _mix(paper, saffron, .065);
  late final Color brass = _mix(saffron, ink, .42);
  late final Color glint = _mix(saffron, paper, .58);
}

class _DeskPainter extends CustomPainter {
  _DeskPainter(this.index, this.reveal, this.tokens)
    : m = _Materials(tokens),
      super(repaint: reveal);

  final int index;
  final Animation<double> reveal;
  final AppThemeTokens tokens;
  final _Materials m;

  @override
  bool shouldRepaint(_DeskPainter old) =>
      old.index != index || old.reveal != reveal || old.tokens != tokens;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width / 360, size.height / 224);
    canvas.save();
    canvas.translate((size.width - 360 * scale) / 2, (size.height - 224 * scale) / 2);
    canvas.scale(scale);
    final progress = reveal.value.clamp(0.0, 1.0).toDouble();
    final settle = 1 - AppMotion.ease.transform(progress);
    _backdrop(canvas);
    switch (index) {
      case 0:
        _research(canvas, settle);
      case 1:
        _reports(canvas, settle);
      case 2:
        _book(canvas, settle);
    }
    canvas.restore();
  }

  Paint _fill(Color color) => Paint()..color = color;

  Paint _pen(Color color, double width) => _fill(color)
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;

  Paint _wash(
    Rect bounds,
    List<Color> colors, {
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
    List<double>? stops,
  }) => Paint()
    ..shader = LinearGradient(
      begin: begin,
      end: end,
      colors: colors,
      stops: stops,
    ).createShader(bounds);

  RRect _rounded(double x, double y, double w, double h, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

  void _shadow(Canvas c, Path shape, double depth) {
    c.save();
    c.translate(depth * .38, depth);
    c.drawPath(
      shape,
      _fill(m.shade.withValues(alpha: .42))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, depth * .78),
    );
    c.restore();
  }

  // Fine engraved construction arcs peek out from behind the paper.
  void _backdrop(Canvas c) {
    const center = Offset(180, 109);
    const turn = math.pi * 2;
    final halo = Rect.fromCircle(center: center, radius: 146);
    c.drawCircle(
      center,
      146,
      Paint()
        ..shader = RadialGradient(
          colors: [
            m.sage.withValues(alpha: .16),
            m.sage.withValues(alpha: 0),
          ],
        ).createShader(halo),
    );
    final hairline = _pen(m.sage.withValues(alpha: .22), 1);
    final ellipse = Rect.fromCenter(center: center, width: 313, height: 171);
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(-.18);
    c.translate(-center.dx, -center.dy);
    for (final start in [0.0, math.pi]) {
      c.drawArc(ellipse, start - .77, 1.23, false, hairline);
      c.drawArc(ellipse.deflate(7), start - .48, .68, false, hairline);
      for (var i = 0; i < 5; i++) {
        final angle = start + .55 + turn * i / 115;
        final dot = center + Offset(156.5 * math.cos(angle), 85.5 * math.sin(angle));
        c.drawCircle(dot, i == 4 ? 2.3 : 1.1, _fill(i == 4 ? m.saffron : m.cloth));
      }
    }
    c.restore();
  }

  // A woven ribbon, with the same V-cut and gold selvage in all three views.
  void _bookmark(Canvas c, double x, double y, double length, double angle) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    final ribbon = Path()
      ..moveTo(-9, 0)
      ..quadraticBezierTo(-9, -3, -6, -3)
      ..lineTo(6, -3)
      ..quadraticBezierTo(9, -3, 9, 0)
      ..lineTo(9, length)
      ..lineTo(0, length - 7)
      ..lineTo(-9, length)
      ..close();
    _shadow(c, ribbon, 2);
    c.drawPath(
      ribbon,
      _wash(
        ribbon.getBounds(),
        [m.brass, m.saffron, m.glint, m.saffron],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, .09, .16, .37],
      ),
    );
    for (final edge in [-6.5, 6.5]) {
      c.drawLine(Offset(edge, 2), Offset(edge, length - 5), _pen(m.glint, 1));
    }
    c.restore();
  }

  /// A die-cut sheet with a folded upper corner and a laminated edge.
  void _sheet(Canvas c, double w, double h, double fold) {
    final page = Path()
      ..moveTo(5, 0)
      ..lineTo(w - fold, 0)
      ..lineTo(w, fold)
      ..lineTo(w, h - 5)
      ..quadraticBezierTo(w, h, w - 5, h)
      ..lineTo(5, h)
      ..quadraticBezierTo(0, h, 0, h - 5)
      ..lineTo(0, 5)
      ..quadraticBezierTo(0, 0, 5, 0)
      ..close();
    _shadow(c, page, 5);
    c.drawPath(page.shift(const Offset(0, 3)), _fill(m.rule));
    c.drawPath(page.shift(const Offset(0, 1.5)), _fill(m.edge));
    c.drawPath(page, _wash(page.getBounds(), [m.paper, m.vellum, m.edge]));
    final corner = Path()
      ..moveTo(w - fold, 0)
      ..lineTo(w, fold)
      ..lineTo(w - fold + 4, fold)
      ..quadraticBezierTo(w - fold, fold, w - fold, fold - 4)
      ..close();
    _shadow(c, corner, 2);
    c.drawPath(corner, _wash(corner.getBounds(), [m.rule, m.paper]));
  }

  void _research(Canvas c, double settle) {
    c.save();
    c.translate(150, 110);
    c.rotate(.03);
    final folio = _rounded(-81, -82, 151, 175, 8);
    c.drawRRect(folio, _fill(m.cloth));
    c.drawRRect(folio.deflate(4), _pen(m.rule, 1));
    c.rotate(-.16);
    c.translate(-72, -87);
    _sheet(c, 144, 174, 21);
    _bookmark(c, 98, 0, 35, 0);
    c.drawRRect(_rounded(14, 18, 56, 6, 3), _fill(m.ink));
    c.drawRRect(_rounded(14, 30, 36, 3, 1.5), _fill(m.rule));
    _candles(c);
    for (var i = 0; i < 3; i++) {
      c.drawRRect(
        _rounded(14, 134.0 + i * 9, i == 2 ? 55 : 87, 3, 1.5),
        _fill(i == 0 ? m.cloth : m.rule),
      );
    }
    _lens(c, Offset(109 - 19 * settle, 88 + 6 * settle));
    c.restore();
  }

  void _candles(Canvas c) {
    const plot = Rect.fromLTWH(13, 49, 118, 72);
    c.drawRRect(RRect.fromRectAndRadius(plot, const Radius.circular(5)), _fill(m.paper));
    for (var i = 1; i < 5; i++) {
      final y = plot.top + i * plot.height / 5;
      c.drawLine(Offset(plot.left, y), Offset(plot.right, y), _pen(m.edge, .9));
    }
    // A neutral, fictional pattern with solid and open bodies.
    const candles = [
      (84.0, 16.0), (75.0, 12.0), (85.0, 24.0), (97.0, 8.0),
      (90.0, 16.0), (76.0, 18.0), (71.0, 8.0), (82.0, 20.0),
      (95.0, 14.0), (88.0, 16.0), (76.0, 11.0), (82.0, 12.0),
    ];
    for (final (i, (y, h)) in candles.indexed) {
      final x = 20.0 + i * 9.5;
      final body = _rounded(x - 2.7, y - h / 2, 5.4, h, 1);
      final hollow = i > 0 && y > candles[i - 1].$1;
      final pen = _pen(m.ink, 1.3);
      c.drawLine(Offset(x, y - h / 2 - 6), Offset(x, y + h / 2 + 6), pen);
      c.drawRRect(body, _fill(hollow ? m.paper : m.ink));
      c.drawRRect(body, pen);
    }
  }

  void _lens(Canvas c, Offset center) {
    final rim = Rect.fromCircle(center: center, radius: 49);
    final glass = rim.deflate(7);
    _shadow(c, Path()..addOval(rim), 6);
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(.82);
    final handle = _rounded(46, -10, 77, 20, 9);
    _shadow(c, Path()..addRRect(handle), 4);
    c.drawRRect(handle, _wash(
      handle.outerRect,
      [m.ink, m.cloth, m.ink, m.shade],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0, .23, .61, 1],
    ));
    for (final x in [45.0, 60.0, 111.0]) {
      final h = x == 45 ? 14.0 : 21.0;
      final band = _rounded(x, -h / 2, x == 45 ? 15 : 4, h, 1.5);
      c.drawRRect(band, _wash(
        band.outerRect,
        [m.saffron, m.glint, m.brass],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ));
    }
    for (var i = 0; i < 9; i++) {
      final x = 72.0 + 4 * i;
      c.drawLine(Offset(x, -6), Offset(x - 3, 7), _pen(m.rule.withValues(alpha: .4), 1));
    }
    c.restore();
    c.drawOval(rim, _wash(rim, [m.sage, m.cloth, m.shade, m.cloth]));
    c.drawOval(rim.deflate(1), _pen(m.ink, 1.8));
    c.drawOval(glass.inflate(1), _pen(m.glint, 1.6));
    // Repaint the chart in the lens so its magnification follows the sweep.
    c.save();
    c.clipPath(Path()..addOval(glass));
    c.drawOval(glass, _fill(m.paper));
    c.translate(center.dx, center.dy);
    c.scale(1.38);
    c.translate(-center.dx, -center.dy);
    _candles(c);
    c.restore();
    c.drawOval(glass, _wash(glass, [
      m.sage.withValues(alpha: .46),
      m.paper.withValues(alpha: .04),
      m.ink.withValues(alpha: .22),
    ]));
    c.drawArc(glass.deflate(5), 3.58, .76, false, _pen(m.paper, 3.4));
    c.drawArc(glass.deflate(5), 4.5, .17, false, _pen(m.paper, 3.4));
  }

  void _reports(Canvas c, double settle) {
    final calendar = _rounded(83, 20, 194, 143, 12);
    _shadow(c, Path()..addRRect(calendar), 6);
    c.drawRRect(calendar, _fill(m.edge));
    c.drawRRect(_rounded(83, 20, 194, 30, 10), _fill(m.cloth));
    c.drawRect(const Rect.fromLTWH(83, 37, 194, 13), _fill(m.cloth));
    for (final x in [109.0, 136.0, 163.0, 190.0, 251.0]) {
      c.drawCircle(Offset(x, 34), 5, _fill(m.shade));
      final loop = _rounded(x - 3, 10, 6, 26, 3);
      c.drawRRect(loop, _wash(loop.outerRect, [m.rule, m.paper, m.rule]));
    }
    for (var col = 0; col < 7; col++) {
      for (var row = 0; row < 5; row++) {
        c.drawRRect(
          _rounded(94.0 + col * 25, 58.0 + row * 19, 20, 14, 3),
          _fill(row == 0 ? m.paper : m.rule),
        );
      }
    }
    _bookmark(c, 220, 20, 45, 0);
    // Present both outcomes at the same time, scale and distance from centre.
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(180 + side * (65 - 7 * settle), 139 - 5 * settle);
      c.rotate(side * (.093 - .08 * settle));
      c.translate(-56, -64);
      _sheet(c, 112, 128, 16);
      c.drawRRect(_rounded(12, 13, 38, 4, 2), _fill(m.ink));
      c.drawRRect(_rounded(55, 13, 14, 4, 2), _fill(m.rule));
      final tone = side < 0 ? m.gain : m.loss;
      const center = Offset(56, 56);
      c.drawCircle(center, 27, _fill(_mix(m.paper, tone, .12)));
      c.drawCircle(center, 27, _pen(tone, 1.5));
      for (var i = 0; i < 28; i++) {
        final theta = i * math.pi / 14;
        final direction = Offset(math.cos(theta), math.sin(theta));
        c.drawLine(center + direction * 22, center + direction * 24, _pen(tone, 1));
      }
      final arrow = Path()
        ..moveTo(44, 56 - 11 * side)
        ..lineTo(68, 56 + 11 * side)
        ..lineTo(54, 56 + 11 * side)
        ..moveTo(68, 56 + 11 * side)
        ..lineTo(68, 56 - 3 * side);
      c.drawPath(arrow, _pen(tone, 4));
      for (var i = 0; i < 12; i++) {
        final x = 11.0 + 7.7 * i;
        c.drawLine(Offset(x, 95), Offset(x + 3, 95), _pen(m.rule, 1));
      }
      c.drawRRect(_rounded(13, 106, 47, 5, 2), _fill(m.cloth));
      c.drawRRect(_rounded(71, 106, 28, 5, 2), _fill(tone));
      c.restore();
    }
  }

  void _book(Canvas c, double settle) {
    c.save();
    c.translate(180, 0);
    final binding = _rounded(-18, 169, 36, 36, 11);
    _shadow(c, Path()..addRRect(binding), 4);
    c.drawRRect(binding, _fill(m.cloth));
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      final cover = Path()
        ..moveTo(0, 77)
        ..cubicTo(44, 55, 102, 45, 137, 59)
        ..lineTo(151, 181)
        ..quadraticBezierTo(152, 187, 145, 186)
        ..cubicTo(82, 172, 37, 184, 8, 203)
        ..lineTo(0, 202)
        ..close();
      _shadow(c, cover, 4);
      c.drawPath(cover, _fill(m.cloth));
      c.drawPath(cover, _pen(m.rule, 1));
      final page = Path()
        ..moveTo(0, 64)
        ..cubicTo(34, 33, 86, 32, 128, 46)
        ..lineTo(140, 162)
        ..cubicTo(88, 147, 33, 157, 0, 186)
        ..close();
      // The leaves stay attached to the spine as their tips settle.
      for (var layer = 4; layer > 0; layer--) {
        final leaf = page.shift(Offset(0, layer * 3.1));
        c.drawPath(leaf, _fill(m.edge));
        c.drawPath(leaf, _pen(m.rule, .85));
      }
      c.skew(0, -settle * (side < 0 ? .04 : .095));
      c.drawPath(page, _wash(
        page.getBounds(),
        [m.rule, m.edge, m.vellum, m.paper, m.edge],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        stops: const [0, .055, .24, .78, 1],
      ));
      c.drawPath(page, _pen(m.paper.withValues(alpha: .74), 1));
      if (side < 0) {
        _lessonDiagram(c);
      } else {
        _shop(c);
      }
      // Curved engraved rules follow the contour of the open spread.
      for (var i = 0; i < 3; i++) {
        final y = 133.0 + i * 9;
        final line = Path()
          ..moveTo(21, y)
          ..cubicTo(48, y - 15, 85, y - 19, 117, y - 11);
        c.drawPath(line, _pen(i == 0 ? m.cloth : m.rule, i == 0 ? 3.8 : 2.4));
      }
      c.restore();
    }
    _bookmark(c, 16, 159, 58, .17 + .17 * settle);
    c.restore();
  }

  void _lessonDiagram(Canvas c) {
    const center = Offset(71, 82);
    const chart = Rect.fromLTWH(44, 55, 54, 54);
    c.drawCircle(center, 27, _fill(m.cloth));
    c.drawArc(chart, math.pi * .52, math.pi * .96, true, _fill(m.ink));
    c.drawArc(chart.shift(const Offset(3, -3)), -math.pi / 2, 1.59, true, _fill(m.saffron));
    c.drawCircle(center, 11, _fill(m.vellum));
    c.drawCircle(center, 4, _fill(m.brass));
    for (final side in [-1.0, 1.0]) {
      final point = center + Offset(side * 44, -side * 16);
      c.drawPath(
        Path()
          ..moveTo(point.dx, point.dy)
          ..relativeLineTo(-side * 11, 0)
          ..relativeLineTo(-side * 7, side * 6),
        _pen(m.ink, 1.4),
      );
      c.drawCircle(point, 2.5, _fill(m.ink));
    }
  }

  // The bakery from the sample learning path.
  void _shop(Canvas c) {
    c.save();
    c.translate(71, 83);
    c.rotate(-.045);
    c.drawRRect(_rounded(-34, -16, 68, 43, 2), _fill(m.cloth));
    c.drawRect(const Rect.fromLTWH(-28, -6, 27, 27), _fill(m.paper));
    c.drawRect(const Rect.fromLTWH(5, -6, 21, 33), _fill(m.ink));
    c.drawRect(const Rect.fromLTWH(9, -3, 13, 16), _fill(m.glint));
    c.drawCircle(const Offset(11, 20), 1.5, _fill(m.paper));
    c.drawLine(const Offset(-15, -6), const Offset(-15, 21), _pen(m.cloth, 2));
    c.drawLine(const Offset(-28, 6), const Offset(-1, 6), _pen(m.cloth, 2));
    c.drawLine(const Offset(-40, 28), const Offset(40, 28), _pen(m.ink, 3));
    for (var i = 0; i < 7; i++) {
      final x = -38.5 + i * 11;
      final awning = Path()
        ..moveTo(x * .8, -26)
        ..lineTo((x + 11) * .8, -26)
        ..lineTo(x + 11, -13)
        ..cubicTo(x + 11, -5, x, -5, x, -13)
        ..close();
      c.drawPath(awning, _fill(i.isEven ? m.saffron : m.vellum));
      c.drawPath(awning, _pen(m.ink, 1.15));
    }
    c.restore();
  }
}
