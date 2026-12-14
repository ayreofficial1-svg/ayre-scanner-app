import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/figure.dart';

Widget? buildDerivativesLab(String key) => switch (key) {
  'option_label' => const _OptionLabelLab(),
  'option_payoff' => const _OptionPayoffLab(),
  'time_decay' => const _TimeDecayLab(),
  'leverage_lots' => const _LeverageLab(),
  _ => null,
};

class _OptionLabelLab extends StatefulWidget {
  const _OptionLabelLab();

  @override
  State<_OptionLabelLab> createState() => _OptionLabelLabState();
}

class _OptionLabelLabState extends State<_OptionLabelLab> {
  static const _parts = [
    (
      part: 'BUY',
      title: 'Action',
      text:
          'The label describes buying the option. A buyer pays a premium to '
          'get the right in the contract. SELL describes selling the option, '
          'which can create an obligation.',
    ),
    (
      part: 'SEP',
      title: 'Expiry',
      text:
          'SEP refers to September. The exact date and year come from the '
          'contract. Expiry is the point at which the contract ends.',
    ),
    (
      part: '3850',
      title: 'Strike',
      text:
          '3,850 is the strike price. The strike is the level written into '
          'the contract. It is a separate number from the premium you pay.',
    ),
    (
      part: 'CE',
      title: 'Option type',
      text:
          'CE stands for Call European. A call gives the buyer the right to '
          'buy at the strike. PE stands for Put European, which gives the '
          'buyer the right to sell at the strike. For a European-style '
          'contract, the right can be exercised only at expiry.',
    ),
  ];

  int _part = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final selected = _parts[_part];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Tap each part of BUY SEP 3850 CE',
          style: AppTypo.sectionTitle(t),
        ),
        const SizedBox(height: AppSpace.s8),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.xs,
          children: [
            for (var i = 0; i < _parts.length; i++)
              ChoiceChip(
                selected: i == _part,
                label: Text(_parts[i].part),
                onSelected: (_) => setState(() => _part = i),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.s8),
        InkPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(selected.title, style: AppTypo.rowLabel(t)),
              const SizedBox(height: AppSpace.xs),
              Text(selected.text, style: AppTypo.reading(t)),
            ],
          ),
        ),
      ],
    );
  }
}

enum _OptionType {
  call('Call buyer'),
  put('Put buyer');

  const _OptionType(this.label);

  final String label;
}

class _OptionPayoffLab extends StatefulWidget {
  const _OptionPayoffLab();

  @override
  State<_OptionPayoffLab> createState() => _OptionPayoffLabState();
}

class _OptionPayoffLabState extends State<_OptionPayoffLab> {
  final _priceRange = (min: 60.0, max: 140.0);
  _OptionType _type = _OptionType.call;
  double _strike = 100;
  double _premium = 6;
  double _expiryPrice = 110;
  double _days = 0;

  double _intrinsicValue(double price) {
    final distance = _type == _OptionType.call
        ? price - _strike
        : _strike - price;
    return math.max(0.0, distance);
  }

  double _pnl(double price) => _intrinsicValue(price) - _premium;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final result = _pnl(_expiryPrice);
    final breakEven = _type == _OptionType.call
        ? _strike + _premium
        : _strike - _premium;
    final low = _priceRange.min;
    final high = _priceRange.max;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Option buyer at expiry', style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s8),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.xs,
          children: [
            for (final type in _OptionType.values)
              ChoiceChip(
                selected: type == _type,
                label: Text(type.label),
                onSelected: (_) => setState(() => _type = type),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.s8),
        _LabSlider(
          title: 'Premium per unit',
          value: _premium,
          min: 1,
          max: 25,
          format: _money,
          onChanged: (value) => setState(() => _premium = value),
        ),
        _LabSlider(
          title: 'Strike',
          value: _strike,
          min: 80,
          max: 120,
          format: _money,
          onChanged: (value) => setState(() => _strike = value),
        ),
        _LabSlider(
          title: 'Underlying price at expiry',
          value: _expiryPrice,
          min: low,
          max: high,
          format: _money,
          onChanged: (value) => setState(() => _expiryPrice = value),
        ),
        _LabSlider(
          title: 'Days to expiry',
          value: _days,
          min: 0,
          max: 30,
          format: _formatDays,
          onChanged: (value) => setState(() => _days = value),
        ),
        _LineChart(
          points: [
            Offset(low, _pnl(low)),
            Offset(_strike, _pnl(_strike)),
            Offset(high, _pnl(high)),
          ],
          selected: Offset(_expiryPrice, result),
          minY: -_premium - 3,
          maxY: math.max(0.0, math.max(_pnl(low), _pnl(high))) + 3,
          label: 'Underlying price from ${_money(low)} to ${_money(high)}',
        ),
        const SizedBox(height: AppSpace.s8),
        InkPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profit or loss at expiry per unit  ${_money(result)}',
                style: AppTypo.rowLabel(t),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                'Break-even at expiry  ${_money(breakEven)}',
                style: AppTypo.body(t),
              ),
              Text(
                'Maximum option loss per unit  ${_money(_premium)}',
                style: AppTypo.body(t),
              ),
              if (_days > 0) ...[
                const SizedBox(height: AppSpace.xs),
                Text(
                  'Sample time value per unit  '
                  '${_money(_illustrativeTimeValue(_days), decimals: 2)}',
                  style: AppTypo.body(t),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s8),
        Text(
          'The horizontal line marks zero profit or loss. The chart shows '
          'the option position at expiry before fees, taxes and '
          'any exercise or settlement costs. A buyer can lose the full premium. '
          'The days slider shows how much time value is left in this example. '
          'Time value reaches zero at expiry. The underlying price is the price '
          'of the asset the contract refers to.',
          style: AppTypo.body(t),
        ),
      ],
    );
  }
}

class _TimeDecayLab extends StatefulWidget {
  const _TimeDecayLab();

  @override
  State<_TimeDecayLab> createState() => _TimeDecayLabState();
}

class _TimeDecayLabState extends State<_TimeDecayLab> {
  double _days = 30;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Watch the time value change', style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s8),
        _LabSlider(
          title: 'Days to expiry',
          value: _days,
          min: 0,
          max: 30,
          format: _formatDays,
          onChanged: (value) => setState(() => _days = value),
        ),
        _LineChart(
          points: [
            for (var i = 0; i <= 30; i++)
              Offset(i.toDouble(), _illustrativeTimeValue(i.toDouble())),
          ],
          selected: Offset(_days, _illustrativeTimeValue(_days)),
          minY: 0,
          maxY: 22,
          label: 'Time remaining from 0 to 30 days',
        ),
        const SizedBox(height: AppSpace.s8),
        InkPanel(
          child: Text(
            'Sample premium per unit  '
            '${_money(_illustrativeTimeValue(_days), decimals: 2)}',
            style: AppTypo.rowLabel(t),
          ),
        ),
        const SizedBox(height: AppSpace.s8),
        Text(
          'The underlying stays at ₹100 and the strike stays at ₹100, so this '
          'option has only time value in the example. The model shows time value '
          'falling to zero at expiry, with other factors held fixed. In the '
          'market, changes in price or expected volatility can move the premium '
          'up or down along the way.',
          style: AppTypo.body(t),
        ),
      ],
    );
  }
}

class _LeverageLab extends StatefulWidget {
  const _LeverageLab();

  @override
  State<_LeverageLab> createState() => _LeverageLabState();
}

class _LeverageLabState extends State<_LeverageLab> {
  static const _price = 100.0;
  double _lots = 1;
  double _lotSize = 25;
  double _marginPercent = 20;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final units = _lots.round() * _lotSize.round();
    final notional = units * _price;
    final margin = notional * _marginPercent / 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Exposure and margin', style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s8),
        Text(
          'This fictional futures contract uses ₹100 per unit.',
          style: AppTypo.reading(t),
        ),
        const SizedBox(height: AppSpace.s8),
        _LabSlider(
          title: 'Number of lots',
          value: _lots,
          min: 1,
          max: 5,
          format: (value) => '${value.round()} lots',
          onChanged: (value) => setState(() => _lots = value),
        ),
        _LabSlider(
          title: 'Sample lot size',
          value: _lotSize,
          min: 5,
          max: 100,
          step: 5,
          format: (value) => '${value.round()} units per lot',
          onChanged: (value) => setState(() => _lotSize = value),
        ),
        _LabSlider(
          title: 'Sample margin rate',
          value: _marginPercent,
          min: 10,
          max: 100,
          step: 5,
          format: (value) => '${value.round()}%',
          onChanged: (value) => setState(() => _marginPercent = value),
        ),
        InkPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$units units in total', style: AppTypo.body(t)),
              const SizedBox(height: AppSpace.xs),
              Text(
                'Notional exposure  ${_money(notional)}',
                style: AppTypo.rowLabel(t),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                'Margin deposit  ${_money(margin)}',
                style: AppTypo.rowLabel(t),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                'A ₹1 move changes the position’s value by ${_money(units)}.',
                style: AppTypo.body(t),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s8),
        Text(
          'One lot is a set number of units. The full exposure is all the units '
          'times the price. Margin is the deposit in the example. A loss can '
          'be larger than that deposit, and actual lot sizes and margin rules '
          'vary by contract.',
          style: AppTypo.body(t),
        ),
      ],
    );
  }
}

String _money(num value, {int decimals = 0}) =>
    '${value < 0 ? '−' : ''}₹${formatPrice(value.abs(), decimals: decimals)}';

String _formatDays(double value) =>
    value == 1 ? '1 day' : '${value.round()} days';

double _illustrativeTimeValue(double days) => 20 * math.sqrt(days / 30);

class _LabSlider extends StatelessWidget {
  const _LabSlider({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
    this.step = 1,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  final int step;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$title  ${format(value)}', style: AppTypo.rowLabel(t)),
        Slider(
          min: min,
          max: max,
          divisions: ((max - min) / step).round(),
          value: value,
          onChanged: onChanged,
          semanticFormatterCallback: (value) => '$title, ${format(value)}',
        ),
      ],
    );
  }
}

class _LineChart extends StatelessWidget {
  const _LineChart({
    required this.points,
    required this.selected,
    required this.minY,
    required this.maxY,
    required this.label,
  });

  final List<Offset> points;
  final Offset selected;
  final double minY;
  final double maxY;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: 140,
              child: CustomPaint(
                painter: _LinePainter(points, selected, minY, maxY, t),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(label, textAlign: TextAlign.center, style: AppTypo.meta(t)),
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter(
    this.points,
    this.selected,
    this.minY,
    this.maxY,
    this.tokens,
  );

  final List<Offset> points;
  final Offset selected;
  final double minY;
  final double maxY;
  final AppThemeTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 8.0;
    if (size.width <= 2 * padding) return;
    final plot = Offset.zero & size;
    final inner = plot.deflate(padding);
    final minX = points.first.dx;
    final maxX = points.last.dx;

    Offset project(Offset point) => Offset(
      inner.left + (point.dx - minX) / (maxX - minX) * inner.width,
      inner.bottom - (point.dy - minY) / (maxY - minY) * inner.height,
    );

    final zero = project(Offset(minX, 0)).dy;
    final axes = Paint()
      ..color = tokens.foregroundSubtle
      ..strokeWidth = 1;
    canvas.drawLine(Offset(inner.left, zero), Offset(inner.right, zero), axes);

    final first = project(points.first);
    final path = Path()..moveTo(first.dx, first.dy);
    for (final point in points.skip(1)) {
      final projected = project(point);
      path.lineTo(projected.dx, projected.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = tokens.accentInk
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    final marker = project(selected);
    canvas.drawLine(
      Offset(marker.dx, inner.top),
      Offset(marker.dx, inner.bottom),
      Paint()..color = tokens.accentInk.withValues(alpha: 0.26),
    );
    canvas.drawCircle(marker, 6, Paint()..color = tokens.surfaceSunken);
    canvas.drawCircle(marker, 4, Paint()..color = tokens.accentInk);
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.selected != selected ||
      oldDelegate.minY != minY ||
      oldDelegate.maxY != maxY ||
      oldDelegate.tokens != tokens;
}
