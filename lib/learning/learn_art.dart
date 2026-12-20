import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/ayre_charts.dart';
import '../widgets/ayre_icons.dart';
import 'learn_design.dart';

part 'chapter_art.dart';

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
    'market',
    'app',
    'risk',
    'psychology',
    'analysis',
    'derivatives',
    'safety',
    'library',
  };

  // Illustration and detail glyph form a stable visual cue for each topic.
  static const _art = <String, (_Plate, AyreGlyph)>{
    'shares': (_Plate.ownership, AyreGlyph.equity),
    'exchange': (_Plate.orders, AyreGlyph.swap),
    'demat': (_Plate.ownership, AyreGlyph.lock),
    'liquidity': (_Plate.orders, AyreGlyph.equity),
    'volume': (_Plate.volume, AyreGlyph.signals),
    'trading_day': (_Plate.hours, AyreGlyph.history),
    'order_types': (_Plate.orders, AyreGlyph.sliders),
    'candlesticks': (_Plate.candles, AyreGlyph.search),
    'support_trend': (_Plate.candles, AyreGlyph.trendUp),
    'news_gaps': (_Plate.gap, AyreGlyph.bell),
    'corporate_actions': (_Plate.pizza, AyreGlyph.equity),
    'bonus_issue': (_Plate.split, AyreGlyph.gain),
    'dividend': (_Plate.ownership, AyreGlyph.gain),
    'indices': (_Plate.basket, AyreGlyph.report),
    'market_cap': (_Plate.valuation, AyreGlyph.equity),
    'sectors': (_Plate.basket, AyreGlyph.bank),
    'holding_styles': (_Plate.hours, AyreGlyph.moon),
    'long_short': (_Plate.comparison, AyreGlyph.swap),
    'index_investing': (_Plate.basket, AyreGlyph.history),
    'levels': (_Plate.ladder, AyreGlyph.handle),
    'gap_stop': (_Plate.gap, AyreGlyph.down),
    'price_path': (_Plate.correlation, AyreGlyph.history),
    'potential_return': (_Plate.distance, AyreGlyph.trendUp),
    'recommendation_card': (_Plate.ticket, AyreGlyph.document),
    'rationale': (_Plate.valuation, AyreGlyph.edit),
    'disclosures': (_Plate.comparison, AyreGlyph.shield),
    'research_limits': (_Plate.expectation, AyreGlyph.search),
    'exit_updates': (_Plate.distance, AyreGlyph.bell),
    'weekly_report_card': (_Plate.returns, AyreGlyph.report),
    'personal_results': (_Plate.comparison, AyreGlyph.profile),
    'risk_win_rate': (_Plate.expectation, AyreGlyph.check),
    'absolute_return': (_Plate.distance, AyreGlyph.equity),
    'loss_recovery': (_Plate.recovery, AyreGlyph.refresh),
    'compounding': (_Plate.growth, AyreGlyph.gain),
    'annualised': (_Plate.growth, AyreGlyph.history),
    'small_sample': (_Plate.coin, AyreGlyph.search),
    'expectancy': (_Plate.expectation, AyreGlyph.report),
    'position_size': (_Plate.leverage, AyreGlyph.sliders),
    'cost_drag': (_Plate.costs, AyreGlyph.loss),
    'diversification': (_Plate.basket, AyreGlyph.shield),
    'correlation': (_Plate.correlation, AyreGlyph.swap),
    'tax_basics': (_Plate.costs, AyreGlyph.bank),
    'fundamentals': (_Plate.comparison, AyreGlyph.bank),
    'revenue': (_Plate.flows, AyreGlyph.gain),
    'balance_sheet': (_Plate.balance, AyreGlyph.bank),
    'cash_flow': (_Plate.flows, AyreGlyph.swap),
    'pe': (_Plate.valuation, AyreGlyph.search),
    'roe': (_Plate.returns, AyreGlyph.bank),
    'debt': (_Plate.leverage, AyreGlyph.bank),
    'results': (_Plate.flows, AyreGlyph.report),
    'behavior_scenarios': (_Plate.comparison, AyreGlyph.history),
    'confirmation_bias': (_Plate.fan, AyreGlyph.search),
    'averaging_down': (_Plate.costs, AyreGlyph.gain),
    'losing_streak': (_Plate.coin, AyreGlyph.loss),
    'outcome_bias': (_Plate.comparison, AyreGlyph.check),
    'survivorship': (_Plate.basket, AyreGlyph.search),
    'myth_fact': (_Plate.coin, AyreGlyph.support),
    'pretrade_checklist': (_Plate.journal, AyreGlyph.check),
    'trade_journal': (_Plate.journal, AyreGlyph.edit),
    'futures_options': (_Plate.distance, AyreGlyph.history),
    'mark_to_market': (_Plate.returns, AyreGlyph.history),
    'call_put': (_Plate.distance, AyreGlyph.swap),
    'option_label': (_Plate.ticket, AyreGlyph.equity),
    'moneyness': (_Plate.balance, AyreGlyph.equity),
    'option_payoff': (_Plate.payoff, AyreGlyph.equity),
    'time_decay': (_Plate.decay, AyreGlyph.history),
    'implied_volatility': (_Plate.fan, AyreGlyph.signals),
    'leverage_lots': (_Plate.leverage, AyreGlyph.equity),
    'contract_settlement': (_Plate.hours, AyreGlyph.bank),
    'sebi_derivatives': (_Plate.costs, AyreGlyph.report),
    'sebi_behaviour': (_Plate.coin, AyreGlyph.report),
    'scams': (_Plate.message, AyreGlyph.mail),
    'impersonation': (_Plate.message, AyreGlyph.lock),
    'performance_claims': (_Plate.growth, AyreGlyph.search),
    'account_safety': (_Plate.message, AyreGlyph.shield),
    'match_roles': (_Plate.orders, AyreGlyph.profile),
    'verify_registration': (_Plate.directory, AyreGlyph.shield),
    'complaints': (_Plate.flows, AyreGlyph.mail),
    'costs': (_Plate.costs, AyreGlyph.equity),
  };

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final topic = concept?.replaceFirst(RegExp(r'^guide/'), '');
    final cover = _subjects.contains(topic)
        ? topic!
        : _subjects.contains(subject)
        ? subject
        : 'library';
    final design = _art[topic];
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: design == null
            ? CustomPaint(
                size: const Size(224, 124),
                painter: _ChapterArt(cover, colors, compact),
              )
            : LayoutBuilder(
                builder: (context, bounds) {
                  final badge = math.min(bounds.maxHeight * .33, 40.0);
                  // Keep the glyph entirely in the side margin of the plate.
                  final margin = (bounds.maxWidth - bounds.maxHeight * 224 / 124) / 2;
                  final showBadge = badge >= 26 && margin >= badge;
                  final drawing = CustomPaint(
                    painter: _Illustration(design.$1, colors, cover),
                    size: const Size(224, 124),
                  );
                  if (compact || !bounds.hasBoundedWidth || !bounds.hasBoundedHeight) {
                    return drawing;
                  }
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      ChartDrawOn(
                        builder: (_, t) => ClipRect(
                          clipper: _RevealPlate(t),
                          child: drawing,
                        ),
                      ),
                      if (showBadge)
                        PositionedDirectional(
                          end: 0,
                          bottom: 0,
                          child: Container(
                            width: badge,
                            height: badge,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(color: colors.line),
                            ),
                            child: AyreIcon(
                              design.$2,
                              size: badge * .58,
                              color: colors.chapterInk(cover),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _RevealPlate extends CustomClipper<Rect> {
  const _RevealPlate(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress, size.height);

  @override
  bool shouldReclip(_RevealPlate old) => old.progress != progress;
}

/// Each composition has a shared drawing scale so it can sit in a wide spread
/// or a narrow cover without changing stroke proportions.
enum _Plate {
  recovery,
  candles,
  distance,
  ownership,
  growth,
  gap,
  costs,
  basket,
  leverage,
  decay,
  hours,
  orders,
  coin,
  volume,
  split,
  balance,
  valuation,
  returns,
  correlation,
  flows,
  fan,
  comparison,
  expectation,
  ticket,
  journal,
  message,
  directory,
  pizza,
  ladder,
  payoff,
}

class _Illustration extends CustomPainter {
  const _Illustration(this.plate, this.colors, this.cover);

  final _Plate plate;
  final LearnColors colors;
  final String cover;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 224, size.height / 124);
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(
      (size.width - 224 * scale) / 2,
      (size.height - 124 * scale) / 2,
    );
    canvas.scale(scale);

    final ink = colors.chapterInk(cover);
    final gold = _accentFor(cover, colors);
    final pine = Color.lerp(ink, colors.paper, colors.dark ? .28 : .35)!;
    final faint = ink.withValues(alpha: colors.dark ? .11 : .08);
    final grid = ink.withValues(alpha: .19);
    final paper = colors.paper;

    Paint pen(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(width, .9 / scale)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void line(
      double x,
      double y,
      double endX,
      double endY,
      Color color, [
      double width = 2,
    ]) {
      canvas.drawLine(Offset(x, y), Offset(endX, endY), pen(color, width));
    }

    void dot(double x, double y, double radius, Color color) {
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
    }

    void box(double x, double y, double w, double h, Color fill) {
      final bounds = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        const Radius.circular(3),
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
        canvas.drawLine(
          end,
          end - Offset.fromDirection(angle + turn, 9),
          pen(color, 2.5),
        );
      }
    }

    void guides() {
      if (size.width < 80) return;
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
          (31.0, 81.0, 55.0),
          (71.0, 55.0, 74.0),
          (111.0, 72.0, 26.0),
          (151.0, 26.0, 63.0),
          (191.0, 63.0, 40.0),
        ]) {
          line(
            x,
            math.min(open, close) - 13,
            x,
            math.max(open, close) + 16,
            ink,
            3,
          );
          box(
            x - 10,
            math.min(open, close),
            20,
            (open - close).abs(),
            close < open ? pine : gold,
          );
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
      case _Plate.basket:
        for (var i = 0; i < 5; i++) {
          final h = [35.0, 48.0, 66.0, 42.0, 55.0][i];
          box(52 + i * 25.0, 76 - h, 20, h, [pine, gold, paper, pine, gold][i]);
        }
        final basket = Path()
          ..addPolygon(const [
            Offset(29, 59),
            Offset(195, 59),
            Offset(176, 108),
            Offset(48, 108),
          ], true);
        canvas.drawPath(basket, Paint()..color = paper);
        canvas.drawPath(basket, pen(ink, 3));
        for (var i = -3; i <= 3; i++) {
          line(112 + i * 20.0, 70, 112 + i * 17.0, 97, pine, 5);
        }
        box(24, 55, 176, 8, ink);
      case _Plate.ownership:
      case _Plate.split:
        box(14, 27, 68, 68, pine);
        final count = plate == _Plate.split ? 2 : 4;
        for (var i = 0; i < count * count; i++) {
          final side = 72 / count;
          box(
            138 + (i % count) * side,
            27 + (i ~/ count) * side,
            side - 4,
            side - 4,
            i == 0 && count == 4 ? gold : pine,
          );
        }
        if (plate == _Plate.split) line(48, 27, 48, 95, paper, 4);
        arrow(94, 61, 119, 61, ink);
      case _Plate.pizza:
        for (final x in [49.0, 175.0]) {
          dot(x, 62, 39, gold);
          dot(x, 62, 34, paper);
          for (var i = 0; i < 8; i++) {
            final p =
                Offset(x, 62) +
                Offset.fromDirection((i + .5) * math.pi / 4, 22);
            dot(p.dx, p.dy, 5, i.isEven ? pine : gold);
          }
          if (x > 100) line(x, 21, x, 103, ink, 4);
        }
        arrow(98, 62, 126, 62, ink);
      case _Plate.message:
        box(19, 14, 146, 76, paper);
        line(40, 33, 122, 33, ink, 4);
        line(40, 52, 107, 52, pine, 4);
        line(40, 71, 86, 71, pine, 4);
        canvas.drawPath(
          Path()
            ..moveTo(42, 90)
            ..lineTo(42, 108)
            ..lineTo(67, 90),
          pen(ink, 2),
        );
        dot(163, 71, 36, gold);
        line(163, 51, 163, 76, paper, 7);
        dot(163, 89, 4, paper);
      case _Plate.directory:
        box(17, 20, 164, 80, paper);
        dot(54, 49, 14, pine);
        box(32, 68, 44, 15, pine);
        for (var i = 0; i < 3; i++) {
          line(92, 41 + i * 17.0, 150, 41 + i * 17.0, ink, 3);
        }
        line(174, 85, 200, 111, ink, 9);
        dot(158, 69, 26, ink);
        dot(158, 69, 22, paper);
        line(147, 69, 154, 76, gold, 4);
        line(154, 76, 168, 62, gold, 4);
      case _Plate.ticket:
        box(22, 22, 180, 80, paper);
        for (var i = 0; i < 7; i++) {
          dot(148, 33 + i * 10.0, 2, ink);
        }
        box(35, 37, 88, 9, pine);
        for (var i = 0; i < 3; i++) {
          box(35 + i * 32.0, 60, 24, 24, i == 1 ? gold : paper);
        }
        for (var i = 0; i < 7; i++) {
          line(160 + i * 5.0, 36, 160 + i * 5.0, 88, ink, i.isEven ? 3 : 1.5);
        }
      case _Plate.journal:
        box(47, 13, 135, 100, pine);
        box(42, 9, 135, 100, paper);
        for (var i = 0; i < 5; i++) {
          line(34, 21 + i * 19.0, 52, 21 + i * 19.0, ink, 4);
        }
        for (var i = 0; i < 3; i++) {
          final y = 25 + i * 27.0;
          box(67, y, 15, 15, i < 2 ? gold : paper);
          line(94, y + 8, 156, y + 8, pine, 4);
        }
      case _Plate.ladder:
        canvas.drawRect(
          const Rect.fromLTWH(26, 16, 170, 56),
          Paint()..color = faint,
        );
        canvas.drawRect(
          const Rect.fromLTWH(26, 72, 170, 28),
          Paint()..color = colors.loss.withValues(alpha: .15),
        );
        for (final (y, color) in [
          (16.0, colors.gain),
          (72.0, ink),
          (100.0, colors.loss),
        ]) {
          line(26, y, 196, y, color, 2.5);
          dot(161, y, 9, color);
          dot(161, y, 4, paper);
        }
      case _Plate.payoff:
        guides();
        line(17, 68, 207, 68, ink);
        canvas.drawPath(
          Path()..addPolygon(const [
            Offset(20, 68),
            Offset(20, 94),
            Offset(102, 94),
            Offset(128, 68),
          ], true),
          Paint()..color = colors.loss.withValues(alpha: .25),
        );
        canvas.drawPath(
          Path()..addPolygon(const [
            Offset(128, 68),
            Offset(184, 12),
            Offset(184, 68),
          ], true),
          Paint()..color = faint,
        );
        line(20, 94, 102, 94, colors.loss, 3);
        line(102, 94, 128, 68, colors.loss, 3);
        line(128, 68, 184, 12, colors.gain, 3);
        dot(128, 68, 6, gold);
      case _Plate.growth:
      case _Plate.decay:
        guides();
        if (plate == _Plate.growth) {
          line(20, 101, 203, 54, gold, 3);
          canvas.drawPath(
            Path()
              ..moveTo(20, 101)
              ..quadraticBezierTo(147, 85, 203, 14),
            pen(ink, 4),
          );
          dot(203, 14, 6, pine);
        } else {
          canvas.drawPath(
            Path()
              ..moveTo(20, 20)
              ..quadraticBezierTo(200, 41, 203, 100),
            pen(ink, 4),
          );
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
          box(
            22 + step * index,
            100.0 - height,
            step - 6,
            height.toDouble(),
            index == amounts.length ~/ 2 ? gold : pine,
          );
        }
      case _Plate.hours:
        line(8, 71, 216, 71, ink);
        canvas.drawArc(
          const Rect.fromLTWH(34, 10, 156, 122),
          math.pi,
          math.pi,
          false,
          pen(pine, 2),
        );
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
          canvas.drawArc(
            circle,
            -math.pi / 2,
            math.pi * (x < 100 ? 1.4 : .8),
            false,
            pen(x < 100 ? pine : gold, 11),
          );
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
        trace(const [
          Offset(19, 73),
          Offset(58, 42),
          Offset(95, 59),
          Offset(142, 24),
          Offset(203, 36),
        ], ink);
        trace([
          const Offset(19, 89),
          const Offset(58, 64),
          const Offset(95, 84),
          Offset(142, plate == _Plate.correlation ? 48 : 71),
          Offset(203, plate == _Plate.correlation ? 60 : 98),
        ], gold);
      case _Plate.fan:
        guides();
        for (var i = -3; i <= 3; i++) {
          final path = Path()
            ..moveTo(19, 62)
            ..quadraticBezierTo(74, 62 + i * 13.0, 201, 62 + i * 17.0);
          canvas.drawPath(
            path,
            pen(
              i == 0
                  ? ink
                  : i.abs() == 3
                  ? gold
                  : pine,
              2,
            ),
          );
        }
        dot(19, 62, 6, ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Illustration old) =>
      plate != old.plate ||
      cover != old.cover ||
      colors.dark != old.colors.dark ||
      colors.forest != old.colors.forest ||
      colors.gain != old.colors.gain ||
      colors.loss != old.colors.loss ||
      colors.gold != old.colors.gold ||
      colors.paper != old.colors.paper;
}
