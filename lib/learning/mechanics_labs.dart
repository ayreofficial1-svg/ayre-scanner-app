import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/spring.dart';
import 'lab_memory.dart';
import 'learn_design.dart';
import 'risk_graphics.dart';
import 'story_choice.dart';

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

class _OrderTypesLab extends StatefulWidget {
  const _OrderTypesLab();

  @override
  State<_OrderTypesLab> createState() => _OrderTypesLabState();
}

class _OrderTypesLabState extends State<_OrderTypesLab> {
  static const _orders = [
    'Market buy',
    'Limit buy at ₹40',
    'SL sell',
    'SL-M sell',
    'GTT sell',
  ];
  late int _order = LabMemory.read(context, 'type', 0).clamp(0, 4);
  late int _ask = LabMemory.read(context, 'ask', 42).clamp(36, 46);
  late int _bid = LabMemory.read(context, 'bid', 92).clamp(88, 102);
  late bool _sent = LabMemory.read(context, 'sent', false);
  int _round = 0;

  bool get _buy => _order < 2;
  void _adjust(String key, int value) {
    setState(() {
      switch (key) {
        case 'type':
          _order = value;
        case 'ask':
          _ask = value;
        case 'bid':
          _bid = value;
      }
      _sent = false;
    });
    LabMemory.save(context, key, value);
    LabMemory.save(context, 'sent', false);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final bid = _buy ? _ask - 1 : _bid;
    final ask = bid + 1;
    final trigger = !_buy && bid <= 95;
    final fills = switch (_order) {
      0 => true,
      1 => ask <= 40,
      3 => trigger,
      _ => trigger && bid >= 94,
    };
    final reason = switch (_order) {
      0 => 'A market buy takes the lowest price any seller is asking.',
      1 =>
        fills
            ? 'A seller accepts ₹40 or less.'
            : 'The lowest ask is above your ₹40 limit.',
      _ when !trigger => 'The latest trade is above the ₹95 trigger.',
      3 => 'At ₹95 or below, the market sell takes the best bid.',
      _ =>
        fills
            ? 'The trigger fired, and the bid meets your ₹94 minimum.'
            : 'The order triggered, but the bid is below ₹94.',
    };
    final result = fills
        ? 'Filled at ₹${_buy ? ask : bid}'
        : !trigger && !_buy
        ? 'Waiting for ₹95'
        : _buy
        ? 'Waiting for ₹40 or less'
        : 'Waiting for ₹94 or more';
    final price = _buy ? ask : bid;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Choices(
          labels: const ['Buy one share', 'Sell triggers'],
          selected: _buy ? 0 : 1,
          onSelect: (side) {
            if ((side == 0) != _buy) _adjust('type', side == 0 ? 0 : 2);
          },
        ),
        Divider(height: 1, color: c.line),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = _buy ? 0 : 2; i < (_buy ? 2 : _orders.length); i++)
              StoryChoice(
                label: _buy ? _orders[i] : const ['SL', 'SL-M', 'GTT'][i - 2],
                selected: _order == i,
                onTap: () => _adjust('type', i),
              ),
          ],
        ),
        if (!_buy)
          AyreText(switch (_order) {
            2 =>
              'Stop loss (SL) · At ₹95 or below, a limit order offers '
                  'one share for at least ₹94.',
            3 =>
              'Stop loss market (SL-M) · At ₹95 or below, a market '
                  'order seeks the best available bid for one share.',
            _ =>
              'Good till triggered (GTT) · At ₹95 or below, the broker '
                  'in this example sends a limit sell for at least ₹94.',
          }, style: c.reading),
        TweenAnimationBuilder<double>(
          key: ValueKey((_round, _sent)),
          duration: !_sent || _round == 0 || reduced
              ? Duration.zero
              : AppMotion.chartDraw,
          tween: Tween(begin: 0, end: _sent ? 1 : 0),
          curve: Curves.easeInOutCubic,
          builder: (context, t, _) {
            final done = _sent && t >= 1;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Semantics(
                  liveRegion: true,
                  child: AyreText(
                    done
                        ? result
                        : _sent
                        ? 'Sending…'
                        : _orders[_order],
                    style: c.sectionTitle,
                  ),
                ),
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Expanded(
                      child: Text(
                        'Bids',
                        style: c.label,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Asks',
                        style: c.label,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                LabDrawing(
                  painter: _BookDepth(c, _buy, t, fills),
                  child: Column(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Row(
                          textDirection: TextDirection.ltr,
                          children: [
                            for (final buySide in [true, false])
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: AyreText(
                                    '₹${buySide ? bid - i : ask + i}',
                                    textAlign: TextAlign.center,
                                    style: i == 0 ? c.label : c.meta,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      const SizedBox(height: 44),
                    ],
                  ),
                ),
                if (done)
                  AyreText(reason, style: c.reading)
                else
                  AyreText(
                    'Best ${_buy ? 'ask' : 'bid'} · ₹$price',
                    style: c.meta,
                  ),
              ],
            );
          },
        ),
        AyreSlider(
          title: _buy ? 'Lowest ask' : 'Opening bid',
          min: _buy ? 36 : 88,
          max: _buy ? 46 : 102,
          value: price.toDouble(),
          onChanged: (v) => _adjust(_buy ? 'ask' : 'bid', v.round()),
        ),
        AyreButton(
          label: 'Try this order',
          onPressed: () {
            setState(() {
              _sent = true;
              _round++;
            });
            LabMemory.save(context, 'sent', true);
          },
        ),
        if (!_buy)
          Text(
            'Here the latest trade equals the opening bid. Compare ₹92 '
            'with ₹95. Trigger rules can vary.',
            style: c.meta,
          ),
      ],
    );
  }
}

class _BookDepth extends CustomPainter {
  const _BookDepth(this.c, this.buy, this.progress, this.fills);
  final LearnColors c;
  final bool buy;
  final double progress;
  final bool fills;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 2;
    final row = (size.height - 44) / 3;
    final pen = Paint();
    for (var i = 0; i < 3; i++) {
      for (final bid in [true, false]) {
        final width = (w - 5) * (bid ? [.56, .82, .69] : [.8, .57, 1.0])[i];
        final rect = Rect.fromLTWH(
          bid ? w - width - 2 : w + 2,
          i * row + 2,
          width,
          row - 4,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          pen..color = bid ? c.sage : c.raised,
        );
      }
    }
    final start = Offset(w, size.height - 22);
    final end = Offset(w * (buy ? 1.85 : .15), row / 2);
    final at = Offset.lerp(start, end, fills ? progress : progress * .17)!;
    canvas.drawLine(
      start,
      at,
      pen
        ..color = c.gold
        ..strokeWidth = 2,
    );
    canvas.drawCircle(at, 10, pen..color = c.paper);
    canvas.drawCircle(
      at,
      7,
      pen..color = fills && progress == 1 ? c.forest : c.gold,
    );
  }

  @override
  bool shouldRepaint(_BookDepth old) =>
      c != old.c ||
      progress != old.progress ||
      buy != old.buy ||
      fills != old.fills;
}

class _NumberControl extends StatelessWidget {
  const _NumberControl({
    required this.name,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String name;
  final int min;
  final int max;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => AyreSlider(
    title: name,
    min: min.toDouble(),
    max: max.toDouble(),
    value: value.toDouble(),
    onChanged: (next) => onChanged(next.round()),
  );
}

typedef _Candle = ({int open, int high, int low, int close});

class _CandlesticksLab extends StatefulWidget {
  const _CandlesticksLab();

  @override
  State<_CandlesticksLab> createState() => _CandlesticksLabState();
}

class _CandlesticksLabState extends State<_CandlesticksLab> {
  static const _candles = <_Candle>[
    (open: 91, high: 102, low: 88, close: 99),
    (open: 100, high: 110, low: 96, close: 106),
    (open: 106, high: 110, low: 94, close: 101),
    (open: 102, high: 112, low: 98, close: 110),
  ];
  late int _selected = LabMemory.read(context, 'candle', 1).clamp(0, 3);
  late int _field = LabMemory.read(context, 'part', 3).clamp(0, 3);
  late bool _highFirst = LabMemory.read(context, 'highFirst', false);
  late final _examples = <_Candle>[
    for (final (i, c) in _candles.indexed)
      (
        open: LabMemory.read(context, '$i.open', c.open).clamp(86, 114),
        high: LabMemory.read(context, '$i.high', c.high).clamp(86, 114),
        low: LabMemory.read(context, '$i.low', c.low).clamp(86, 114),
        close: LabMemory.read(context, '$i.close', c.close).clamp(86, 114),
      ),
  ];

  static const _fields = ['Open', 'High', 'Low', 'Close'];

  void _choose(int i) {
    setState(() => _selected = i);
    LabMemory.save(context, 'candle', i);
  }

  void _select(int i) {
    if (i == _field) return;
    setState(() => _field = i);
    LabMemory.save(context, 'part', i);
  }

  void _update(_Candle next) {
    setState(() => _examples[_selected] = next);
    LabMemory.save(context, '$_selected.open', next.open);
    LabMemory.save(context, '$_selected.high', next.high);
    LabMemory.save(context, '$_selected.low', next.low);
    LabMemory.save(context, '$_selected.close', next.close);
  }

  void _move(int field, int value) {
    final current = _examples[_selected];
    final open = field == 0 ? value : current.open;
    final close = field == 3 ? value : current.close;
    _select(field);
    _update((
      open: open,
      close: close,
      high: math.max(field == 1 ? value : current.high, math.max(open, close)),
      low: math.min(field == 2 ? value : current.low, math.min(open, close)),
    ));
  }

  // Both paths end at the same candle. Only the middle two prices swap.
  List<int> _path(_Candle candle) => [
    candle.open,
    _highFirst ? candle.high : candle.low,
    _highFirst ? candle.low : candle.high,
    candle.close,
  ];

  _Candle _formation(_Candle candle, double progress) {
    final prices = _path(candle);
    final step = (progress * 3).floor().clamp(0, 2);
    final previous = prices[step];
    final last =
        (previous + (prices[step + 1] - previous) * (progress * 3 - step))
            .round();
    final seen = [...prices.take(step + 1), last];
    return (
      open: candle.open,
      high: seen.reduce(math.max),
      low: seen.reduce(math.min),
      close: last,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final candle = _examples[_selected];
    final values = [candle.open, candle.high, candle.low, candle.close];
    final lower = [86, math.max(candle.open, candle.close), 86, 86];
    final upper = [114, 114, math.min(candle.open, candle.close), 114];
    final direction = candle.close == candle.open
        ? 'Flat '
        : candle.close > candle.open
        ? 'Up ↑ +'
        : 'Down ↓ −';
    final difference = (candle.close - candle.open).abs();
    final explanations = [
      'Body · The opening price is where the candle starts. The body runs '
          'from the open to the close.',
      candle.high == lower[1]
          ? 'High · The top of the body is the highest price. There is no '
                'upper wick.'
          : 'Upper wick · The top end of the wick marks the highest price '
                'reached.',
      candle.low == upper[2]
          ? 'Low · The bottom of the body is the lowest price. There is no '
                'lower wick.'
          : 'Lower wick · The bottom end of the wick marks the lowest price '
                'reached.',
      candle.close == candle.open
          ? 'Body · Trading finished at the same price where it started. '
                'The body is a flat line.'
          : 'Body · The closing price is where the candle ends. If you move '
                'it past the open, the direction of the candle changes.',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Semantics(
          liveRegion: true,
          child: AyreText(
            'Candle ${_selected + 1} · $direction₹$difference',
            style: c.sectionTitle,
          ),
        ),
        AyreText(
          'Open ₹${candle.open} · High ₹${candle.high} · '
          'Low ₹${candle.low} · Close ₹${candle.close}',
          style: c.label,
        ),
        Text(
          'Drag a price label or tap it and edit its value below. '
          'Tap a wick or the body to explore it.',
          style: c.meta,
        ),
        LayoutBuilder(
          builder: (_, constraints) {
            const height = 268.0;
            const px = (height - 56) / 28;
            final width = constraints.maxWidth;
            final rail = math.min(92.0, width * .35);
            final points = [
              for (final price in values) 28 + (114 - price) * px,
            ];
            final labels = [...points];
            // Keep handles apart even when the open, close and extremes coincide.
            void separate(int a, int b) {
              if (labels[a] > labels[b]) {
                separate(b, a);
                return;
              }
              if (labels[b] - labels[a] >= 52) return;
              final middle = ((labels[a] + labels[b]) / 2).clamp(
                52.0,
                height - 52,
              );
              labels[a] = middle - 26;
              labels[b] = middle + 26;
            }

            separate(1, 2);
            separate(0, 3);
            return SizedBox(
              height: height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      excludeFromSemantics: true,
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (event) {
                        final y = event.localPosition.dy;
                        final start = math.min(points.first, points.last);
                        final end = math.max(points.first, points.last);
                        _select(
                          y < start - 3
                              ? 1
                              : y > end + 3
                              ? 2
                              : (points.first - y).abs() <
                                    (points.last - y).abs()
                              ? 0
                              : 3,
                        );
                      },
                      child: LabDrawing(
                        painter: _Anatomy(c, rail, points, labels, _field),
                      ),
                    ),
                  ),
                  for (var i = 0; i < 4; i++)
                    Positioned(
                      key: ValueKey(i),
                      left: i == 1 || i == 2 ? 0 : width - rail,
                      top: labels[i] - 24,
                      width: rail,
                      height: 48,
                      child: _PriceHandle(
                        label: _fields[i],
                        value: values[i],
                        min: lower[i],
                        max: upper[i],
                        selected: i == _field,
                        pixelsPerRupee: px,
                        onSelected: () => _select(i),
                        onChanged: (value) => _move(i, value),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        Semantics(
          liveRegion: true,
          child: AyreText(explanations[_field], style: c.reading),
        ),
        _NumberControl(
          name: _fields[_field],
          value: values[_field],
          min: lower[_field],
          max: upper[_field],
          onChanged: (v) => _move(_field, v),
        ),
        _Choices(
          labels: [for (var i = 1; i <= _examples.length; i++) 'Candle $i'],
          selected: _selected,
          onSelect: _choose,
        ),
        LearnDisclosure(
          title: 'Replay the same candle two ways',
          subtitle: 'Choose which price comes first, then press play.',
          child: LearnPlayback(
            key: ValueKey((_selected, candle, _highFirst)),
            builder: (context, progress) {
              final frame = _formation(candle, progress);
              final prices = [..._examples]..[_selected] = frame;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  _Choices(
                    labels: const ['Low first', 'High first'],
                    selected: _highFirst ? 1 : 0,
                    onSelect: (choice) {
                      if ((choice == 1) == _highFirst) return;
                      setState(() => _highFirst = choice == 1);
                      LabMemory.save(context, 'highFirst', _highFirst);
                    },
                  ),
                  AyreText(
                    _path(candle).map((n) => '₹$n').join(' → '),
                    style: c.label,
                  ),
                  AyreText(
                    'Open ₹${frame.open} · High ₹${frame.high} · '
                    'Low ₹${frame.low} · ${progress == 1 ? 'Close' : 'Latest'} ₹${frame.close}',
                    style: c.meta,
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTapUp: (event) {
                        final slot =
                            event.localPosition.dx / constraints.maxWidth;
                        _choose(
                          (slot * prices.length).floor().clamp(
                            0,
                            prices.length - 1,
                          ),
                        );
                      },
                      child: SizedBox(
                        height: 144,
                        width: double.infinity,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _CandlePainter(
                              prices,
                              _selected,
                              context.tokens,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        AyreButton(
          kind: AyreButtonKind.outline,
          onPressed: () => _update(_candles[_selected]),
          label: 'Reset this candle',
        ),
      ],
    );
  }
}

class _Anatomy extends CustomPainter {
  const _Anatomy(this.c, this.rail, this.points, this.labels, this.part);
  final LearnColors c;
  final double rail;
  final List<double> points;
  final List<double> labels;
  final int part;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final half = math.min(21.0, (x - rail) * .46);
    final fill = points[0] == points[3]
        ? c.ink
        : points[0] > points[3]
        ? c.gain
        : c.loss;
    final brush = Paint()
      ..color = fill
      ..strokeWidth = 3;
    canvas.drawLine(Offset(x, points[1]), Offset(x, points[2]), brush);
    canvas.drawRect(
      Rect.fromLTRB(
        x - half,
        math.min(points.first, points.last) - 1,
        x + half,
        math.max(points.first, points.last) + 1,
      ),
      brush,
    );
    for (var i = 0; i < 4; i++) {
      final wick = i == 1 || i == 2;
      final handle = Offset(wick ? rail : size.width - rail, labels[i]);
      final point = Offset(wick ? x : x + half, points[i]);
      brush
        ..color = i == part ? c.gold : c.muted
        ..strokeWidth = i == part ? 2 : 1;
      canvas.drawLine(handle, point, brush);
      canvas.drawCircle(point, i == part ? 6 : 3, brush);
      if (i == part) canvas.drawCircle(point, 2.5, brush..color = c.paper);
    }
  }

  @override
  bool shouldRepaint(_Anatomy old) =>
      old.points != points || old.part != part || old.c != c;
}

/// The chart can still scroll vertically outside the individual handles.
/// Deltas in global pixels avoid jumps when a handle moves under the finger.
class _PriceHandle extends StatefulWidget {
  const _PriceHandle({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.pixelsPerRupee,
    required this.selected,
    required this.onSelected,
    required this.onChanged,
  });
  final String label;
  final int value, min, max;
  final double pixelsPerRupee;
  final bool selected;
  final VoidCallback onSelected;
  final ValueChanged<int> onChanged;

  @override
  State<_PriceHandle> createState() => _PriceHandleState();
}

class _PriceHandleState extends State<_PriceHandle> {
  int _startValue = 0;
  int _last = 0;
  double? _startY;

  void _end() => setState(() => _startY = null);
  void _move(int next) {
    if (next < widget.min || next > widget.max) return;
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final raised = _startY != null;
    final ink = widget.selected ? c.onAccent : c.ink;
    final up = widget.value < widget.max;
    final down = widget.value > widget.min;
    return LabHandle(
      title: widget.label,
      price: widget.value,
      selected: widget.selected,
      onSelect: widget.onSelected,
      raise: up ? () => _move(widget.value + 1) : null,
      lower: down ? () => _move(widget.value - 1) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onSelected,
        onVerticalDragStart: (event) {
          widget.onSelected();
          _last = _startValue = widget.value;
          setState(() => _startY = event.globalPosition.dy);
        },
        onVerticalDragCancel: _end,
        onVerticalDragEnd: (_) => _end(),
        onVerticalDragUpdate: (event) {
          if (_startY == null) return;
          final delta =
              (_startY! - event.globalPosition.dy) / widget.pixelsPerRupee;
          final next = (_startValue + delta.round()).clamp(
            widget.min,
            widget.max,
          );
          if (_last != next) {
            _last = next;
            _move(next);
          }
        },
        child: SpringValue(
          spring: AppSpring.toggleKnob,
          value: raised ? 1.07 : 1.0,
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.selected ? c.accent : c.surface,
              borderRadius: AppShape.field,
              border: Border.all(
                color: widget.selected ? c.accent : c.fieldBorder,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    AyreText(widget.label, style: c.meta.copyWith(color: ink)),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AyreIcon(AyreGlyph.handle, size: 14, color: ink),
                        AyreText(
                          '₹${widget.value}',
                          style: c.label.copyWith(color: ink),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CandlePainter extends CustomPainter {
  const _CandlePainter(this.candles, this.selected, this.tokens);

  final List<_Candle> candles;
  final int selected;
  final AppThemeTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / candles.length;
    double y(int quote) => 8 + (114 - quote) / 28 * (size.height - 16);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          slot * selected + 2,
          0,
          math.max(0, slot - 4),
          size.height,
        ),
        const Radius.circular(9),
      ),
      Paint()..color = tokens.accentSoft,
    );
    for (var i = 0; i < candles.length; i++) {
      final candle = candles[i];
      final center = slot * (i + 0.5);
      final halfWidth = math.min(12.0, slot * 0.28);
      final fill = Paint()
        ..color = candle.close == candle.open
            ? tokens.foregroundMuted
            : candle.close > candle.open
            ? tokens.positive
            : tokens.negative;
      canvas.drawLine(
        Offset(center, y(candle.high)),
        Offset(center, y(candle.low)),
        fill..strokeWidth = 2,
      );
      canvas.drawLine(
        Offset(center - halfWidth * 1.55, y(candle.open)),
        Offset(center, y(candle.open)),
        fill,
      );
      canvas.drawLine(
        Offset(center, y(candle.close)),
        Offset(center + halfWidth * 1.55, y(candle.close)),
        fill,
      );
      canvas.drawRect(
        Rect.fromLTRB(
          center - halfWidth,
          y(math.max(candle.open, candle.close)),
          center + halfWidth,
          y(math.min(candle.open, candle.close)),
        ),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_CandlePainter oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.tokens != tokens ||
      oldDelegate.candles[selected] != candles[selected];
}

enum _Guide {
  support('Support'),
  resistance('Resistance'),
  trend('Trend end');

  const _Guide(this.label);

  final String label;
}

class _SupportTrendLab extends StatefulWidget {
  const _SupportTrendLab();

  @override
  State<_SupportTrendLab> createState() => _SupportTrendLabState();
}

class _SupportTrendLabState extends State<_SupportTrendLab> {
  late bool _reveal = LabMemory.read(context, 'reveal', false);
  late _Guide _guide =
      _Guide.values[LabMemory.read(context, 'guide', 0).clamp(0, 2)];
  late double _support = LabMemory.read(
    context,
    'support',
    92.0,
  ).clamp(80.0, 118.0);
  late double _resistance = LabMemory.read(
    context,
    'resistance',
    111.0,
  ).clamp(_support + 2, 120.0);
  late double _trendEnd = LabMemory.read(
    context,
    'trend',
    106.0,
  ).clamp(80.0, 120.0);

  void _choose(_Guide guide) {
    if (guide == _guide) return;
    setState(() => _guide = guide);
    LabMemory.save(context, 'guide', guide.index);
  }

  double get _minimum => _guide == _Guide.resistance ? _support + 2 : 80;
  double get _maximum => _guide == _Guide.support ? _resistance - 2 : 120;
  double get _chosenValue => switch (_guide) {
    _Guide.support => _support,
    _Guide.resistance => _resistance,
    _Guide.trend => _trendEnd,
  };

  void _move(double value, [_Guide? guide]) {
    if (guide != null) _choose(guide);
    final bounded = value.roundToDouble().clamp(_minimum, _maximum);
    setState(() {
      switch (_guide) {
        case _Guide.support:
          _support = bounded;
        case _Guide.resistance:
          _resistance = bounded;
        case _Guide.trend:
          _trendEnd = bounded;
      }
    });
    LabMemory.save(context, _guide.name, bounded);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = LearnColors.of(context);
    final description = switch (_guide) {
      _Guide.support => 'Support is an area where prices have tended to stop falling in the past.',
      _Guide.resistance => 'Resistance is an area where prices have tended to stop rising in the past.',
      _Guide.trend =>
        'A trend line shows the direction you see in a stretch of prices. '
            'Move its far end up or down to change how steep it is.',
    };
    final support = 'Support ₹${_support.round()}';
    final resistance = 'Resistance ₹${_resistance.round()}';
    final trend = 'Trend ₹87 to ₹${_trendEnd.round()}';
    final outcome = [
      if (_resistance < 113) '₹113 rises above your resistance.',
      if (_support > 88) '₹88 falls below your support.',
      if (_resistance >= 113 && _support <= 88)
        'Both new prices stay within your guides.',
    ].join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (name, lower, upper, end) in [
              ('Recent turns', 98.0, 110.0, 114.0),
              ('Wider range', 92.0, 111.0, 106.0),
            ])
              AyreFilterChip(
                label: name,
                selected:
                    _support == lower &&
                    _resistance == upper &&
                    _trendEnd == end,
                onTap: () => setState(() {
                  _support = lower;
                  _resistance = upper;
                  _trendEnd = end;
                  LabMemory.save(context, 'support', lower);
                  LabMemory.save(context, 'resistance', upper);
                  LabMemory.save(context, 'trend', end);
                }),
              ),
          ],
        ),
        Text(
          'Choose a range above or drag a label to try your own line.',
          style: c.meta,
        ),
        Semantics(
          container: true,
          explicitChildNodes: true,
          label:
              'Prices from ₹80 to ₹120. The line rises from ₹94 to ₹105. '
              '${_reveal ? outcome : 'The last two points are hidden.'}',
          child: LayoutBuilder(
            builder: (context, box) {
              // Keep the right side clear for the two future price points.
              final w = math.min(
                box.maxWidth / 3,
                (box.maxWidth * .24).clamp(48.0, 78.0),
              );
              final span = math.max(3 * w, box.maxWidth * .72);
              const height = _GuidePainter.height;
              const pixels = (height - 2 * _GuidePainter.inset) / 40;
              return SizedBox(
                height: height,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: _reveal ? 1 : 0),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : AppMotion.chartDraw,
                          builder: (_, fraction, _) => CustomPaint(
                            painter: _GuidePainter(
                              support: _support,
                              resistance: _resistance,
                              trendEnd: _trendEnd,
                              selected: _guide,
                              tokens: t,
                              reveal: fraction,
                              trendHandleEnd: span,
                            ),
                          ),
                        ),
                      ),
                    ),
                    for (final (guide, x, v) in [
                      (_Guide.support, 0.0, _support),
                      (_Guide.resistance, (span - w) / 2, _resistance),
                      (_Guide.trend, span - w, _trendEnd),
                    ])
                      Positioned(
                        left: x,
                        top: _GuidePainter.inset + (120 - v) * pixels - 24,
                        height: 48,
                        width: w,
                        child: _PriceHandle(
                          label: guide.label,
                          min: guide == _Guide.resistance
                              ? _support.round() + 2
                              : 80,
                          max: guide == _Guide.support
                              ? _resistance.round() - 2
                              : 120,
                          selected: guide == _guide,
                          value: v.round(),
                          pixelsPerRupee: pixels,
                          onSelected: () => _choose(guide),
                          onChanged: (n) => _move(n.toDouble(), guide),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        AyreText('$support · $resistance · $trend', style: c.meta),
        if (_reveal)
          Semantics(liveRegion: true, child: AyreText(outcome, style: c.label)),
        Align(
          alignment: Alignment.centerLeft,
          child: AyreButton(
            kind: AyreButtonKind.outline,
            expand: false,
            onPressed: () {
              setState(() => _reveal = !_reveal);
              LabMemory.save(context, 'reveal', _reveal);
            },
            label: _reveal
                ? 'Hide the next two prices'
                : 'Reveal the next two prices',
          ),
        ),
        _Choices(
          labels: [for (final guide in _Guide.values) guide.label],
          selected: _guide.index,
          onSelect: (index) => _choose(_Guide.values[index]),
        ),
        _NumberControl(
          name: _guide.label,
          value: _chosenValue.round(),
          min: _minimum.round(),
          max: _maximum.round(),
          onChanged: (value) => _move(value.toDouble()),
        ),
        AyreText(description, style: c.reading),
      ],
    );
  }
}

class _GuidePainter extends CustomPainter {
  const _GuidePainter({
    required this.support,
    required this.resistance,
    required this.trendEnd,
    required this.selected,
    required this.tokens,
    required this.reveal,
    required this.trendHandleEnd,
  });

  final double reveal;
  final double trendHandleEnd;
  static const height = 272.0;
  static const inset = 26.0;

  final double support;
  final double resistance;
  final double trendEnd;
  final _Guide selected;
  final AppThemeTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    const sample = [94, 96, 92, 103, 98, 108, 101, 110, 105, 113, 88];
    final left = math.min(size.width / 3, inset);
    final width = size.width - left * 2;
    double y(num price) =>
        inset + (120 - price) / 40 * (size.height - inset * 2);
    final path = Path()..moveTo(left, y(sample.first));
    if (reveal > 0) {
      final split = left + (sample.length - 2.5) / (sample.length - 1) * width;
      canvas.drawRect(
        Rect.fromLTRB(split, 0, size.width, size.height),
        Paint()..color = tokens.accentSoft,
      );
    }
    for (var i = 1; i < sample.length; i++) {
      path.lineTo(left + i / (sample.length - 1) * width, y(sample[i]));
    }
    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(0, 0, left + width * (.8 + .2 * reveal) + 1, size.height),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = tokens.textPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.restore();

    void guide(_Guide id, Color color, num from, num to) {
      final end = Offset(left + width, y(to));
      final active = id == selected;
      final paint = Paint()
        ..color = active ? color : color.withValues(alpha: 0.55)
        ..strokeWidth = active ? 2.4 : 1.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(left, y(from)), end, paint);
      if (id == _Guide.trend) {
        final link = Paint()
          ..color = color
          ..strokeWidth = 1.2;
        for (double x = trendHandleEnd; x < end.dx; x += 6) {
          canvas.drawLine(
            Offset(x, end.dy),
            Offset(math.min(end.dx, x + 3), end.dy),
            link,
          );
        }
      }
      if (active) canvas.drawCircle(end, 5, paint);
    }

    guide(_Guide.support, tokens.neutralText, support, support);
    guide(_Guide.resistance, tokens.highlightText, resistance, resistance);
    guide(_Guide.trend, tokens.accentInk, 87, trendEnd);

    // A crossing must stay visible even when a guide coincides with the price.
    for (final index in [9, 10]) {
      if (reveal < (index - 8) / 2) continue;
      final point = Offset(
        left + index * width / (sample.length - 1),
        y(sample[index]),
      );
      canvas.drawCircle(point, 6, Paint()..color = tokens.surface);
      canvas.drawCircle(point, 4, Paint()..color = tokens.textPrimary);
    }
  }

  @override
  bool shouldRepaint(_GuidePainter oldDelegate) =>
      oldDelegate.reveal != reveal ||
      oldDelegate.trendHandleEnd != trendHandleEnd ||
      oldDelegate.support != support ||
      oldDelegate.resistance != resistance ||
      oldDelegate.trendEnd != trendEnd ||
      oldDelegate.selected != selected ||
      oldDelegate.tokens != tokens;
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.xs,
      children: [
        for (var i = 0; i < labels.length; i++)
          AyreFilterChip(
            label: labels[i],
            selected: selected == i,
            onTap: () => onSelect(i),
          ),
      ],
    );
  }
}
