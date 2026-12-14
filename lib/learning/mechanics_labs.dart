import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/figure.dart';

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
      name: 'Pre-open',
      description:
          'In segments with a pre-open auction, the exchange collects orders and '
          'uses them to find an opening price. Order rules can differ from the '
          'regular session.',
    ),
    (
      name: 'Regular session',
      description:
          'The exchange matches buy and sell orders as they arrive. An order '
          'needs a matching order on the other side to become a trade.',
    ),
    (
      name: 'Close',
      description:
          'The regular session ends. The exchange works out an official closing '
          'price using the rules for that market. Some segments also have a '
          'separate closing session.',
    ),
    (
      name: 'T+1 settlement',
      description:
          'T is the day of the trade. In a T+1 settlement cycle, shares and money '
          'are due to change hands one settlement day later. A market holiday '
          'can move that date.',
    ),
    (
      name: 'Circuits',
      description:
          'Circuits can apply during the trading day. A price band can limit '
          'where an individual stock trades. A market-wide circuit breaker can '
          'temporarily pause trading across the market.',
    ),
  ];

  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final current = _stages[_selected];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Explore the trading day', style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s8),
        _Choices(
          labels: [for (final stage in _stages) stage.name],
          selected: _selected,
          onSelect: (index) => setState(() => _selected = index),
        ),
        const SizedBox(height: AppSpace.s8),
        _Readout(heading: current.name, text: current.description),
      ],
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
    (
      name: 'Market',
      description:
          'Asks to trade at the available price. The actual price can differ '
          'from the last price you saw. Matching volume and exchange rules affect '
          'what can fill.',
    ),
    (
      name: 'Limit',
      description:
          'Sets a price boundary. A buy can fill at the limit or lower, and a '
          'sell at the limit or higher. Some or all of the order may remain unfilled.',
    ),
    (
      name: 'SL',
      description:
          'A stop-limit order becomes a limit order when the trigger is reached. '
          'A gap past the limit can leave the new order waiting for a match.',
    ),
    (
      name: 'SL-M',
      description:
          'A stop-market order becomes a market order when triggered. The fill '
          'can differ from the trigger price. Availability depends on the '
          'instrument and exchange rules.',
    ),
    (
      name: 'GTT',
      description:
          'Good Till Triggered is a feature some brokers offer. The broker '
          'submits an order when the condition is met. Broker rules determine how '
          'long a trigger lasts and what order is sent. The order still needs a match to fill.',
    ),
  ];

  static const _cases = [
    (
      prompt:
          'A seller is offering one share at ₹104. There are no cheaper offers. '
          'Which order could buy the share now?',
      choices: ['A market buy', 'A buy limit at ₹102', 'Neither order'],
      answer: 0,
      reason:
          'The market buy can match the ₹104 offer in this example. A limit of '
          '₹102 would need a seller at ₹102 or less.',
    ),
    (
      prompt:
          'A price gap triggers a sell stop at ₹95. In this example the '
          'instrument allows SL-M, and ₹92 is the only bid. Which order can fill at ₹92?',
      choices: ['SL with a ₹95 limit', 'SL-M', 'Both orders'],
      answer: 1,
      reason:
          'SL-M becomes a market order and can match the ₹92 bid in this '
          'example. The stop-limit order still requires ₹95 or more.',
    ),
  ];

  int _order = 0;
  int _caseIndex = 0;
  int? _answer;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final order = _orders[_order];
    final quiz = _cases[_caseIndex];
    final answer = _answer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Compare order types', style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s8),
        _Choices(
          labels: [for (final type in _orders) type.name],
          selected: _order,
          onSelect: (index) => setState(() => _order = index),
        ),
        const SizedBox(height: AppSpace.s8),
        _Readout(heading: order.name, text: order.description),
        const SizedBox(height: AppSpace.s21),
        Text('Which order fills?', style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s8),
        Text(quiz.prompt, style: AppTypo.reading(t)),
        const SizedBox(height: AppSpace.s8),
        _Choices(
          labels: quiz.choices,
          selected: answer,
          onSelect: (index) => setState(() => _answer = index),
        ),
        if (answer != null) ...[
          const SizedBox(height: AppSpace.s8),
          Semantics(
            liveRegion: true,
            child: _Readout(
              heading: answer == quiz.answer
                  ? 'That fits the example'
                  : 'Here is what happens',
              text: quiz.reason,
            ),
          ),
          const SizedBox(height: AppSpace.s8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => setState(() {
                _caseIndex = (_caseIndex + 1) % _cases.length;
                _answer = null;
              }),
              child: const Text('Next example'),
            ),
          ),
        ],
      ],
    );
  }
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
    (open: 99, high: 108, low: 97, close: 106),
    (open: 106, high: 110, low: 94, close: 101),
    (open: 102, high: 112, low: 98, close: 110),
  ];
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final candle = _candles[_selected];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Tap a candle to see its prices', style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s8),
        InkPanel(
          child: LayoutBuilder(
            builder: (context, constraints) => ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  final fraction =
                      details.localPosition.dx / constraints.maxWidth;
                  setState(
                    () => _selected = (fraction * _candles.length)
                        .floor()
                        .clamp(0, _candles.length - 1),
                  );
                },
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _CandlePainter(_candles, _selected, t),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s8),
        _Choices(
          labels: [for (var i = 1; i <= _candles.length; i++) 'Candle $i'],
          selected: _selected,
          onSelect: (index) => setState(() => _selected = index),
        ),
        const SizedBox(height: AppSpace.s8),
        Semantics(
          liveRegion: true,
          child: InkPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Candle ${_selected + 1}', style: AppTypo.rowLabel(t)),
                const SizedBox(height: AppSpace.s8),
                Wrap(
                  spacing: AppSpace.s13,
                  runSpacing: AppSpace.s8,
                  children: [
                    Text('Open ₹${candle.open}', style: AppTypo.body(t)),
                    Text('High ₹${candle.high}', style: AppTypo.body(t)),
                    Text('Low ₹${candle.low}', style: AppTypo.body(t)),
                    Text('Close ₹${candle.close}', style: AppTypo.body(t)),
                  ],
                ),
                const SizedBox(height: AppSpace.s8),
                Text(
                  candle.close >= candle.open
                      ? 'The close is above the open. The body joins the open and close.'
                      : 'The close is below the open. The body joins the open and close.',
                  style: AppTypo.body(t),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  'The thin line, called the wick, reaches the high and low.',
                  style: AppTypo.body(t),
                ),
              ],
            ),
          ),
        ),
      ],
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
        ..color = candle.close >= candle.open
            ? tokens.positiveText
            : tokens.negativeText;
      canvas.drawLine(
        Offset(center, y(candle.high)),
        Offset(center, y(candle.low)),
        fill..strokeWidth = 2,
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
      oldDelegate.selected != selected || oldDelegate.tokens != tokens;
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
  _Guide _guide = _Guide.support;
  double _support = 92;
  double _resistance = 111;
  double _trendEnd = 106;

  double get _minimum => _guide == _Guide.resistance ? _support + 2 : 80;
  double get _maximum => _guide == _Guide.support ? _resistance - 2 : 120;
  double get _chosenValue => switch (_guide) {
    _Guide.support => _support,
    _Guide.resistance => _resistance,
    _Guide.trend => _trendEnd,
  };

  void _move(double value) {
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
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final steps = (_maximum - _minimum).round();
    final description = switch (_guide) {
      _Guide.support =>
        'Support describes an area where prices have tended to stop falling in the past.',
      _Guide.resistance =>
        'Resistance describes an area where prices have tended to stop rising in the past.',
      _Guide.trend =>
        'A trend line shows the direction you see in a stretch of prices. Move its far end to change the slope.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Draw guides on a sample chart', style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s8),
        _Choices(
          labels: [for (final guide in _Guide.values) guide.label],
          selected: _guide.index,
          onSelect: (index) => setState(() => _guide = _Guide.values[index]),
        ),
        const SizedBox(height: AppSpace.s8),
        InkPanel(
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: (details) => _move(
                120 -
                    (details.localPosition.dy - _GuidePainter.inset) /
                        (_GuidePainter.height - 2 * _GuidePainter.inset) *
                        40,
              ),
              child: SizedBox(
                height: _GuidePainter.height,
                width: double.infinity,
                child: CustomPaint(
                  painter: _GuidePainter(
                    support: _support,
                    resistance: _resistance,
                    trendEnd: _trendEnd,
                    selected: _guide,
                    tokens: t,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s8),
        Text(
          '${_guide.label} at ₹${formatPrice(_chosenValue, decimals: 0)}',
          style: AppTypo.rowLabel(t),
        ),
        Slider(
          min: _minimum,
          max: _maximum,
          divisions: steps > 0 ? steps : null,
          value: _chosenValue,
          semanticFormatterCallback: (value) =>
              '${_guide.label}, ${value.round()} rupees',
          onChanged: _move,
        ),
        Text(
          'Drag the selected guide on the chart or adjust the slider.',
          style: AppTypo.body(t),
        ),
        const SizedBox(height: AppSpace.s8),
        _Readout(
          heading: _guide.label,
          text: '$description Prices can cross these lines.',
        ),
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
  });

  static const height = 150.0;
  static const inset = 10.0;

  final double support;
  final double resistance;
  final double trendEnd;
  final _Guide selected;
  final AppThemeTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    const sample = [89, 96, 91, 103, 99, 108, 101, 110, 105, 113];
    final left = math.min(size.width / 3, inset);
    final width = size.width - left * 2;
    double y(num price) =>
        inset + (120 - price) / 40 * (size.height - inset * 2);
    final path = Path()..moveTo(left, y(sample.first));
    for (var i = 1; i < sample.length; i++) {
      path.lineTo(left + i / (sample.length - 1) * width, y(sample[i]));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = tokens.textPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );

    void guide(_Guide id, Color color, num from, num to) {
      final end = Offset(left + width, y(to));
      final active = id == selected;
      final paint = Paint()
        ..color = active ? color : color.withValues(alpha: 0.55)
        ..strokeWidth = active ? 2.4 : 1.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(left, y(from)), end, paint);
      if (active) canvas.drawCircle(end, 5, paint);
    }

    guide(_Guide.support, tokens.positiveText, support, support);
    guide(_Guide.resistance, tokens.negativeText, resistance, resistance);
    guide(_Guide.trend, tokens.accentInk, 87, trendEnd);
  }

  @override
  bool shouldRepaint(_GuidePainter oldDelegate) =>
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
          ChoiceChip(
            label: Text(labels[i], softWrap: true),
            selected: selected == i,
            onSelected: (_) => onSelect(i),
          ),
      ],
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.heading, required this.text});

  final String heading;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: AppTypo.rowLabel(t)),
          const SizedBox(height: AppSpace.xs),
          Text(text, style: AppTypo.reading(t)),
        ],
      ),
    );
  }
}
