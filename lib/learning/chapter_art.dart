part of 'learn_art.dart';

// Warm chapters use jade details so their two inks remain distinct.
Color _accentFor(String subject, LearnColors colors) =>
    subject == 'risk' || subject == 'analysis' ? colors.forest : colors.gold;

/// Chapter plates share a 100-unit drawing area. Small copies keep the
/// silhouette and drop the fine marks used in the full-width chapter header.
class _ChapterArt extends CustomPainter {
  const _ChapterArt(this.subject, this.colors, this.compact);

  final String subject;
  final LearnColors colors;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = size.shortestSide / 100;
    final detail = !compact && size.shortestSide >= 96;
    final ink = colors.chapterInk(subject);
    final accent = _accentFor(subject, colors);
    final paper = colors.surface;
    final wash = Color.lerp(paper, ink, colors.dark ? .27 : .23)!;
    final halo = ink.withValues(alpha: colors.dark ? .09 : .07);
    final width = math.max(2.1, 1.2 / scale);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-50, -50);

    Paint fill(Color color) => Paint()..color = color;
    Paint pen(Color color, [double? weight]) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = weight ?? width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void shape(Path p, Color color) {
      canvas.drawPath(p, fill(color));
      canvas.drawPath(p, pen(ink));
    }

    void box(double x, double y, double w, double h, Color color, [double r = 3]) {
      shape(
        Path()..addRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        ),
        color,
      );
    }

    void line(double x, double y, double x2, double y2, Color color, [double? w]) {
      canvas.drawLine(Offset(x, y), Offset(x2, y2), pen(color, w));
    }

    void dot(double x, double y, double r, Color color) {
      canvas.drawCircle(Offset(x, y), r, fill(color));
    }

    dot(50, 50, 44, halo);
    if (detail && size.aspectRatio >= 1.6) {
      // Short registration marks on the sides keep the art centred even on
      // tablet headers, without stretching the scene to fill the whole width.
      final reach = math.min(114.0, size.aspectRatio * 50 - 8);
      final rule = ink.withValues(alpha: .32);
      for (final side in [-1.0, 1.0]) {
        final edge = 50 + side * reach;
        line(50 + side * 55, 50, edge, 50, rule, .85);
        for (var i = 0; i < 4; i++) {
          final x = edge - side * i * 4;
          final h = i == 0 ? 4.0 : 2.0;
          line(x, 50 - h, x, 50 + h, rule, .85);
        }
        dot(50 + side * 51, 50, 1.6, accent);
      }
    }
    canvas.drawOval(const Rect.fromLTWH(14, 80, 72, 6), fill(halo));

    switch (subject) {
      case 'market':
        // The neighbourhood bakery from the opening lesson.
        box(19, 34, 62, 46, paper);
        box(57, 53, 16, 27, wash, 1);
        dot(62, 67, 1.7, ink);
        box(26, 53, 24, 18, wash, 1);
        shape(
          Path()
            ..moveTo(29, 70)
            ..cubicTo(29, 56, 47, 56, 47, 70)
            ..close(),
          accent,
        );
        if (detail) {
          line(35, 61, 34, 65, paper, 1.5);
          line(41, 61, 40, 65, paper, 1.5);
        }
        box(21, 20, 58, 7, paper, 2);
        for (var i = 0; i < 6; i++) {
          final x = 14.0 + i * 12;
          final top = 21.0 + i * 58 / 6;
          shape(
            Path()
              ..moveTo(top, 26)
              ..lineTo(top + 58 / 6, 26)
              ..lineTo(x + 12, 41)
              ..quadraticBezierTo(x + 6, 51, x, 41)
              ..close(),
            i.isEven ? ink : paper,
          );
        }
        line(13, 80, 87, 80, ink, 3);
      case 'risk':
        // Each pan hangs vertically even though the beam is angled.
        box(35, 75, 30, 6, paper);
        line(50, 19, 50, 74, ink, 4);
        line(18, 35, 82, 19, ink, 3.5);
        dot(50, 27, 6, ink);
        dot(50, 27, 3.5, paper);
        for (final (x, y) in [(23.0, 34.0), (77.0, 20.0)]) {
          line(x, y, x - 15, y + 32, ink);
          line(x, y, x + 15, y + 32, ink);
          if (x < 50) {
            box(x - 7, y + 19, 14, 13, wash, 1);
          } else {
            dot(x, y + 24, 8, accent);
            dot(x, y + 24, 3, paper);
          }
          shape(
            Path()
              ..moveTo(x - 16, y + 32)
              ..quadraticBezierTo(x, y + 52, x + 16, y + 32)
              ..close(),
            paper,
          );
        }
      case 'app':
        // A research note, with a change in the series under the lens.
        shape(
          Path()
            ..moveTo(20, 16)
            ..lineTo(56, 16)
            ..lineTo(70, 30)
            ..lineTo(70, 81)
            ..lineTo(20, 81)
            ..close(),
          paper,
        );
        shape(
          Path()..addPolygon(const [Offset(56, 16), Offset(56, 30), Offset(70, 30)], true),
          wash,
        );
        line(29, 30, 43, 30, ink, 4);
        line(29, 41, 47, 41, ink);
        line(29, 50, 39, 50, ink);
        line(29, 59, 35, 59, ink);
        if (detail) line(29, 68, 39, 68, ink);
        line(74, 68, 86, 80, ink, 8);
        line(76, 70, 86, 80, accent, 4);
        dot(61, 55, 21, ink);
        dot(61, 55, 18, paper);
        canvas.drawPath(
          Path()..addPolygon(const [
            Offset(49, 61), Offset(57, 53), Offset(64, 59), Offset(73, 49),
          ], false),
          pen(accent, 3.2),
        );
      case 'analysis':
        // One business viewed by share of the whole and by amount.
        const pie = Rect.fromLTWH(14, 21, 48, 48);
        shape(
          Path()
            ..moveTo(38, 45)
            ..arcTo(pie, 0, 1.5 * math.pi, false)
            ..close(),
          paper,
        );
        shape(
          Path()
            ..moveTo(44, 39)
            ..arcTo(pie.shift(const Offset(6, -6)), -math.pi / 2, math.pi / 2, false)
            ..close(),
          accent,
        );
        for (final (i, h) in [19.0, 29.0, 43.0].indexed) {
          box(41 + i * 15.0, 80 - h, 10, h, i == 2 ? ink : wash, 1.5);
        }
        line(34, 80, 87, 80, ink, 3);
      case 'psychology':
        // A sprout growing from a thought.
        shape(
          Path()
            ..moveTo(33, 81)
            ..lineTo(33, 67)
            ..cubicTo(9, 48, 22, 16, 49, 16)
            ..quadraticBezierTo(75, 16, 75, 43)
            ..lineTo(82, 55)
            ..lineTo(74, 57)
            ..lineTo(73, 67)
            ..quadraticBezierTo(73, 73, 66, 73)
            ..lineTo(59, 73)
            ..lineTo(59, 81)
            ..close(),
          paper,
        );
        dot(66, 46, 2.2, ink);
        line(46, 42, 46, 59, accent, 3);
        canvas.drawPath(
          Path()
            ..moveTo(46, 51)
            ..quadraticBezierTo(31, 51, 31, 37)
            ..quadraticBezierTo(46, 37, 46, 51)
            ..moveTo(46, 44)
            ..quadraticBezierTo(46, 28, 61, 28)
            ..quadraticBezierTo(61, 44, 46, 44),
          fill(accent),
        );
        if (detail) line(38, 60, 54, 60, accent);
      case 'derivatives':
        // A dated contract and its payoff at expiry.
        box(17, 22, 55, 47, wash, 5);
        line(18, 35, 71, 35, ink, 3);
        for (final x in [29.0, 60.0]) {
          line(x, 16, x, 27, ink, 5);
        }
        box(26, 41, 61, 38, paper);
        for (var i = 0; i < 5; i++) {
          dot(74, 47 + i * 6.5, 1.5, ink);
        }
        line(33, 61, 67, 61, ink);
        canvas.drawPath(
          Path()
            ..moveTo(34, 70)
            ..lineTo(46, 70)
            ..lineTo(66, 50),
          pen(accent, 3.5),
        );
        dot(55, 61, 3.5, accent);
      case 'safety':
        shape(
          Path()
            ..moveTo(50, 14)
            ..quadraticBezierTo(65, 24, 81, 25)
            ..cubicTo(82, 57, 77, 72, 50, 85)
            ..cubicTo(23, 72, 18, 57, 19, 25)
            ..quadraticBezierTo(35, 24, 50, 14)
            ..close(),
          paper,
        );
        canvas.drawPath(
          Path()
            ..moveTo(50, 21)
            ..lineTo(50, 78)
            ..quadraticBezierTo(24, 66, 25, 31)
            ..quadraticBezierTo(41, 28, 50, 21),
          fill(wash),
        );
        canvas.drawPath(
          Path()
            ..moveTo(35, 48)
            ..lineTo(46, 59)
            ..lineTo(66, 38),
          pen(ink, 5),
        );
        dot(79, 66, 9, accent);
        dot(79, 64, 2.7, paper);
        line(79, 65, 79, 70, paper, 2.5);
      default:
        box(12, 30, 76, 49, wash);
        for (final s in [-1.0, 1.0]) {
          shape(
            Path()
              ..moveTo(50, 32)
              ..quadraticBezierTo(50 + 13 * s, 22, 50 + 32 * s, 23)
              ..lineTo(50 + 32 * s, 69)
              ..quadraticBezierTo(50 + 13 * s, 68, 50, 78)
              ..close(),
            paper,
          );
          for (var i = 0; i < 3; i++) {
            final y = 43.0 + i * 9;
            line(50 + 8 * s, y, 50 + 24 * s, y - 4, ink);
          }
        }
        canvas.drawPath(
          Path()..addPolygon(const [
            Offset(62, 26), Offset(72, 23), Offset(72, 49),
            Offset(67, 45), Offset(62, 50),
          ], true),
          fill(accent),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ChapterArt old) =>
      compact != old.compact ||
      subject != old.subject ||
      colors.dark != old.colors.dark ||
      colors.surface != old.colors.surface ||
      colors.forest != old.colors.forest ||
      colors.gold != old.colors.gold;
}
