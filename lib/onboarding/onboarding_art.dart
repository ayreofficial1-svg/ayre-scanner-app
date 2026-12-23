import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Decorative editorial artwork. The copy and controls live outside the canvas.
class OnboardingArt extends StatelessWidget {
  const OnboardingArt({
    super.key,
    required this.index,
    required this.reveal,
  }) : assert(index >= 0 && index < 3);

  final int index;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Only the lens, bell or report needs to repaint during the reveal.
          RepaintBoundary(child: CustomPaint(painter: _ResearchArt(t, index))),
          RepaintBoundary(
            child: CustomPaint(painter: _ResearchArt(t, index, reveal)),
          ),
        ],
      ),
    );
  }
}

Color _mix(Color a, Color b, double f) => Color.lerp(a, b, f)!;

class _ResearchArt extends CustomPainter {
  _ResearchArt(this.t, this.index, [this.reveal]) : super(repaint: reveal);

  final AppThemeTokens t;
  final int index;
  final Animation<double>? reveal;

  late final ink = t.mast.fill;
  late final paper = t.mast.ink;
  late final gold = t.notch;
  late final shadow = Color.alphaBlend(t.scrim, ink);
  late final leaf = _mix(ink, t.mast.muted, .31);
  late final sage = _mix(ink, paper, .61);
  late final edge = _mix(ink, paper, .83);
  late final cream = _mix(paper, gold, .21);
  late final bronze = _mix(gold, ink, .38);
  late final honey = _mix(gold, paper, .43);

  @override
  bool shouldRepaint(_ResearchArt old) =>
      old.t != t || old.index != index || old.reveal != reveal;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const w = 390.0;
    const h = 210.0;
    final scale = math.min(size.width / w, size.height / h);
    canvas.save();
    canvas.translate((size.width - w * scale) / 2, (size.height - h * scale) / 2);
    canvas.scale(scale);
    final animation = reveal;
    if (animation == null) {
      _skyline(canvas);
      switch (index) {
        case 0:
          _folio(canvas);
        case 1:
          _researchNote(canvas);
        case 2:
          _calendar(canvas);
      }
    } else {
      final settle = 1 - AppMotion.ease.transform(
        animation.value.clamp(0.0, 1.0).toDouble(),
      );
      switch (index) {
        case 0:
          _folioTransform(canvas);
          _lens(canvas, Offset(112 - 22 * settle, 85 + 6 * settle));
        case 1:
          _bell(canvas, settle);
        case 2:
          _report(canvas, settle);
      }
    }
    canvas.restore();
  }

  Paint _fill(Color color) => Paint()..color = color;

  Paint _pen(Color color, double width) => _fill(color)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;

  Paint _wash(Rect bounds, List<Color> colors, {bool vertical = false}) =>
      Paint()
        ..shader = LinearGradient(
          colors: colors,
          begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
          end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
        ).createShader(bounds);

  RRect _rect(double x, double y, double w, double h, double radius) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(radius));

  void _block(Canvas c, double x, double y, double w, double h, Color color,
      [double radius = 0]) {
    c.drawRRect(_rect(x, y, w, h, radius), _fill(color));
  }

  void _line(Canvas c, double x, double y, double u, double v, Color color,
      [double width = 1]) {
    c.drawLine(Offset(x, y), Offset(u, v), _pen(color, width));
  }

  // A screen-printed skyline recedes behind all three illustrations.
  void _skyline(Canvas c) {
    final sky = _mix(ink, t.mast.muted, .095);
    final line = _mix(ink, t.mast.muted, .22);
    final sun = Offset([89.0, 305.0, 100.0][index], 72);
    c.drawCircle(sun, 48, _fill(_mix(ink, gold, .55)));
    c.drawCircle(sun, 51, _pen(_mix(ink, gold, .62), .8));
    for (var i = 0; i < 5; i++) {
      final dy = 8.0 + 7 * i;
      final dx = math.sqrt(48 * 48 - dy * dy);
      _line(c, sun.dx - dx, sun.dy + dy, sun.dx + dx, sun.dy + dy, ink, 1.6);
    }
    for (final (x, y, w) in const [
      (20.0, 110.0, 30.0),
      (47.0, 93.0, 36.0),
      (79.0, 73.0, 40.0),
      (256.0, 78.0, 49.0),
      (302.0, 64.0, 26.0),
      (329.0, 97.0, 32.0),
      (359.0, 123.0, 15.0),
    ]) {
      _block(c, x + 3, y - 5, w - 6, 6, sky);
      _block(c, x, y, w, 168 - y, sky);
      _line(c, x, y, x + w, y, line);
      for (var left = x + 5; left < x + w - 4; left += 8) {
        for (var top = y + 5; top < 137; top += 12) {
          _block(c, left, top, 3.2, 6, line, .6);
        }
      }
    }
    // A curved, banded tower in the style of Mumbai's exchange district.
    final tower = Path()
      ..moveTo(68, 160)
      ..lineTo(68, 71)
      ..quadraticBezierTo(90, 51, 115, 56)
      ..lineTo(115, 160)
      ..close();
    c.drawPath(tower, _fill(ink));
    for (var i = 0; i < 13; i++) {
      final y = 71.0 + i * 6;
      final band = Path()
        ..moveTo(68, y)
        ..quadraticBezierTo(90, y - 20, 115, y - 15);
      c.drawPath(band, _pen(line, 3));
    }
    _block(c, 61, 86, 9, 72, sky);
    _line(c, 62, 86, 62, 129, line, 2);
    for (final (x, y, s) in const [
      (22.0, 61.0, .7), (38.0, 48.0, .9), (50.0, 37.0, .55),
    ]) {
      final bird = Path()
        ..moveTo(x - s * 7, y - s * 3)
        ..quadraticBezierTo(x - s * 2, y - s * 3, x, y + 1)
        ..quadraticBezierTo(x + s * 3, y - s * 4, x + s * 8, y - s * 4);
      c.drawPath(bird, _pen(sage, 1.3));
    }
    for (final x in [15.0, 287.0]) {
      final y = x < 100 ? 87.0 : 45.0;
      _line(c, x, y, x + 48, y, line);
      _line(c, x + 15, y + 4, x + 30, y + 4, line);
      _line(c, x + 37, y - 5, x + 62, y - 5, line);
    }
    for (final (x, y) in const [
      (265.0, 19.0), (351.0, 81.0), (31.0, 148.0),
    ]) {
      _line(c, x, y - 3.5, x, y + 3.5, honey, 1.2);
      _line(c, x - 2.5, y, x + 2.5, y, honey, 1.2);
    }
    for (final (x, h) in const [
      (36.0, 57.0), (61.0, 41.0), (84.0, 30.0),
      (301.0, 40.0), (323.0, 58.0), (352.0, 41.0),
    ]) {
      c.save();
      c.translate(x, 169);
      final crown = Rect.fromCenter(
        center: Offset(0, -h * .65),
        width: h * .57,
        height: h * .92,
      );
      c.drawOval(crown, _fill(leaf));
      c.drawArc(crown.deflate(3), 3.55, 1.45, false, _pen(sage, 1));
      _line(c, 0, -h * .94, 0, 0, ink, 2);
      for (var i = 0; i < 3; i++) {
        final y = h * (-.69 + .16 * i);
        _line(c, 0, y, -h * .13, y - h * .1, ink, 1.4);
        _line(c, 0, y + 3, h * .13, y - h * .07, ink, 1.4);
      }
      c.restore();
    }
    _line(c, 11, 169, 379, 169, line, 1.6);
    _line(c, 44, 174, 102, 174, line);
    _line(c, 279, 174, 359, 174, line);
    _line(c, 29, 174, 37, 174, line);
    c.drawOval(const Rect.fromLTWH(65, 165, 267, 16), _fill(shadow.withValues(alpha: .52)));
  }

  void _folioTransform(Canvas c) {
    c.translate(108, 27);
    c.rotate(-.095);
  }

  void _sheet(Canvas c, RRect sheet) {
    c.drawRRect(
      sheet.shift(const Offset(3, 5)),
      _fill(shadow.withValues(alpha: .47)),
    );
    c.drawRRect(sheet.shift(const Offset(0, 2)), _fill(sage));
    c.drawRRect(sheet, _wash(sheet.outerRect, [edge, paper, paper]));
    c.drawRRect(sheet, _pen(paper, 1.2));
  }

  void _letterhead(Canvas c) {
    _block(c, 14, 14, 5, 20, gold, 1.5);
    _block(c, 26, 15, 69, 7, ink, 2);
    _block(c, 26, 27, 44, 3, leaf, 1.5);
  }

  void _folio(Canvas c) {
    c.save();
    c.translate(119, 20);
    c.rotate(.075);
    _block(c, 0, 4, 162, 154, shadow, 10);
    _block(c, 0, 0, 162, 154, leaf, 10);
    _block(c, 155, 23, 14, 29, gold, 4);
    _block(c, 155, 59, 14, 22, honey, 4);
    _block(c, 5, 4, 150, 145, edge, 6);
    c.restore();

    c.save();
    _folioTransform(c);
    _sheet(c, _rect(0, 0, 158, 166, 7));
    _letterhead(c);
    _chart(c);
    _block(c, 14, 131, 60, 4, leaf, 2);
    _block(c, 14, 141, 100, 3, sage, 1.5);
    _block(c, 14, 149, 87, 3, sage, 1.5);

    final clip = Path()
      ..moveTo(139, 17)
      ..lineTo(139, 26)
      ..arcToPoint(const Offset(124, 26), radius: const Radius.circular(7.5))
      ..lineTo(124, -1)
      ..arcToPoint(const Offset(135, -1), radius: const Radius.circular(5.5))
      ..lineTo(135, 22)
      ..arcToPoint(const Offset(129, 22), radius: const Radius.circular(3))
      ..lineTo(129, 11);
    c.drawPath(clip, _pen(bronze, 3.1));
    c.drawPath(clip.shift(const Offset(-.45, -.4)), _pen(gold, 1.8));
    c.restore();
  }

  void _chart(Canvas c) {
    final field = _rect(13, 45, 132, 76, 4);
    c.drawRRect(field, _wash(field.outerRect, [leaf, ink], vertical: true));
    for (var i = 1; i < 5; i++) {
      final y = 45.0 + i * 15;
      _line(c, 18, y, 140, y, paper.withValues(alpha: .15));
    }
    for (final (x, top, h, bright) in const [
      (26.0, 85.0, 16.0, true),
      (41.0, 74.0, 12.0, true),
      (56.0, 80.0, 19.0, false),
      (71.0, 90.0, 13.0, false),
      (86.0, 74.0, 24.0, true),
      (101.0, 62.0, 15.0, true),
      (116.0, 70.0, 20.0, false),
      (131.0, 84.0, 13.0, true),
    ]) {
      final tone = bright ? honey : paper;
      _line(c, x, top - 7, x, top + h + 7, tone, 1.35);
      final candle = _rect(x - 3.7, top, 7.4, h, 1.1);
      c.drawRRect(candle, _fill(bright ? gold : ink));
      c.drawRRect(candle, _pen(tone, 1.2));
    }
  }

  void _lens(Canvas c, Offset center) {
    final rim = Rect.fromCircle(center: center, radius: 38);
    final glass = rim.deflate(6);
    c.drawOval(rim.shift(const Offset(3, 5)), _fill(shadow.withValues(alpha: .52)));
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(.82);
    final handle = _rect(39, -9, 67, 18, 8);
    c.drawRRect(handle.inflate(1), _fill(shadow));
    c.drawRRect(
      handle,
      _wash(handle.outerRect, [ink, leaf, ink, shadow], vertical: true),
    );
    for (final x in [34.0, 51.0, 95.0]) {
      final h = x == 34 ? 11.0 : 19.0;
      final band = _rect(x, -h / 2, x == 34 ? 12 : 4, h, 1);
      c.drawRRect(band, _wash(band.outerRect, [gold, cream, bronze], vertical: true));
    }
    for (var i = 0; i < 7; i++) {
      final x = 63.0 + i * 4.4;
      _line(c, x, -5, x - 3, 5, sage.withValues(alpha: .4));
    }
    c.restore();
    c.drawOval(rim, _wash(rim, [gold, cream, bronze, gold], vertical: true));
    c.drawOval(rim, _pen(shadow, 1.5));
    c.drawOval(glass.inflate(1.5), _pen(ink, 2));
    // Magnify the same candles under the moving lens without a snapshot.
    c.save();
    c.clipPath(Path()..addOval(glass));
    c.drawOval(glass, _fill(ink));
    c.translate(center.dx, center.dy);
    c.scale(1.38);
    c.translate(-center.dx, -center.dy);
    _chart(c);
    c.restore();
    c.drawArc(glass.deflate(4), 3.62, .7, false, _pen(paper, 2.8));
    c.drawArc(glass.deflate(4), 4.48, .14, false, _pen(paper, 2.4));
    c.drawArc(glass.deflate(3), .25, .8, false, _pen(sage, 1));
  }

  void _researchNote(Canvas c) {
    c.save();
    c.translate(87, 36);
    c.rotate(-.093);
    _block(c, 0, 0, 151, 149, shadow, 7);
    _block(c, 0, -3, 151, 149, sage, 7);
    _block(c, 0, 20, 6, 52, gold, 2);
    c.restore();

    c.save();
    c.translate(105, 19);
    c.rotate(.04);
    _sheet(c, _rect(0, 0, 147, 164, 8));
    _letterhead(c);
    _line(c, 14, 43, 133, 43, sage);
    for (var i = 0; i < 3; i++) {
      final y = 65.0 + i * 36;
      c.drawCircle(Offset(28, y), 14, _fill(i == 1 ? cream : edge));
      _block(c, 51, y - 6, 61, 4.5, ink, 2);
      _block(c, 51, y + 3, 39, 3, sage, 1.5);
    }

    // Entry, target and risk limit use different silhouettes even in monochrome.
    final entry = Path()
      ..moveTo(31, 57)
      ..lineTo(36, 57)
      ..lineTo(36, 73)
      ..lineTo(31, 73)
      ..moveTo(19, 65)
      ..lineTo(30, 65)
      ..moveTo(25, 60)
      ..lineTo(30, 65)
      ..lineTo(25, 70);
    c.drawPath(entry, _pen(ink, 2.3));
    c.drawCircle(const Offset(28, 101), 8, _pen(ink, 2.3));
    c.drawCircle(const Offset(28, 101), 3, _fill(ink));
    final shield = Path()
      ..moveTo(28, 128)
      ..lineTo(35, 131)
      ..quadraticBezierTo(36, 141, 28, 146)
      ..quadraticBezierTo(20, 141, 21, 131)
      ..close();
    c.drawPath(shield, _pen(ink, 2.3));
    _line(c, 25, 137, 31, 137, ink, 2.1);
    c.restore();
  }

  void _bell(Canvas c, double settle) {
    c.save();
    c.translate(263, 72 + 6 * settle);
    c.rotate(.2 - .29 * settle);
    final bell = Path()
      ..moveTo(-41, 69)
      ..cubicTo(-21, 53, -40, 7, 0, 7)
      ..cubicTo(40, 7, 21, 53, 41, 69)
      ..close();
    final rim = _rect(-44, 67, 88, 11, 5.5);
    final shade = _fill(shadow.withValues(alpha: .34));
    c.drawPath(bell.shift(const Offset(3, 6)), shade);
    c.drawRRect(rim.shift(const Offset(3, 6)), shade);
    c.drawCircle(Offset(-5 * settle, 77), 12, _fill(bronze));
    c.drawCircle(Offset(-5 * settle, 77), 9, _fill(gold));
    c.drawCircle(Offset(-8 * settle - 2, 83), 2, _fill(honey));
    c.drawCircle(Offset.zero, 7, _pen(bronze, 5));
    c.drawCircle(const Offset(0, -.6), 7, _pen(honey, 3));
    c.drawPath(bell, _wash(bell.getBounds(), [gold, honey, gold, bronze]));
    c.drawPath(bell, _pen(ink, 1.5));
    final glint = Path()
      ..moveTo(-19, 34)
      ..quadraticBezierTo(-18, 21, -9, 18);
    c.drawPath(glint, _pen(cream, 3));
    _line(c, -20, 41, -20.5, 45, cream, 3);
    _line(c, -31, 60, 31, 60, bronze, 1.8);
    c.drawRRect(rim, _wash(rim.outerRect, [gold, cream, gold, bronze]));
    c.drawRRect(rim, _pen(ink, 1.5));
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      for (final radius in [40.0, 49.0]) {
        c.drawArc(
          Rect.fromCircle(center: const Offset(0, 37), radius: radius),
          -.9, .6, false, _pen(side < 0 ? ink : honey, 2.5),
        );
      }
      c.restore();
    }
    c.restore();
  }

  void _calendar(Canvas c) {
    c.save();
    c.translate(72, 28);
    c.rotate(-.058);
    _sheet(c, _rect(0, 0, 197, 143, 10));
    _block(c, 0, 0, 197, 31, gold, 10);
    _block(c, 0, 15, 197, 16, gold);
    _block(c, 0, 30, 197, 2, bronze);
    for (var i = 0; i < 7; i++) {
      final x = 20.5 + i * 26;
      c.drawCircle(Offset(x, 14), 5.5, _fill(bronze));
      final ring = _rect(x - 3.5, -10, 7, 26, 3.5);
      c.drawRRect(ring, _wash(ring.outerRect, [sage, paper, leaf]));
      c.drawRRect(ring, _pen(ink, 1));
    }

    // One full week remains visible above the report.
    _block(c, 7, 65, 183, 23, ink, 6);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 7; col++) {
        final x = 20.5 + col * 26;
        final y = 52.5 + row * 24;
        if (row == 1) {
          c.drawCircle(Offset(x, y), 4, _fill(honey));
        } else {
          _block(c, x - 10, y - 8, 20, 16, edge, 3);
          _line(c, x - 2.5, y, x + 2.5, y, sage, 2.3);
        }
      }
    }
    c.restore();
  }

  void _report(Canvas c, double settle) {
    c.save();
    c.translate(178 - 13 * settle, 84 + 9 * settle);
    c.rotate(.082 - .08 * settle);
    _sheet(c, _rect(0, 0, 135, 98, 7));
    _block(c, 11, 11, 57, 5, ink, 2);
    _block(c, 74, 11, 18, 5, sage, 2);
    _line(c, 11, 23, 124, 23, edge, 1.5);
    final bookmark = Path()
      ..moveTo(104, -1)
      ..lineTo(120, -1)
      ..lineTo(120, 20)
      ..lineTo(112, 14)
      ..lineTo(104, 20)
      ..close();
    c.drawPath(bookmark, _fill(gold));
    for (final up in [true, false]) {
      final tone = _mix(up ? t.positive : t.negative, ink, .18);
      final y = up ? 43.0 : 76.0;
      c.drawCircle(Offset(24, y), 13, _fill(_mix(paper, tone, .16)));
      c.save();
      c.translate(24, y);
      if (!up) c.scale(1, -1);
      final arrow = Path()
        ..moveTo(-6, 6)
        ..lineTo(6, -6)
        ..lineTo(6, 3)
        ..moveTo(6, -6)
        ..lineTo(-3, -6);
      c.drawPath(arrow, _pen(tone, 2.7));
      c.restore();
      _block(c, 46, y - 6, 68, 4.5, leaf, 2);
      _block(c, 46, y + 3, 42, 3, sage, 1.5);
    }
    c.restore();
  }
}
