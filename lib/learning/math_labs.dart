import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_charts.dart' show ChartDrawOn;
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/spring.dart';
import 'lab_memory.dart';
import 'learn_design.dart';
import 'risk_graphics.dart';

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

String _percent(double value) => '${value.round()}%';

double _read(
  BuildContext context,
  String field,
  double fallback,
  double min,
  double max,
) => LabMemory.read(context, field, fallback).clamp(min, max);

class _LossRecoveryLab extends StatefulWidget {
  const _LossRecoveryLab();

  @override
  State<_LossRecoveryLab> createState() => _LossRecoveryLabState();
}

class _LossRecoveryLabState extends State<_LossRecoveryLab> {
  static final _curve = List.generate(96, (i) => 100 * i / (100 - i));
  late double _loss;

  String _gainLabel(double value) =>
      value % 1 == 0 ? _percent(value) : '${value.toStringAsFixed(1)}%';

  @override
  void initState() {
    super.initState();
    _loss = _read(context, 'loss', 50, 0, 95).roundToDouble();
  }

  void _change(double loss) {
    setState(() => _loss = loss);
    LabMemory.save(context, 'loss', loss);
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final left = 100 - _loss;
    final recovery = _curve[_loss.round()];
    final gain = _gainLabel(recovery);
    final limit = _loss <= 70 ? 70 : (_loss <= 90 ? 90 : 95);
    final motion = !MediaQuery.disableAnimationsOf(context);
    return LabColumn(
      children: [
        RiskResult('How much you need to gain to get back to ₹100', recovery > 0 ? '↑ +$gain' : gain),
        LearnBars(
          scale: 100,
          items: [
            (
              label: 'Lost from ₹100',
              value: _loss,
              display: _loss > 0 ? '↓ −${_percent(_loss)}' : '0%',
              color: colors.loss,
            ),
            (
              label: 'Needed from ${labMoney(left)}',
              value: recovery,
              display: recovery > 0 ? '↑ +$gain' : gain,
              color: colors.gain,
            ),
          ],
        ),
        AyreSlider(
          title: 'How much you lost from ₹100',
          value: _loss,
          min: 0,
          max: 95,
          format: _percent,
          onChanged: _change,
        ),
        AyreText(
          _loss == 0
              ? 'You still have ₹100, so there’s nothing to win back.'
              : 'You have ${labMoney(left)} left. To win back the '
                    '${labMoney(_loss)} that’s missing, that smaller amount '
                    'has to grow by $gain.',
          style: colors.reading,
        ),
        Row(
          children: [
            Expanded(child: Text('You lose', style: colors.meta)),
            Expanded(
              child: Text(
                'You need',
                style: colors.meta,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
        for (final (i, preset) in [10.0, 20.0, 50.0, 75.0].indexed)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: motion ? 0 : 1, end: 1),
            duration: motion
                ? Duration(milliseconds: 280 + 95 * i)
                : Duration.zero,
            curve: Curves.easeOutCubic,
            builder: (_, t, child) => Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, 10 * (1 - t)),
                child: child,
              ),
            ),
            child: Semantics(
              button: true,
              selected: _loss == preset,
              label:
                  'Try a ${_percent(preset)} loss. You’d need a gain of about '
                  '${_gainLabel(_curve[preset.round()])} to get back.',
              onTap: () => _change(preset),
              excludeSemantics: true,
              child: Material(
                color: _loss == preset ? colors.sage : colors.surface,
                borderRadius: AppShape.field,
                child: InkWell(
                  onTap: () => _change(preset),
                  borderRadius: AppShape.field,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: AyreText(
                            '↓ −${_percent(preset)}',
                            style: colors.label.copyWith(color: colors.loss),
                          ),
                        ),
                        Text('→', style: colors.label),
                        Expanded(
                          child: AyreText(
                            '${preset == 10 ? '≈ ' : ''}↑ +'
                            '${_gainLabel(_curve[preset.round()])}',
                            textAlign: TextAlign.end,
                            style: colors.label.copyWith(color: colors.gain),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        LearnDisclosure(
          title: 'See the full curve',
          child: RiskPlot(
            series: [
              RiskSeries(
                _curve.take(limit + 1).toList(),
                colors.gain,
                'If you lose ${_percent(_loss)}, you need to gain $gain to recover.',
              ),
            ],
            axis: 'Loss from 0% to $limit%',
            description:
                'The more you lose, the faster the gain you need shoots up, '
                'because you’re gaining on a smaller and smaller balance.',
            format: _gainLabel,
            cursor: _loss / limit,
          ),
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
  late double _winRate;
  late double _win;
  late double _loss;
  late List<List<double>> _paths;
  late bool _example;

  @override
  void initState() {
    super.initState();
    _winRate = _read(context, 'winRate', 40, 0, 100);
    _win = _read(context, 'win', 20, 10, 500);
    _loss = _read(context, 'loss', 10, 10, 500);
    _example = LabMemory.read(context, 'example', true);
    _paths = _sample(LabMemory.read(context, 'seed', 37));
  }

  void _mode(bool useExample) {
    setState(() => _example = useExample);
    LabMemory.save(context, 'example', useExample);
  }

  // Keep the same random draws while changing the assumed size or odds.
  List<List<double>> _sample(int seed) {
    final random = math.Random(seed);
    return List.generate(
      2,
      (_) => List.generate(100, (_) => random.nextDouble()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final win = _example ? 20.0 : _win;
    final loss = _example ? 10.0 : _loss;
    final chance = _example ? .4 : _winRate / 100;
    final expectancy = chance * win - (1 - chance) * loss;
    final curves = <List<double>>[];
    // Match the worked example exactly. Only the order differs between
    // the two paths. Independent draws are available in the larger run.
    final samples = _example
        ? [
            [for (var i = 0; i < 10; i++) i < 4],
            [
              for (var i = 0; i < 10; i++) const {1, 3, 6, 8}.contains(i),
            ],
          ]
        : [
            for (final draws in _paths)
              draws.map((draw) => draw < chance).toList(),
          ];
    final length = samples.first.length;
    for (final wins in samples) {
      final cumulative = [0.0];
      for (final won in wins) {
        cumulative.add(cumulative.last + (won ? win : -loss));
      }
      curves.add(cumulative);
    }

    RiskSeries path(int index, int count) {
      final outcomes = samples[index].take(count).toList();
      final label = index == 0 ? 'A' : 'B';
      return RiskSeries(
        curves[index],
        index == 0 ? colors.forest : colors.ink,
        'Run $label: ${labMoney(curves[index][count])} after '
        '${outcomes.where((won) => won).length} wins. '
        'Longest run of losses: ${_streak(outcomes, lossesOnly: true).length}.',
        dashed: index == 1,
      );
    }

    return LabColumn(
      children: [
        RiskResult(
          _example
              ? 'Average result per trade after ten trades'
              : 'What you’d expect to make or lose per trade, on average',
          signedLabMoney(expectancy),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final example in [true, false])
              AyreFilterChip(
                label: example ? 'Same ten trades' : '100 random trades',
                selected: _example == example,
                onTap: () => _mode(example),
              ),
          ],
        ),
        LearnPlayback(
          key: ValueKey((_paths, _example)),
          steps: length,
          autoPlay: true,
          duration: Duration(seconds: _example ? 4 : 6),
          builder: (context, t) {
            final count = (length * t).round();
            return LabColumn(
              children: [
                AyreText(
                  'Circles are wins and squares are losses. A ring marks the '
                  'longest run of losses in a row. A is the solid line, B is '
                  'the dashed line.',
                  style: colors.meta,
                ),
                for (final (i, outcomes) in samples.indexed)
                  Row(
                    children: [
                      Text(i == 0 ? 'A' : 'B', style: colors.meta),
                      const SizedBox(width: AppSpace.xs),
                      Expanded(
                        child: _SampleGrid(
                          outcomes: outcomes,
                          count: count,
                          lossesOnly: true,
                        ),
                      ),
                    ],
                  ),
                RiskPlot(
                  series: [path(0, count), path(1, count)],
                  reveal: count / length,
                  cursor: count / length,
                  description:
                      'These are two runs of $length trades. The lines show '
                      'your total profit or loss so far, before costs.',
                  axis: 'Running total after $count of $length trades',
                  format: labMoney,
                ),
              ],
            );
          },
        ),
        if (_example)
          AyreText(
            'Both runs have four wins of ₹20 and six losses of ₹10. Each '
            'one ends ₹20 ahead. In run A, all six losses come one after '
            'another. In run B, the longest run of losses is two in a row.',
            style: colors.reading,
          )
        else ...[
          AyreSlider(
            title: 'Chance of a win',
            value: _winRate,
            min: 0,
            max: 100,
            format: _percent,
            onChanged: (value) {
              setState(() => _winRate = value);
              LabMemory.save(context, 'winRate', value);
            },
          ),
          AyreText(
            'Each win adds ${labMoney(_win)} and each loss takes away '
            '${labMoney(_loss)}. With these odds, you’d expect a total of '
            '${labMoney(100 * expectancy)} over 100 trades, before costs.',
            style: colors.reading,
          ),
          RiskControls(
            label: 'Change the win and loss amounts',
            children: [
              AyreSlider(
                title: 'Win amount',
                value: _win,
                min: 10,
                max: 500,
                step: 10,
                onChanged: (value) {
                  setState(() => _win = value);
                  LabMemory.save(context, 'win', value);
                },
              ),
              AyreSlider(
                title: 'Loss amount',
                value: _loss,
                min: 10,
                max: 500,
                step: 10,
                onChanged: (value) {
                  setState(() => _loss = value);
                  LabMemory.save(context, 'loss', value);
                },
              ),
            ],
          ),
          _ResampleButton(
            label: 'Compare two new samples',
            onPressed: () {
              final seed = math.Random().nextInt(1 << 30);
              setState(() => _paths = _sample(seed));
              LabMemory.save(context, 'seed', seed);
            },
          ),
        ],
      ],
    );
  }
}

({int first, int length}) _streak(
  Iterable<bool> outcomes, {
  bool lossesOnly = false,
}) {
  var current = 0;
  var longest = 0;
  var first = 0;
  bool? previous;
  for (final (i, outcome) in outcomes.indexed) {
    current = lossesOnly && outcome
        ? 0
        : (outcome == previous ? current + 1 : 1);
    if (current > longest) {
      longest = current;
      first = i + 1 - current;
    }
    previous = outcome;
  }
  return (first: first, length: longest);
}

class _PositionSizeLab extends StatefulWidget {
  const _PositionSizeLab();

  @override
  State<_PositionSizeLab> createState() => _PositionSizeLabState();
}

class _PositionSizeLabState extends State<_PositionSizeLab> {
  late double _capital;
  late double _riskPercent;
  late double _entry;
  late double _stop;
  late double _exit;

  @override
  void initState() {
    super.initState();
    _capital = _read(context, 'capital', 10000, 1000, 50000);
    _riskPercent = _read(context, 'riskPercent', 1, 0, 10);
    _entry = _read(context, 'entry', 100, 10, 500);
    _stop = _read(context, 'stop', 95, 1, _entry - 1);
    _exit = _read(context, 'exit', 110, _entry + 1, 600);
  }

  void _moveEntry(double value) {
    setState(() {
      _entry = value;
      _stop = math.min(_entry - 1, _stop);
      _exit = math.max(_entry + 1, _exit);
    });
    LabMemory.save(context, 'entry', value);
    LabMemory.save(context, 'stop', _stop);
    LabMemory.save(context, 'exit', _exit);
  }

  @override
  Widget build(BuildContext context) {
    // Divide in paise and round down. A fractional share does not fit.
    final capitalPaise = (_capital * 100).round();
    final budgetPaise = capitalPaise * (_riskPercent * 100).round() ~/ 10000;
    final costPaise = (_entry * 100).round();
    final riskPaise = costPaise - (_stop * 100).round();
    final cashLimit = capitalPaise ~/ costPaise;
    final budgetLimit = budgetPaise ~/ riskPaise;
    final shares = math.min(budgetLimit, cashLimit);
    final used = _entry * shares;
    final atRisk = shares * riskPaise / 100;
    final potential = shares * (_exit - _entry);
    final colors = LearnColors.of(context);

    return LabColumn(
      children: [
        RiskResult('Whole shares that fit within both limits', '$shares'),
        AyreText(
          '${labMoney(budgetPaise / 100)} risk budget ÷ '
          '${labMoney(riskPaise / 100)} planned loss per share',
          style: colors.label,
        ),
        AyreText(
          'Capital ${labMoney(_capital)} · Entry price ${labMoney(_entry)}',
          style: colors.meta,
        ),
        _BudgetBar(
          fraction: budgetPaise == 0 ? 0 : shares * riskPaise / budgetPaise,
          shares: shares,
        ),
        AyreText(
          shares == 0
              ? 'Your risk budget is smaller than the planned loss on even '
                    'one share.'
              : 'Each slice of the bar stands for '
                    '${shares > 40 ? 'up to ${(shares / 40).ceil()} shares' : 'one share'}. '
                    'Your planned loss is ${labMoney(atRisk)}. '
                    '${labMoney(budgetPaise / 100 - atRisk)} of your risk '
                    'budget is left over.',
          style: colors.meta,
        ),
        AyreText(
          shares == 0
              ? 'No whole shares fit. Compare the planned loss on one share '
                    'with the amount in the budget.'
              : cashLimit < budgetLimit
              ? 'Your cash only lets you buy $cashLimit shares, even though '
                    'your risk budget would allow $budgetLimit.'
              : 'Buying $shares ${shares == 1 ? 'share' : 'shares'} costs '
                    '${labMoney(used)}. If you sold at your target of '
                    '${labMoney(_exit)}, you’d gain ${labMoney(potential)}, '
                    'before costs.',
          style: colors.reading,
        ),
        AyreSlider(
          title: 'Risk budget',
          min: 0,
          max: 10,
          step: .1,
          value: _riskPercent,
          format: (v) => '${v.toStringAsFixed(1)}%',
          onChanged: (value) {
            setState(() => _riskPercent = value);
            LabMemory.save(context, 'riskPercent', value);
          },
        ),
        AyreSlider(
          title: 'Stop loss',
          min: 1,
          max: _entry - 1,
          value: _stop,
          onChanged: (value) {
            setState(() => _stop = value);
            LabMemory.save(context, 'stop', value);
          },
        ),
        RiskControls(
          label: 'Change capital, entry price and target',
          children: [
            AyreSlider(
              title: 'Capital',
              min: 1000,
              max: 50000,
              step: 500,
              value: _capital,
              onChanged: (value) {
                setState(() => _capital = value);
                LabMemory.save(context, 'capital', value);
              },
            ),
            AyreSlider(
              title: 'Entry price',
              min: 10,
              max: 500,
              value: _entry,
              onChanged: _moveEntry,
            ),
            AyreSlider(
              title: 'Target',
              min: _entry + 1,
              max: 600,
              value: _exit,
              onChanged: (value) {
                setState(() => _exit = value);
                LabMemory.save(context, 'exit', value);
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _BudgetBar extends StatelessWidget {
  const _BudgetBar({required this.fraction, required this.shares});

  final double fraction;
  final int shares;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: RepaintBoundary(
        child: SpringValue(
          value: fraction,
          animateOnMount: !MediaQuery.disableAnimationsOf(context),
          builder: (_, f, _) => CustomPaint(
            size: const Size(double.infinity, 44),
            painter: _Slices(f.clamp(0.0, 1.0), shares, c),
          ),
        ),
      ),
    );
  }
}

class _Slices extends CustomPainter {
  const _Slices(this.fraction, this.shares, this.colors);

  final double fraction;
  final int shares;
  final LearnColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..color = colors.line;
    canvas.drawRect(Offset.zero & size, pen);
    if (shares < 1) return;
    final end = size.width * fraction;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, end, size.height),
      pen..color = colors.loss,
    );
    final group = (shares / 40).ceil();
    for (var i = group; i < shares; i += group) {
      final x = i * end / shares;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        pen..color = colors.paper,
      );
    }
  }

  @override
  bool shouldRepaint(_Slices old) =>
      old.shares != shares ||
      old.fraction != fraction ||
      old.colors != colors;
}

enum _SampleCost {
  brokerage('Brokerage', 5),
  stt('STT', 2),
  gst('GST', 1),
  stampDuty('Stamp duty', 1),
  slippage('Slippage', 16);

  const _SampleCost(this.label, this.example);
  final String label;
  final double example;
}

class _CostDragLab extends StatefulWidget {
  const _CostDragLab();

  @override
  State<_CostDragLab> createState() => _CostDragLabState();
}

class _CostDragLabState extends State<_CostDragLab> {
  late final Map<_SampleCost, double> _charges;
  bool _editing = false;
  late double _expectedExit;

  @override
  void initState() {
    super.initState();
    _expectedExit = _read(context, 'expectedExit', 102, 100, 110);
    _charges = {
      for (final cost in _SampleCost.values)
        cost: _read(context, cost.name, cost.example, 0, 20),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final amounts = _charges.values.toList();
    final gross = 10 * (_expectedExit - 100);
    return LabColumn(
      children: [
        LearnPlayback(
          key: ValueKey((_editing, gross, amounts.join(','))),
          steps: amounts.length,
          autoPlay: !_editing,
          duration: const Duration(milliseconds: 3200),
          builder: (context, t) => _CostWaterfall(
            gross: gross,
            amounts: amounts,
            count: (t * amounts.length).round(),
          ),
        ),
        AyreText(
          'You bought ten shares at ₹100 each. If you sell at your target of '
          '${labMoney(_expectedExit)}, you’d gain ${labMoney(gross)} before '
          'costs. Each slice below takes a bit of that away from what you keep.',
          style: c.reading,
        ),
        AyreSlider(
          title: 'Target',
          min: 100,
          max: 110,
          value: _expectedExit,
          onChanged: (value) {
            setState(() {
              _editing = true;
              _expectedExit = value;
            });
            LabMemory.save(context, 'expectedExit', value);
          },
        ),
        for (final cost in _SampleCost.values)
          AyreSlider(
            title: cost.label,
            value: _charges[cost]!,
            min: 0,
            max: 20,
            onChanged: (value) {
              setState(() {
                _editing = true;
                _charges[cost] = value;
              });
              LabMemory.save(context, cost.name, value);
            },
          ),
        AyreText(
          'Slippage means you sold at a price lower than the one you '
          'expected, in this example. Each amount covers all ten shares '
          'together. The tax amounts here are made up.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _CostWaterfall extends StatelessWidget {
  const _CostWaterfall({
    required this.amounts,
    required this.count,
    required this.gross,
  });

  final List<double> amounts;
  final int count;
  final double gross;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final deducted = amounts.take(count).fold<double>(0, (a, b) => a + b);
    final net = gross - deducted;
    final scale = math.max(
      1.0,
      math.max(gross, amounts.reduce((a, b) => a + b)),
    );
    final shades = [
      c.loss,
      c.gold,
      c.ink,
      c.muted,
      context.tokens.neutralText,
    ];
    return LabColumn(
      children: [
        RiskResult(
          count == amounts.length ? 'Final result after costs' : 'Result so far',
          signedLabMoney(net),
        ),
        AyreText('Profit before costs · ${signedLabMoney(gross)}', style: c.label),
        LayoutBuilder(
          builder: (context, constraints) {
            final unit = constraints.maxWidth / scale;
            return SizedBox(
              height: 44,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    width: unit * gross,
                    top: 0,
                    bottom: 0,
                    child: ColoredBox(color: c.gain),
                  ),
                  for (final (i, cost) in amounts.take(count).indexed)
                    if (cost > 0)
                      Positioned(
                        left:
                            unit *
                            amounts.take(i).fold<double>(0, (a, b) => a + b),
                        width: unit * cost,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: shades[i],
                            border: Border(
                              right: BorderSide(color: c.paper, width: 1.5),
                            ),
                          ),
                        ),
                      ),
                  if (net < 0)
                    Positioned(
                      left: unit * gross,
                      width: 3,
                      top: 0,
                      bottom: 0,
                      child: ColoredBox(color: c.paper),
                    ),
                ],
              ),
            );
          },
        ),
        AyreText(
          net < 0
              ? 'The costs of ${labMoney(deducted)} are ${labMoney(-net)} '
                    'more than the gain, so you’d end up with a loss.'
              : '${labMoney(deducted)} in costs · ${labMoney(net)} left for you',
          style: c.label,
        ),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final (i, cost) in _SampleCost.values.indexed)
              AyreText(
                '${i < count ? '■' : '□'} ${cost.label} ${labMoney(amounts[i])}',
                style: c.meta.copyWith(color: i < count ? shades[i] : c.muted),
              ),
          ],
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
  late List<List<bool>> _batches;
  late int _count;

  @override
  void initState() {
    super.initState();
    _count = LabMemory.read(context, 'count', 10) == 100 ? 100 : 10;
    _batches = _sample(LabMemory.read(context, 'seed', 46));
  }

  List<List<bool>> _sample(int seed) {
    final random = math.Random(seed);
    return List.generate(
      3,
      (_) => List.generate(100, (_) => random.nextBool()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final equity = [100.0];
    for (final head in _batches.first.take(_count)) {
      equity.add(equity.last + (head ? 1 : -1));
    }
    return LabColumn(
      children: [
        LearnPlayback(
          key: ValueKey((_batches, _count)),
          steps: _count,
          autoPlay: true,
          duration: Duration(seconds: _count == 10 ? 3 : 6),
          builder: (context, t) {
            final flips = (_count * t).round();
            final fraction = flips / _count;
            return LabColumn(
              children: [
                RiskResult(
                  'Batch 1 · starts with ₹100',
                  labMoney(equity[flips]),
                  roll: false,
                ),
                AyreText(
                  'Heads (●) adds ₹1 and tails (□) takes ₹1 away. A ring '
                  'marks the longest streak of the same side in a row.',
                  style: colors.meta,
                ),
                _CoinBatch(
                  outcomes: _batches.first.take(_count).toList(),
                  count: flips,
                  name: 'Batch 1',
                ),
                RiskPlot(
                  series: [
                    RiskSeries(
                      equity,
                      colors.ink,
                      'Batch 1 · ${labMoney(equity[flips])}',
                    ),
                    RiskSeries(
                      List.filled(_count + 1, 100.0),
                      colors.gold,
                      'Starting balance · ₹100',
                      dashed: true,
                    ),
                  ],
                  description:
                      'Your balance after $flips flips, compared with the '
                      '₹100 you started with.',
                  axis: 'Balance after $flips of $_count flips',
                  format: labMoney,
                  reveal: fraction,
                  cursor: fraction,
                ),
                for (final (i, batch) in _batches.indexed.skip(1))
                  _CoinBatch(
                    outcomes: batch.take(_count).toList(),
                    count: flips,
                    name: 'Batch ${i + 1}',
                  ),
              ],
            );
          },
        ),
        Wrap(
          spacing: AppSpace.xs,
          children: [
            for (final count in [10, 100])
              AyreFilterChip(
                selected: _count == count,
                label: '$count flips',
                onTap: () {
                  setState(() => _count = count);
                  LabMemory.save(context, 'count', count);
                },
              ),
          ],
        ),
        AyreText(
          'Compare just the first ten flips with all 100. The batches can '
          'look very different from each other, even though every single '
          'flip has a 50% chance of heads.',
          style: colors.reading,
        ),
        _ResampleButton(
          label: 'Compare new batches',
          onPressed: () {
            final seed = math.Random().nextInt(1 << 30);
            setState(() => _batches = _sample(seed));
            LabMemory.save(context, 'seed', seed);
          },
        ),
      ],
    );
  }
}

class _CoinBatch extends StatelessWidget {
  const _CoinBatch({
    required this.name,
    required this.outcomes,
    required this.count,
  });

  final String name;
  final List<bool> outcomes;
  final int count;

  @override
  Widget build(BuildContext context) {
    final visible = outcomes.take(count).toList();
    final heads = visible.where((head) => head).length;
    final share = count == 0 ? '—' : _percent(100 * heads / count);
    final run = _streak(visible);
    final side = count == 0
        ? ''
        : visible[run.first]
        ? 'heads'
        : 'tails';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.xs,
      children: [
        AyreText(
          count == 0
              ? '$name · Ready to flip'
              : '$name · $heads of $count flips were heads ($share)',
          style: AppTypo.rowLabel(context.tokens),
        ),
        _SampleGrid(outcomes: outcomes, count: count),
        AyreText(
          count == 0
              ? 'Longest streak · —'
              : 'Longest streak · ${run.length} $side in a row',
          style: AppTypo.meta(context.tokens),
        ),
      ],
    );
  }
}

class _SampleGrid extends StatelessWidget {
  const _SampleGrid({
    required this.outcomes,
    required this.count,
    this.lossesOnly = false,
  });

  final List<bool> outcomes;
  final int count;
  final bool lossesOnly;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final rows = (outcomes.length / 20).ceil();
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: rows * 18.0,
          child: CustomPaint(painter: _Samples(outcomes, count, lossesOnly, c)),
        ),
      ),
    );
  }
}

class _Samples extends CustomPainter {
  const _Samples(this.outcomes, this.count, this.lossesOnly, this.c);

  final List<bool> outcomes;
  final int count;
  final bool lossesOnly;
  final LearnColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = math.min(20, outcomes.length);
    final cellWidth = size.width / columns;
    final unit = math.min(18.0, cellWidth);
    final paint = Paint()..strokeWidth = 1.3;
    final streak = _streak(outcomes.take(count), lossesOnly: lossesOnly);
    for (var i = 0; i < outcomes.length; i++) {
      final point = Offset(
        (i % columns + .5) * cellWidth,
        (i ~/ columns + .5) * 18,
      );
      final radius = unit * .24;
      if (i >= count) {
        paint
          ..style = PaintingStyle.fill
          ..color = c.line;
        canvas.drawCircle(point, radius / 2, paint);
      } else {
        if (outcomes[i]) {
          paint
            ..style = PaintingStyle.fill
            ..color = c.gain;
          canvas.drawCircle(point, radius, paint);
        } else {
          paint
            ..style = PaintingStyle.stroke
            ..color = lossesOnly ? c.loss : c.ink;
          canvas.drawRect(
            Rect.fromCircle(center: point, radius: radius),
            paint,
          );
        }
        if (i >= streak.first && i < streak.first + streak.length) {
          paint
            ..style = PaintingStyle.stroke
            ..color = c.gold;
          canvas.drawCircle(point, unit * .435, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Samples old) =>
      old.outcomes != outcomes ||
      old.count != count ||
      old.lossesOnly != lossesOnly ||
      old.c != c;
}

class _ResampleButton extends StatelessWidget {
  const _ResampleButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AyreButton(
    label: label,
    onPressed: onPressed,
    kind: AyreButtonKind.outline,
  );
}

class _CompoundingLab extends StatefulWidget {
  const _CompoundingLab();

  @override
  State<_CompoundingLab> createState() => _CompoundingLabState();
}

class _CompoundingLabState extends State<_CompoundingLab> {
  late double _gain;
  late double _drawdown;
  late int _period;

  @override
  void initState() {
    super.initState();
    _gain = _read(context, 'gain', 5, 0, 20);
    _drawdown = _read(context, 'drop', 20, 0, 60);
    _period = LabMemory.read(context, 'period', 8).clamp(0, 8);
  }

  void _select(int period) {
    if (_period == period) return;
    setState(() => _period = period);
    LabMemory.save(context, 'period', period);
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final smooth = [10000.0];
    final uneven = [10000.0];
    for (var period = 1; period <= 8; period++) {
      smooth.add(smooth.last * (1 + _gain / 100));
      uneven.add(
        uneven.last * (period == 4 ? 1 - _drawdown / 100 : 1 + _gain / 100),
      );
    }
    final peak = uneven.take(_period + 1).reduce(math.max);
    final belowPeak = (peak - uneven[_period]) * 100 / peak;
    final recovery = _drawdown * 100 / (100 - _drawdown);
    final regain = '${recovery.toStringAsFixed(1)}%';
    return LabColumn(
      children: [
        RiskResult('Gain needed to recover after period 4', recovery > 0 ? '↑ +$regain' : regain),
        ChartDrawOn(
          builder: (_, t) => RiskPlot(
            reveal: t,
            series: [
              RiskSeries(
                smooth,
                colors.gain,
                'Steady · ${labMoney(smooth[_period])}',
              ),
              RiskSeries(
                uneven,
                colors.ink,
                'With a drop · ${labMoney(uneven[_period])}',
                dashed: true,
              ),
            ],
            drop: (period: 4, peak: uneven[3], trough: uneven[4]),
            description:
                'Both paths start at ₹10,000. The dashed path drops '
                '${_percent(_drawdown)} in period 4, and then needs a gain '
                'of $regain to get back.',
            axis: 'Balance at period $_period of 8',
            format: labMoney,
            cursor: _period / 8,
            pointLabel: (period) =>
                'Period $period. First the steady balance, then the balance '
                'with the drop.',
            onSelect: (fraction) => _select((fraction * 8).round()),
          ),
        ),
        AyreText(
          'At period $_period, the balance is ${belowPeak.toStringAsFixed(1)}% '
          'below its previous high of ${labMoney(peak)}.',
          style: colors.meta,
        ),
        AyreSlider(
          title: 'Look at period',
          value: _period.toDouble(),
          min: 0,
          max: 8,
          format: (value) => value == 0 ? 'Start' : '${value.round()}',
          onChanged: (value) => _select(value.round()),
        ),
        AyreText(
          'In period 4, a ${_percent(_drawdown)} drop takes your balance '
          'from ${labMoney(uneven[3])} down to ${labMoney(uneven[4])}. '
          'The gains of ${_percent(_gain)} after that are worked out on the '
          'new, lower balance.',
          style: colors.reading,
        ),
        AyreSlider(
          title: 'Drop in period 4',
          value: _drawdown,
          min: 0,
          max: 60,
          format: _percent,
          onChanged: (value) {
            setState(() => _drawdown = value);
            LabMemory.save(context, 'drop', value);
          },
        ),
        AyreSlider(
          title: 'Gain in each growth period',
          value: _gain,
          min: 0,
          max: 20,
          format: _percent,
          onChanged: (value) {
            setState(() => _gain = value);
            LabMemory.save(context, 'gain', value);
          },
        ),
      ],
    );
  }
}

class _DiversificationLab extends StatefulWidget {
  const _DiversificationLab();

  @override
  State<_DiversificationLab> createState() => _DiversificationLabState();
}

class _DiversificationLabState extends State<_DiversificationLab> {
  late double _holdings;
  late bool _allFall;

  @override
  void initState() {
    super.initState();
    _holdings = _read(context, 'holdings', 5, 1, 5);
    _allFall = LabMemory.read(context, 'sharedRisk', false);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final holdings = _holdings.round();
    final affected = _allFall ? holdings : 1;
    final lost = 50 * affected / holdings;
    return LabColumn(
      children: [
        RiskResult(
          'Loss on ₹500',
          '${signedLabMoney(-lost)} · ↓ −${(lost / 5).toStringAsFixed(1)}%',
        ),
        ExcludeSemantics(
          child: Row(
            spacing: 6,
            children: [
              for (var i = 0; i < holdings; i++)
                Expanded(
                  child: SpringValue(
                    value: i < affected ? 1 : 0,
                    animateOnMount: !MediaQuery.disableAnimationsOf(context),
                    builder: (_, t, _) {
                      final fall = t.clamp(0.0, 1.0);
                      return SizedBox(
                        height: 128,
                        child: Align(
                          alignment: Alignment(0, 2 * fall - 1),
                          child: Container(
                            height: 100,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: i < affected ? context.tokens.negativeSoft : c.surface,
                              borderRadius: AppShape.field,
                              border: Border.all(
                                color: i < affected ? c.loss : c.muted,
                              ),
                            ),
                            child: Opacity(
                              opacity: 1 - .32 * fall,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FittedBox(
                                    child: Text(
                                      String.fromCharCode(65 + i),
                                      style: c.sectionTitle,
                                    ),
                                  ),
                                  DirectionGlyph(
                                    up: false,
                                    flat: i >= affected,
                                    color: i < affected ? c.loss : c.muted,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        AyreText(
          '$affected of $holdings ${holdings == 1 ? 'holding' : 'holdings'} '
          'fell by 10%. Each holding started at ${labMoney(500 / holdings)}.',
          style: c.meta,
        ),
        MergeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Shared risk · everything falls together',
                  style: c.label,
                ),
              ),
              Switch.adaptive(
                value: _allFall,
                onChanged: (value) {
                  setState(() => _allFall = value);
                  LabMemory.save(context, 'sharedRisk', value);
                },
              ),
            ],
          ),
        ),
        AyreSlider(
          title: 'Equal holdings',
          value: _holdings,
          min: 1,
          max: 5,
          format: (value) => '${value.round()}',
          onChanged: (value) {
            setState(() => _holdings = value);
            LabMemory.save(context, 'holdings', value);
          },
        ),
        AyreText(
          _allFall
              ? 'If every holding falls by 10%, you lose ₹50, no matter '
                    'how many pieces you split your money into.'
              : 'If just one holding falls by 10%, you lose ₹50 if you have '
                    'one holding, or only ₹10 if you split the money equally '
                    'across five holdings.',
          style: c.reading,
        ),
      ],
    );
  }
}
