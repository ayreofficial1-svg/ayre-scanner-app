import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/illustrations/risk_graphics.dart';
import 'package:ayre_scanner/features/learning/labs/lab_memory.dart';
import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/animations/spring.dart';
import 'package:ayre_scanner/shared/components/ayre_charts.dart'
    show ChartDrawOn;
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

part 'position_size.dart';
part 'cost_drag.dart';
part 'small_samples.dart';
part 'compounding_and_diversification.dart';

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
    final afterEqualRise = left * (1 + _loss / 100);

    return LabColumn(
      children: [
        LearnBars(
          scale: 100,
          signed: true,
          items: [
            (
              label: 'Loss from ₹100',
              value: -_loss,
              display: _loss > 0 ? '−${_percent(_loss)}' : '0%',
              color: colors.loss,
            ),
            (
              label: 'Gain needed on ${labMoney(left)}',
              value: recovery,
              display: recovery > 0 ? '+$gain' : gain,
              color: colors.gain,
            ),
          ],
        ),
        AyreSlider(
          title: 'Loss from ₹100',
          value: _loss,
          min: 0,
          max: 95,
          format: _percent,
          onChanged: _change,
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final preset in [10.0, 20.0, 50.0, 75.0])
              AyreFilterChip(
                label: _percent(preset),
                selected: _loss == preset,
                onTap: () => _change(preset),
              ),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: AyreText(
            _loss == 0
                ? 'You still have ₹100, so there’s nothing to recover.'
                : 'A ${_percent(_loss)} rise gets you to '
                      '${labMoney(afterEqualRise)}. To recover all '
                      '${labMoney(_loss)}, you need a $gain gain on '
                      '${labMoney(left)}.',
            style: colors.reading,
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
