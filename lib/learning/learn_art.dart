import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'learn_design.dart';

/// Decorative artwork. The adjacent lesson carries the accessible explanation.
class LearnArt extends StatelessWidget {
  const LearnArt({
    super.key,
    required this.subject,
    this.concept,
    this.compact = false,
  });

  final String subject;
  final String? concept;
  final bool compact;

  static const _subjects = {
    'market', 'app', 'risk', 'psychology', 'analysis',
    'derivatives', 'safety', 'library',
  };

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final cover = _subjects.contains(subject) ? subject : 'library';
    final topic = concept?.replaceFirst(RegExp(r'^guide/'), '');
    final plate = compact ? null : _Plate.forTopic(topic);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: plate == null
            ? SvgPicture.asset(
                'assets/learn/$cover.svg',
                theme: SvgTheme(currentColor: colors.forest),
                fit: BoxFit.contain,
              )
            : CustomPaint(
                painter: _Illustration(plate, colors.dark),
                child: const SizedBox.expand(),
              ),
      ),
    );
  }
}

/// Each composition has a shared drawing scale so it can sit in a wide spread
/// or a narrow cover without changing stroke proportions.
enum _Plate {
  recovery, candles, distance, ownership, growth, gap, costs, basket,
  leverage, decay, hours, orders, coin, volume, split, balance,
  valuation, returns, correlation, flows, fan, comparison, expectation;

  static _Plate? forTopic(String? key) => switch (key) {
    'loss_recovery' => recovery,
    'candlesticks' => candles,
    'potential_return' || 'absolute_return' => distance,
    'shares' => ownership,
    'compounding' || 'annualised' => growth,
    'gap_stop' || 'news_gaps' => gap,
    'costs' || 'cost_drag' => costs,
    'diversification' => basket,
    'leverage_lots' => leverage,
    'time_decay' => decay,
    'trading_day' => hours,
    'order_types' || 'liquidity' => orders,
    'small_sample' => coin,
    'volume' => volume,
    'corporate_actions' => split,
    'balance_sheet' => balance,
    'pe' => valuation,
    'roe' => returns,
    'correlation' => correlation,
    'cash_flow' => flows,
    'implied_volatility' => fan,
    'personal_results' || 'performance_claims' => comparison,
    'expectancy' => expectation,
    _ => null,
  };
}

class _Illustration extends CustomPainter {
  const _Illustration(this.plate, this.dark);

  final _Plate plate;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 224, size.height / 124);
    if (scale <= 0) return;
    canvas.save();
    canvas.translate((size.width - 224 * scale) / 2, (size.height - 124 * scale) / 2);
    canvas.scale(scale);

    final ink = Color(dark ? 0xffcee3c6 : 0xff173f31);
    final gold = Color(dark ? 0xffe4bd76 : 0xffb57a26);
    final pine = Color(dark ? 0xff7ab398 : 0xff46846d);
    final faint = pine.withValues(alpha: .19);
    final grid = ink.withValues(alpha: .19);
    final paper = Color(dark ? 0xff253c30 : 0xfff2f2df);

    Paint pen(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void line(double x, double y, double endX, double endY, Color color, [double width = 2]) {
      canvas.drawLine(Offset(x, y), Offset(endX, endY), pen(color, width));
    }

    void dot(double x, double y, double radius, Color color) {
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
    }

    void box(double x, double y, double w, double h, Color fill) {
      final bounds = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h), const Radius.circular(3),
      );
      canvas.drawRRect(bounds, Paint()..color = fill);
      canvas.drawRRect(bounds, pen(ink, 1.5));
    }

    void trace(List<Offset> points, Color color) {
      canvas.drawPath(Path()..addPolygon(points, false), pen(color, 3));
      for (final p in [points.first, points.last]) {
        dot(p.dx, p.dy, 5, color);
        dot(p.dx, p.dy, 2, paper);
      }
    }

    void arrow(double x, double y, double endX, double endY, Color color) {
      line(x, y, endX, endY, color, 2.5);
      final end = Offset(endX, endY);
      final angle = (end - Offset(x, y)).direction;
      for (final turn in [-.55, .55]) {
        canvas.drawLine(end, end - Offset.fromDirection(angle + turn, 9), pen(color, 2.5));
      }
    }

    void guides() {
      for (var y = 24.0; y <= 100; y += 19) {
        line(12, y, 212, y, grid, 1);
      }
    }

    dot(112, 62, 53, faint);
    switch (plate) {
      case _Plate.recovery:
        line(18, 22, 206, 22, grid);
        line(18, 102, 206, 102, ink);
        box(25, 22, 36, 80, pine);
        box(94, 62, 36, 40, gold);
        box(163, 22, 36, 80, pine);
        arrow(66, 28, 89, 54, gold);
        arrow(135, 54, 158, 28, ink);
      case _Plate.candles:
        guides();
        for (final (x, open, close) in const [
          (31.0, 81.0, 55.0), (71.0, 55.0, 74.0), (111.0, 72.0, 26.0),
          (151.0, 26.0, 63.0), (191.0, 63.0, 40.0),
        ]) {
          line(x, math.min(open, close) - 13, x, math.max(open, close) + 16, ink, 3);
          box(x - 10, math.min(open, close), 20, (open - close).abs(), close < open ? pine : gold);
          line(x - 15, open, x, open, ink);
          line(x, close, x + 15, close, ink);
        }
      case _Plate.distance:
        line(16, 88, 204, 88, ink);
        line(16, 30, 204, 30, pine);
        arrow(177, 77, 177, 41, gold);
        arrow(177, 41, 177, 77, gold);
        for (var x = 26.0; x <= 138; x += 8) {
          dot(x, 88 - (x - 26) * 58 / 112, 1.7, pine);
        }
        dot(26, 88, 6, ink);
        dot(138, 30, 6, gold);
      case _Plate.ownership:
      case _Plate.split:
      case _Plate.basket:
        if (plate == _Plate.basket) {
          box(14, 27, 68, 68, pine);
          for (var i = 0; i < 5; i++) {
            box(131 + i * 16.0, 27, 11, 68, [pine, gold, paper, pine, gold][i]);
          }
        } else {
          box(14, 27, 68, 68, pine);
          final count = plate == _Plate.split ? 2 : 4;
          for (var i = 0; i < count * count; i++) {
            final side = 72 / count;
            box(138 + (i % count) * side, 27 + (i ~/ count) * side,
                side - 4, side - 4, i == 0 && count == 4 ? gold : pine);
          }
        }
        arrow(94, 61, 119, 61, ink);
      case _Plate.growth:
      case _Plate.decay:
        guides();
        if (plate == _Plate.growth) {
          line(20, 101, 203, 54, gold, 3);
          canvas.drawPath(Path()..moveTo(20, 101)..quadraticBezierTo(147, 85, 203, 14), pen(ink, 4));
          dot(203, 14, 6, pine);
        } else {
          canvas.drawPath(Path()..moveTo(20, 20)..quadraticBezierTo(200, 41, 203, 100), pen(ink, 4));
          dot(203, 100, 6, gold);
        }
      case _Plate.gap:
        guides();
        line(16, 60, 208, 60, gold);
        trace(const [Offset(16, 35), Offset(47, 15), Offset(85, 40)], ink);
        trace(const [Offset(140, 98), Offset(174, 71), Offset(208, 84)], pine);
        for (var y = 40.0; y <= 100; y += 7) {
          dot(112, y, 1.6, gold);
        }
      case _Plate.costs:
      case _Plate.leverage:
      case _Plate.volume:
      case _Plate.expectation:
        guides();
        final amounts = switch (plate) {
          _Plate.costs => [80, 63, 54, 33, 27],
          _Plate.leverage => [20, 80],
          _Plate.expectation => [9, 17, 41, 70, 85, 70, 41, 17, 9],
          _ => [40, 56, 20, 38, 62, 80, 50, 33],
        };
        final step = 186 / amounts.length;
        for (final (index, height) in amounts.indexed) {
          box(22 + step * index, 100.0 - height, step - 6, height.toDouble(),
              index == amounts.length ~/ 2 ? gold : pine);
        }
      case _Plate.hours:
        line(8, 71, 216, 71, ink);
        canvas.drawArc(const Rect.fromLTWH(34, 10, 156, 122), math.pi, math.pi, false, pen(pine, 2));
        dot(112, 10, 9, gold);
        for (var i = 0; i < 4; i++) {
          final x = 34 + i * 52.0;
          dot(x, 71, 7, ink);
          dot(x, 71, 4, paper);
          line(x - 10, 92, x + 10, 92, pine, 5);
        }
      case _Plate.orders:
      case _Plate.balance:
        line(112, 13, 112, 111, grid);
        final orders = plate == _Plate.orders;
        for (var i = 0; i < 4; i++) {
          final left = [69.0, 34.0, 84.0, 50.0][i];
          final right = orders ? [42.0, 72.0, 40.0, 88.0][i] : left;
          box(104 - left, 19 + i * 23.0, left, 16, pine);
          box(120, 19 + i * 23.0, right, 16, gold);
        }
      case _Plate.coin:
        for (var i = 0; i < 18; i++) {
          final x = 31 + i % 6 * 32.0;
          final y = 30 + i ~/ 6 * 32.0;
          final heads = const {0, 1, 2, 4, 7, 8, 11, 13, 16}.contains(i);
          dot(x, y, 13, ink);
          dot(x, y, 11, heads ? gold : paper);
          if (heads) {
            dot(x, y, 3, ink);
          } else {
            line(x - 4, y, x + 4, y, pine, 3);
          }
        }
      case _Plate.valuation:
      case _Plate.returns:
      case _Plate.flows:
        final flows = plate == _Plate.flows;
        for (final x in [53.0, 171.0]) {
          dot(x, 62, 31, paper);
          final circle = Rect.fromCircle(center: Offset(x, 62), radius: 31);
          canvas.drawOval(circle, pen(ink, 2));
          canvas.drawArc(circle, -math.pi / 2, math.pi * (x < 100 ? 1.4 : .8),
              false, pen(x < 100 ? pine : gold, 11));
        }
        if (flows) {
          arrow(96, 51, 128, 51, ink);
          arrow(128, 73, 96, 73, ink);
        } else if (plate == _Plate.returns) {
          arrow(94, 62, 130, 62, ink);
        } else {
          line(103, 61, 121, 61, ink, 3);
          dot(112, 50, 2, ink);
          dot(112, 72, 2, ink);
        }
      case _Plate.correlation:
      case _Plate.comparison:
        guides();
        trace(const [Offset(19, 73), Offset(58, 42), Offset(95, 59),
          Offset(142, 24), Offset(203, 36)], ink);
        trace([const Offset(19, 89), const Offset(58, 64), const Offset(95, 84),
          Offset(142, plate == _Plate.correlation ? 48 : 71),
          Offset(203, plate == _Plate.correlation ? 60 : 98)], gold);
      case _Plate.fan:
        guides();
        for (var i = -3; i <= 3; i++) {
          final path = Path()..moveTo(19, 62)
              ..quadraticBezierTo(74, 62 + i * 13.0, 201, 62 + i * 17.0);
          canvas.drawPath(path, pen(i == 0 ? ink : i.abs() == 3 ? gold : pine, 2));
        }
        dot(19, 62, 6, ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Illustration old) => plate != old.plate || dark != old.dark;
}
