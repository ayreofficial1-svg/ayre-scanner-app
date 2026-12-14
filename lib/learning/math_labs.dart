import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/figure.dart';

Widget? buildMathLab(String key) => switch (key) {
  'loss_recovery' => const _LossRecoveryLab(),
  'expectancy' => const _ExpectancyLab(),
  'position_size' => const _PositionSizeLab(),
  'cost_drag' => const _CostDragLab(),
  'small_sample' => const _SmallSampleLab(),
  'compounding' => const _CompoundingLab(),
  'diversification' => const _DiversificationLab(),
  _ => null,
};

String _rupees(num value) =>
    value < 0 ? '−₹${formatPrice(value.abs())}' : '₹${formatPrice(value)}';

double? _amount(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', ''));
  return value != null && value.isFinite && value >= 0 ? value : null;
}

class _LossRecoveryLab extends StatefulWidget {
  const _LossRecoveryLab();

  @override
  State<_LossRecoveryLab> createState() => _LossRecoveryLabState();
}

class _LossRecoveryLabState extends State<_LossRecoveryLab> {
  double _loss = 10;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    const start = 1000.0;
    final left = start * (1 - _loss / 100);
    final recovery = (start / left - 1) * 100;
    return _MathPanel(
      children: [
        _MathSlider(
          title: 'Drop from ₹1,000',
          label: '${_loss.round()}%',
          value: _loss,
          min: 0,
          max: 95,
          divisions: 95,
          onChanged: (value) => setState(() => _loss = value),
        ),
        _Readout(label: 'Amount left', value: _rupees(left)),
        _Readout(
          label: 'Gain needed to get back to ₹1,000',
          value: '${recovery.toStringAsFixed(1)}%',
        ),
        Text(
          'The recovery percentage is measured from the smaller amount left after the loss.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

class _ExpectancyLab extends StatefulWidget {
  const _ExpectancyLab();

  @override
  State<_ExpectancyLab> createState() => _ExpectancyLabState();
}

class _ExpectancyLabState extends State<_ExpectancyLab> {
  final _random = math.Random();
  double _winRate = 60;
  double _win = 150;
  double _loss = 100;
  List<bool> _trades = [];

  void _change(VoidCallback update) {
    setState(() {
      update();
      _trades = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final chance = _winRate / 100;
    final expectancy = chance * _win - (1 - chance) * _loss;
    final wins = _trades.where((win) => win).length;
    final result = wins * _win - (_trades.length - wins) * _loss;
    return _MathPanel(
      children: [
        _MathSlider(
          title: 'Win rate',
          label: '${_winRate.round()}%',
          value: _winRate,
          min: 0,
          max: 100,
          divisions: 100,
          onChanged: (value) => _change(() => _winRate = value),
        ),
        _MathSlider(
          title: 'Average win',
          label: _rupees(_win),
          value: _win,
          min: 10,
          max: 500,
          divisions: 49,
          onChanged: (value) => _change(() => _win = value),
        ),
        _MathSlider(
          title: 'Average loss',
          label: _rupees(_loss),
          value: _loss,
          min: 10,
          max: 500,
          divisions: 49,
          onChanged: (value) => _change(() => _loss = value),
        ),
        _Readout(
          label: 'Average result per trade before costs',
          value: _rupees(expectancy),
        ),
        AyreButton(
          label: 'Run 100 trades',
          onPressed: () => setState(() {
            _trades = List.generate(100, (_) => _random.nextDouble() < chance);
          }),
        ),
        if (_trades.isNotEmpty) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              '$wins wins. Longest losing streak ${_longestRun(_trades, only: false)}.',
              style: AppTypo.cardTitle(tokens),
            ),
          ),
          _Readout(
            label: 'Result of this run before costs',
            value: _rupees(result),
          ),
          ExcludeSemantics(
            child: Wrap(
              spacing: 3,
              runSpacing: 3,
              children: [
                for (final result in _trades)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: result ? tokens.positive : tokens.negative,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            'Green dots are wins. Red dots are losses.',
            style: AppTypo.body(tokens),
          ),
        ],
        Text(
          'Try several runs at 60%. Losses can still come in a row even with a better-than-even chance of winning.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

int _longestRun(List<bool> outcomes, {bool? only}) {
  var current = 0;
  var longest = 0;
  bool? previous;
  for (final outcome in outcomes) {
    if (only != null && outcome != only) {
      current = 0;
    } else {
      current = outcome == previous ? current + 1 : 1;
      longest = math.max(longest, current);
    }
    previous = outcome;
  }
  return longest;
}

class _PositionSizeLab extends StatefulWidget {
  const _PositionSizeLab();

  @override
  State<_PositionSizeLab> createState() => _PositionSizeLabState();
}

class _PositionSizeLabState extends State<_PositionSizeLab> {
  String _capital = '10000';
  String _riskPercent = '1';
  String _entry = '100';
  String _stop = '95';
  String _exit = '110';

  @override
  Widget build(BuildContext context) {
    final capital = _amount(_capital);
    final percent = _amount(_riskPercent);
    final entry = _amount(_entry);
    final stop = _amount(_stop);
    final exit = _amount(_exit);
    final valid =
        capital != null &&
        capital > 0 &&
        percent != null &&
        percent <= 100 &&
        entry != null &&
        stop != null &&
        stop > 0 &&
        entry > stop &&
        exit != null &&
        exit > entry;
    final tokens = context.tokens;

    final fields = <Widget>[
      _AmountField(
        label: 'Capital in ₹',
        initialValue: _capital,
        onChange: (value) => setState(() => _capital = value),
      ),
      _AmountField(
        label: 'Risk budget as % of capital',
        initialValue: _riskPercent,
        onChange: (value) => setState(() => _riskPercent = value),
      ),
      _AmountField(
        label: 'Entry in ₹ per share',
        initialValue: _entry,
        onChange: (value) => setState(() => _entry = value),
      ),
      _AmountField(
        label: 'Stop in ₹ per share',
        initialValue: _stop,
        onChange: (value) => setState(() => _stop = value),
      ),
      _AmountField(
        label: 'Exit in ₹ per share',
        initialValue: _exit,
        onChange: (value) => setState(() => _exit = value),
      ),
    ];

    if (valid) {
      final riskBudget = capital * (percent / 100);
      final riskPerShare = entry - stop;
      final quantity = math.min(riskBudget / riskPerShare, capital / entry);
      if (quantity < (1 << 53)) {
        final wholeShares = quantity.floor();
        final potentialResult = wholeShares * (exit - entry);
        fields.addAll([
          _Readout(label: 'Risk budget', value: _rupees(riskBudget)),
          _Readout(
            label: 'Quantity within cash and risk limits',
            value: '$wholeShares shares',
          ),
          _Readout(
            label: 'Amount at risk if filled at the stop',
            value: _rupees(wholeShares * riskPerShare),
          ),
          _Readout(
            label: 'Potential result if filled at the exit',
            value: potentialResult.isFinite
                ? _rupees(potentialResult)
                : 'Too large to show',
          ),
        ]);
      } else {
        fields.add(
          Text(
            'These amounts give an unusually large number of shares. Try smaller example amounts.',
            style: AppTypo.body(tokens),
          ),
        );
      }
    }

    return _MathPanel(
      children: [
        ...fields,
        if (!valid)
          Text(
            'Enter capital above zero and a risk budget from 0% to 100%. The stop goes between zero and entry, and the exit goes above entry.',
            style: AppTypo.body(tokens),
          ),
        Text(
          'This example uses whole shares and cash. A gap or trading costs can increase the actual loss.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

enum _SampleCost {
  brokerage('Brokerage', 3),
  stt('STT', 2),
  gst('GST', 1),
  stampDuty('Stamp duty', 1),
  slippage('Slippage', 4);

  const _SampleCost(this.label, this.example);
  final String label;
  final int example;
}

class _CostDragLab extends StatefulWidget {
  const _CostDragLab();

  @override
  State<_CostDragLab> createState() => _CostDragLabState();
}

class _CostDragLabState extends State<_CostDragLab> {
  final _charges = {
    for (final cost in _SampleCost.values) cost: cost.example.toString(),
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    const gross = 60;
    final amounts = _charges.values.map(_amount).toList();
    final valid = amounts.every((value) => value != null);
    final total = amounts.whereType<double>().fold<double>(
      0,
      (sum, value) => sum + value,
    );
    return _MathPanel(
      children: [
        Text(
          'In this example, 10 shares go from ₹100 to ₹106. That is ₹60 of profit before costs. Change the made-up rupee charges for the whole trade to see the effect.',
          style: AppTypo.body(tokens),
        ),
        for (final cost in _SampleCost.values)
          _AmountField(
            label: '${cost.label} in ₹',
            initialValue: _charges[cost]!,
            onChange: (value) => setState(() => _charges[cost] = value),
          ),
        if (valid && total.isFinite) ...[
          _Readout(label: 'Total cost', value: _rupees(total)),
          _Readout(label: 'Profit after costs', value: _rupees(gross - total)),
        ] else
          Text(
            'Enter a rupee amount of zero or more for each cost.',
            style: AppTypo.body(tokens),
          ),
        Text(
          'Brokerage and taxes are charges. Slippage is the cost of filling at a less favourable price. Actual charges depend on the broker and the trade.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

class _SmallSampleLab extends StatefulWidget {
  const _SmallSampleLab();

  @override
  State<_SmallSampleLab> createState() => _SmallSampleLabState();
}

class _SmallSampleLabState extends State<_SmallSampleLab> {
  final _random = math.Random();
  List<bool> _flips = [];

  void _flip(int count) {
    setState(() => _flips = List.generate(count, (_) => _random.nextBool()));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final heads = _flips.where((side) => side).length;
    return _MathPanel(
      children: [
        Text(
          'This coin has a 50% chance of heads on each flip. Compare a batch of ten with a batch of one hundred.',
          style: AppTypo.body(tokens),
        ),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            OutlinedButton(
              onPressed: () => _flip(10),
              child: const Text('Flip 10 times'),
            ),
            OutlinedButton(
              onPressed: () => _flip(100),
              child: const Text('Flip 100 times'),
            ),
          ],
        ),
        if (_flips.isNotEmpty) ...[
          _Readout(
            label: 'Heads in this batch',
            value:
                '$heads of ${_flips.length} (${(heads / _flips.length * 100).toStringAsFixed(0)}%)',
          ),
          _Readout(
            label: 'Longest run of the same side',
            value: '${_longestRun(_flips)} flips',
          ),
          ExcludeSemantics(
            child: Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.xxs,
              children: [
                for (final head in _flips.take(20))
                  Text(head ? 'H' : 'T', style: AppTypo.meta(tokens)),
              ],
            ),
          ),
          if (_flips.length > 20)
            Text(
              'First 20 flips shown. H means heads. T means tails.',
              style: AppTypo.body(tokens),
            ),
        ],
        Text(
          'A short run can look very different from the underlying chance. Larger batches are generally less noisy.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

class _CompoundingLab extends StatefulWidget {
  const _CompoundingLab();

  @override
  State<_CompoundingLab> createState() => _CompoundingLabState();
}

class _CompoundingLabState extends State<_CompoundingLab> {
  double _gain = 5;
  double _drawdown = 20;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    const startingAmount = 10000.0;
    final smooth = [startingAmount];
    final uneven = [startingAmount];
    for (var period = 1; period <= 8; period++) {
      smooth.add(smooth.last * (1 + _gain / 100));
      uneven.add(
        uneven.last * (period == 4 ? 1 - _drawdown / 100 : 1 + _gain / 100),
      );
    }
    return _MathPanel(
      children: [
        _MathSlider(
          title: 'Gain in each positive period',
          label: '${_gain.round()}%',
          value: _gain,
          min: 0,
          max: 20,
          divisions: 20,
          onChanged: (value) => setState(() => _gain = value),
        ),
        _MathSlider(
          title: 'Drop in period four',
          label: '${_drawdown.round()}%',
          value: _drawdown,
          min: 0,
          max: 60,
          divisions: 60,
          onChanged: (value) => setState(() => _drawdown = value),
        ),
        ExcludeSemantics(
          child: SizedBox(
            height: 134,
            width: double.infinity,
            child: CustomPaint(
              painter: _GrowthPainter(
                smooth: smooth,
                uneven: uneven,
                smoothColor: tokens.positive,
                unevenColor: tokens.negative,
                guide: tokens.hairline,
              ),
            ),
          ),
        ),
        _Readout(label: 'Steady growth (green)', value: _rupees(smooth.last)),
        _Readout(
          label: 'Growth with a drop (red)',
          value: _rupees(uneven.last),
        ),
        Text(
          'Both lines start at ₹10,000. After a drop, later gains build on a smaller balance.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

class _GrowthPainter extends CustomPainter {
  const _GrowthPainter({
    required this.smooth,
    required this.uneven,
    required this.smoothColor,
    required this.unevenColor,
    required this.guide,
  });

  final List<double> smooth;
  final List<double> uneven;
  final Color smoothColor;
  final Color unevenColor;
  final Color guide;

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 6.0;
    final all = [...smooth, ...uneven];
    final bottom = all.reduce(math.min) * .95;
    final top = all.reduce(math.max) * 1.05;
    final width = math.max(0.0, size.width - 2 * padding);
    final height = math.max(0.0, size.height - 2 * padding);
    canvas.drawLine(
      Offset(padding, height + padding),
      Offset(width + padding, height + padding),
      Paint()..color = guide,
    );
    void line(List<double> series, Color color) {
      final path = Path();
      for (final (i, price) in series.indexed) {
        final x = padding + i / (series.length - 1) * width;
        final y = padding + (top - price) / (top - bottom) * height;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.5,
      );
    }

    line(smooth, smoothColor);
    line(uneven, unevenColor);
  }

  @override
  bool shouldRepaint(_GrowthPainter oldDelegate) =>
      smooth != oldDelegate.smooth ||
      uneven != oldDelegate.uneven ||
      smoothColor != oldDelegate.smoothColor ||
      unevenColor != oldDelegate.unevenColor ||
      guide != oldDelegate.guide;
}

class _DiversificationLab extends StatefulWidget {
  const _DiversificationLab();

  @override
  State<_DiversificationLab> createState() => _DiversificationLabState();
}

class _DiversificationLabState extends State<_DiversificationLab> {
  double _ideas = 1;
  bool _allFall = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ideas = _ideas.round();
    const capital = 10000;
    const drop = 20;
    final lost = capital / ideas * drop / 100 * (_allFall ? ideas : 1);
    return _MathPanel(
      children: [
        Text(
          'Split ₹10,000 equally across example ideas. Start with one and move the slider to five.',
          style: AppTypo.body(tokens),
        ),
        _MathSlider(
          title: 'Number of ideas',
          label: ideas == 1 ? '1 idea' : '$ideas ideas',
          value: _ideas,
          min: 1,
          max: 5,
          divisions: 4,
          onChanged: (value) => setState(() => _ideas = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('All ideas drop by 20%'),
          subtitle: const Text(
            'With this off, one idea drops and the rest stay flat.',
          ),
          value: _allFall,
          onChanged: (value) => setState(() => _allFall = value),
        ),
        _Readout(label: 'Amount in each idea', value: _rupees(capital / ideas)),
        _Readout(
          label: 'Total loss',
          value:
              '${_rupees(lost)} (${(lost / capital * 100).toStringAsFixed(1)}%)',
        ),
        Text(
          'Spreading money across ideas reduces the effect of one separate loss. Ideas that move together can still fall together.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

class _MathPanel extends StatelessWidget {
  const _MathPanel({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => InkPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s13,
      children: children,
    ),
  );
}

class _MathSlider extends StatelessWidget {
  const _MathSlider({
    required this.title,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String title;
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypo.rowLabel(tokens)),
        Text(label, style: AppTypo.body(tokens)),
        Semantics(
          label: title,
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            label: label,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.xxs,
      children: [
        Text(label, style: AppTypo.body(tokens)),
        Text(value, style: AppTypo.cardTitle(tokens)),
      ],
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.label,
    required this.initialValue,
    required this.onChange,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChange;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.xxs,
      children: [
        Text(label, style: AppTypo.rowLabel(tokens)),
        Semantics(
          label: label,
          child: TextFormField(
            initialValue: initialValue,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: onChange,
            decoration: const InputDecoration(),
          ),
        ),
      ],
    );
  }
}
