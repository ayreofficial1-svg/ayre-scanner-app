import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/illustrations/risk_graphics.dart';
import 'package:ayre_scanner/features/learning/labs/lab_memory.dart';
import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/lessons/story_choice.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/animations/spring.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

part 'order_types.dart';
part 'candlesticks.dart';
part 'support_and_trend.dart';

Widget? buildMechanicsLab(String key) => switch (key) {
  'trading_day' => const _TradingDayLab(),
  'order_types' => const _OrderTypesLab(),
  'candlesticks' => const _CandlesticksLab(),
  'support_trend' => const _SupportTrendLab(),
  _ => null,
};

class _TradingDayLab extends StatefulWidget {
  const _TradingDayLab();

  @override
  State<_TradingDayLab> createState() => _TradingDayLabState();
}

class _TradingDayLabState extends State<_TradingDayLab> {
  static const _stages = [
    (
      'Pre-open',
      AyreGlyph.sun,
      'Before the market opens, an opening auction collects buy and sell '
          'orders to work out a starting price.',
    ),
    (
      'Regular session',
      AyreGlyph.swap,
      'A buyer and a seller agree to trade five shares at ₹80 each. '
          'Their orders match.',
    ),
    (
      'Possible pause',
      AyreGlyph.pause,
      'A circuit breaker can pause trading across the market. A price '
          'band limits how far the price of one share can move.',
    ),
    (
      'Close',
      AyreGlyph.sun,
      'Trading ends for the regular session, and the exchange works out a '
          'closing price.',
    ),
    (
      'T+1 settlement',
      AyreGlyph.bank,
      'The cash and shares change hands on the next settlement business '
          'day. A holiday can move that date.',
    ),
  ];
  late int _index = LabMemory.read(context, 'day', 0).clamp(0, 4);

  void _choose(int next) {
    setState(() => _index = next);
    LabMemory.save(context, 'day', next);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final stage = _stages[_index];
    final (first, second, icon) = switch (_index) {
      0 => ('Bids', 'Asks', AyreGlyph.equity),
      1 => ('Buyer', 'Seller', AyreGlyph.swap),
      2 => ('Orders', 'Trades', AyreGlyph.pause),
      3 => ('Trades', 'Close', AyreGlyph.sliders),
      _ => ('Buyer', 'Seller', AyreGlyph.equity),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        AyreText('Choose a stage to follow the trade.', style: c.meta),
        LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth < _stages.length * AppSpace.minTarget) {
              return _Choices(
                labels: [for (final stage in _stages) stage.$1],
                selected: _index,
                onSelect: _choose,
              );
            }
            return SpringValue(
              value: _index / (_stages.length - 1),
              builder: (_, progress, child) =>
                  LabDrawing(painter: _DayTrack(progress, c), child: child),
              child: Row(
                textDirection: TextDirection.ltr,
                children: [
                  for (final (index, item) in _stages.indexed)
                    Expanded(
                      child: Semantics(
                        selected: index == _index,
                        child: IconButton(
                          tooltip:
                              'Stage ${index + 1} of ${_stages.length}, ${item.$1}',
                          iconSize: 34,
                          icon: CircleAvatar(
                            radius: 17,
                            backgroundColor: index == _index
                                ? c.accent
                                : c.raised,
                            child: AyreIcon(
                              item.$2,
                              size: 20,
                              color: index == _index ? c.onAccent : c.muted,
                            ),
                          ),
                          onPressed: () => _choose(index),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              AyreText('${_index + 1} · ${stage.$1}', style: c.sectionTitle),
              AyreText(stage.$3, style: c.reading),
            ],
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            AyreText(first, style: c.label),
            AyreText(second, style: c.label),
          ],
        ),
        TweenAnimationBuilder<double>(
          key: ValueKey(_index),
          duration: _index == 2 || MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 540),
          tween: Tween(begin: 0, end: 1),
          curve: Curves.easeInOut,
          builder: (_, t, _) => ExcludeSemantics(
            child: Column(
              children: [
                _Transfer(
                  icon: icon,
                  position: _index == 2
                      ? .5
                      : _index == 4
                      ? t
                      : t / 2,
                  halted: _index == 2,
                ),
                if (_index == 4)
                  _Transfer(
                    icon: AyreGlyph.document,
                    position: 1 - t,
                    reverse: true,
                  ),
              ],
            ),
          ),
        ),
        if (_index == 4)
          AyreText(
            '₹400 to the seller · 5 shares to the buyer',
            style: c.label,
          ),
      ],
    );
  }
}

class _DayTrack extends CustomPainter {
  const _DayTrack(this.progress, this.c);
  final double progress;
  final LearnColors c;
  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(size.width * .1, size.height / 2);
    final end = Offset(size.width * .9, size.height / 2);
    final paint = Paint()
      ..strokeWidth = 3
      ..color = c.line;
    canvas.drawLine(start, end, paint);
    canvas.drawLine(
      start,
      Offset.lerp(start, end, progress)!,
      paint..color = c.dark ? c.progress : c.forest,
    );
  }

  @override
  bool shouldRepaint(_DayTrack old) => old.progress != progress || old.c != c;
}

class _Transfer extends StatelessWidget {
  const _Transfer({
    required this.icon,
    required this.position,
    this.reverse = false,
    this.halted = false,
  });

  final AyreGlyph icon;
  final double position;
  final bool reverse;
  final bool halted;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return SizedBox(
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 8,
            right: 8,
            child: Container(height: 2, color: c.line),
          ),
          if (!halted)
            Align(
              alignment: reverse ? Alignment.centerLeft : Alignment.centerRight,
              child: AyreIcon(
                reverse ? AyreGlyph.back : AyreGlyph.forward,
                size: 18,
                color: c.muted,
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Align(
              alignment: Alignment(position * 2 - 1, 0),
              child: CircleAvatar(
                backgroundColor: c.ink,
                foregroundColor: c.paper,
                radius: 18,
                child: AyreIcon(icon, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
