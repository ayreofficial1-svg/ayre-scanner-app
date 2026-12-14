import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/figure.dart';

Widget? buildLevelsLab(String key) => switch (key) {
  'levels' => const _LevelsLab(),
  'risk_win_rate' => const _RiskWinRateLab(),
  'gap_stop' => const _GapStopLab(),
  'price_path' => const _PricePathLab(),
  'recommendation_card' => const _AnnotatedCard(
    title: 'Sample recommendation',
    description: 'Tap any row to see what it tells you.',
    rows: [
      (
        'Symbol',
        'DEMO',
        'The short name used to find a company. DEMO is made up.',
      ),
      (
        'Rationale',
        'A sample explanation of the research idea.',
        'The reason behind the idea. It should explain the evidence and what could change the view.',
      ),
      ('Entry', '₹100', 'The starting level used to measure the example.'),
      ('Exit', '₹120', 'The target level used to calculate potential return.'),
      (
        'Stop',
        '₹90',
        'The level where this example counts the idea as unsuccessful. The final fill can differ.',
      ),
      ('Date added', '12 June', 'The date the card was first published.'),
    ],
  ),
  'weekly_report_card' => const _AnnotatedCard(
    title: 'Sample Weekly Report',
    description:
        'Reports list both targets reached and stops reached, including losing picks.',
    rows: [
      (
        'Outcome',
        'Stop-loss reached',
        'This example reached the stop-loss. Other rows can show a target reached.',
      ),
      (
        'Return',
        '−10%',
        'The price change as a percentage of the starting amount. ₹100 to ₹90 is a 10% drop.',
      ),
      (
        'Profit or loss',
        '−₹10',
        'The rupee change in this example for one share, before costs.',
      ),
      (
        'Duration',
        '3 days',
        'The number of days between the example’s start and finish.',
      ),
      (
        'Trade label',
        'BUY SEP 3850 CE',
        'The label identifies the example contract. The options lesson explains each part.',
      ),
    ],
  ),
  _ => null,
};

String _rupees(num value) =>
    value < 0 ? '−₹${formatPrice(value.abs())}' : '₹${formatPrice(value)}';

class _LevelsLab extends StatefulWidget {
  const _LevelsLab();

  @override
  State<_LevelsLab> createState() => _LevelsLabState();
}

class _LevelsLabState extends State<_LevelsLab> {
  double _entry = 100;
  double _stop = 90;
  double _exit = 120;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final risk = _entry - _stop;
    final reward = _exit - _entry;
    final ratio = reward / risk;
    final ratioText = '1 : ${ratio.toStringAsFixed(2)}';
    return _ExercisePanel(
      children: [
        _LevelSlider(
          title: 'Entry',
          label: '${_rupees(_entry)} · 0% from entry',
          value: _entry,
          min: _stop + 1,
          max: _exit - 1,
          onChanged: (value) => setState(() => _entry = value),
        ),
        _LevelSlider(
          title: 'Stop',
          label:
              '${_rupees(_stop)} · ${formatDelta(-risk / _entry * 100)} from entry',
          value: _stop,
          min: 20,
          max: _entry - 1,
          onChanged: (value) => setState(() => _stop = value),
        ),
        _LevelSlider(
          title: 'Exit',
          label:
              '${_rupees(_exit)} · ${formatDelta(reward / _entry * 100)} from entry',
          value: _exit,
          min: _entry + 1,
          max: 220,
          onChanged: (value) => setState(() => _exit = value),
        ),
        const HairlineDivider(),
        Semantics(
          label: 'Risk to reward $ratioText',
          child: ExcludeSemantics(
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: AspectRatio(
                    aspectRatio: 2,
                    child: CustomPaint(
                      painter: _RiskRewardArc(
                        riskFraction: risk / (risk + reward),
                        risk: tokens.negative,
                        reward: tokens.positive,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s8),
                Text(
                  'Risk to reward $ratioText',
                  style: AppTypo.cardTitle(tokens),
                ),
              ],
            ),
          ),
        ),
        Text(
          'From entry, the stop is ${_rupees(risk)} away and the exit is ${_rupees(reward)} away.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

class _RiskRewardArc extends CustomPainter {
  const _RiskRewardArc({
    required this.riskFraction,
    required this.risk,
    required this.reward,
  });

  final double riskFraction;
  final Color risk;
  final Color reward;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final radius = math.min(size.width / 2, size.height) - stroke;
    if (radius <= 0) return;
    final center = Offset(size.width / 2, size.height - stroke / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final split = math.pi * riskFraction;
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, math.pi, split, false, brush..color = risk);
    canvas.drawArc(
      rect,
      math.pi + split,
      math.pi - split,
      false,
      brush..color = reward,
    );
    final angle = math.pi + split;
    final midpoint = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas.drawCircle(midpoint, stroke / 2 + 1, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_RiskRewardArc oldDelegate) =>
      riskFraction != oldDelegate.riskFraction ||
      risk != oldDelegate.risk ||
      reward != oldDelegate.reward;
}

class _RiskWinRateLab extends StatefulWidget {
  const _RiskWinRateLab();

  @override
  State<_RiskWinRateLab> createState() => _RiskWinRateLabState();
}

class _RiskWinRateLabState extends State<_RiskWinRateLab> {
  double _rewardMultiple = 2;
  double _winRate = 40;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final winChance = _winRate / 100;
    final breakEven = 100 / (1 + _rewardMultiple);
    final average = (winChance * _rewardMultiple - (1 - winChance)) * 100;
    return _ExercisePanel(
      children: [
        _LevelSlider(
          title: 'Reward for each ₹1 of risk',
          label: '₹${_rewardMultiple.toStringAsFixed(1)}',
          value: _rewardMultiple,
          min: .5,
          max: 5,
          divisions: 45,
          onChanged: (value) => setState(() => _rewardMultiple = value),
        ),
        _LevelSlider(
          title: 'Wins out of 100',
          label: '${_winRate.round()} wins',
          value: _winRate,
          min: 0,
          max: 100,
          onChanged: (value) => setState(() => _winRate = value),
        ),
        Text(
          'Break-even win rate ${breakEven.toStringAsFixed(1)}%',
          style: AppTypo.cardTitle(tokens),
        ),
        Text(
          'Break-even is the share of trades that must win to come out even. At these settings, the average result is ${_rupees(average)} per trade with a ₹100 loss on each losing trade. Both figures are before costs.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

class _GapStopLab extends StatefulWidget {
  const _GapStopLab();

  @override
  State<_GapStopLab> createState() => _GapStopLabState();
}

class _GapStopLabState extends State<_GapStopLab> {
  double _opening = 84;

  @override
  Widget build(BuildContext context) {
    const entry = 100.0;
    const stop = 90.0;
    final triggered = _opening <= stop;
    final tokens = context.tokens;
    final outcome = triggered
        ? 'Example fill ${_rupees(_opening)}'
        : 'Opening price is above the stop';
    return _ExercisePanel(
      children: [
        Text(
          'The first session closes at ₹96. The stop is at ₹90.',
          style: AppTypo.body(tokens),
        ),
        _LevelSlider(
          title: 'Next opening price',
          label: _rupees(_opening),
          value: _opening,
          min: 70,
          max: 105,
          onChanged: (value) => setState(() => _opening = value),
        ),
        _PricePlot(
          values: [entry, 96, _opening],
          stop: stop,
          description:
              'The example closes at ₹96 and opens at ${_rupees(_opening)}. The stop is ₹90.',
          gapAt: 2,
        ),
        Text(outcome, style: AppTypo.cardTitle(tokens)),
        if (triggered)
          Text(
            'The planned loss was ₹10 per share. In this example, the loss is ${_rupees(entry - _opening)} per share.',
            style: AppTypo.body(tokens),
          ),
        Text(
          'This demo uses a stop-market order and assumes the opening price is available. A real fill depends on the prices available after the stop triggers.',
          style: AppTypo.body(tokens),
        ),
      ],
    );
  }
}

enum _PathKind {
  stop('Stop reached', [100, 103, 98, 95, 90]),
  exit('Exit reached', [100, 96, 104, 112, 120]),
  neither('Neither reached', [100, 106, 97, 110, 103]);

  const _PathKind(this.label, this.prices);
  final String label;
  final List<double> prices;
}

class _PricePathLab extends StatefulWidget {
  const _PricePathLab();

  @override
  State<_PricePathLab> createState() => _PricePathLabState();
}

class _PricePathLabState extends State<_PricePathLab> {
  _PathKind _kind = _PathKind.stop;
  int _step = 0;
  Timer? _timer;

  void _select(_PathKind kind) {
    _timer?.cancel();
    setState(() {
      _kind = kind;
      _step = 0;
    });
  }

  void _play() {
    _timer?.cancel();
    final end = _kind.prices.length - 1;
    setState(() => _step = MediaQuery.disableAnimationsOf(context) ? end : 0);
    if (_step == end) return;
    _timer = Timer.periodic(const Duration(milliseconds: 475), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _step++);
      if (_step == end) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final price = _kind.prices[_step];
    final entry = _kind.prices.first;
    final priceChange = (price - entry) / entry * 100;
    final finished = _step == _kind.prices.length - 1;
    return _ExercisePanel(
      children: [
        Text(
          'Choose a path. Each starts at ₹100 with a stop of ₹90 and an exit of ₹120.',
          style: AppTypo.body(tokens),
        ),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            for (final kind in _PathKind.values)
              ChoiceChip(
                label: Text(kind.label),
                selected: _kind == kind,
                onSelected: (_) => _select(kind),
              ),
          ],
        ),
        _PricePlot(
          values: _kind.prices,
          visibleCount: _step + 1,
          stop: 90,
          exit: 120,
          description:
              'The price is ${_rupees(price)} at step ${_step + 1}. The stop is ₹90 and the exit is ₹120.',
        ),
        Text('Price ${_rupees(price)}', style: AppTypo.cardTitle(tokens)),
        AyreButton(
          label: finished ? 'Replay path' : 'Play path',
          onPressed: _play,
        ),
        if (finished)
          Semantics(
            liveRegion: true,
            child: Text(
              _kind == _PathKind.neither
                  ? 'Neither level was reached. The price ended at ${_rupees(price)}, but this path has no completed result.'
                  : '${_kind.label}. The example result is ${formatDelta(priceChange)} before costs.',
              style: AppTypo.body(tokens),
            ),
          ),
      ],
    );
  }
}

class _AnnotatedCard extends StatelessWidget {
  const _AnnotatedCard({
    required this.title,
    required this.description,
    required this.rows,
  });

  final String title;
  final String description;
  final List<(String, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return _ExercisePanel(
      children: [
        Text(title, style: AppTypo.cardTitle(tokens)),
        Text(description, style: AppTypo.body(tokens)),
        for (final (label, example, explanation) in rows)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: AppSpace.s13),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Text(label, style: AppTypo.rowLabel(tokens)),
            subtitle: Text(example, style: AppTypo.body(tokens)),
            children: [Text(explanation, style: AppTypo.reading(tokens))],
          ),
      ],
    );
  }
}

class _ExercisePanel extends StatelessWidget {
  const _ExercisePanel({required this.children});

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

class _LevelSlider extends StatelessWidget {
  const _LevelSlider({
    required this.title,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final String title;
  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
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
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            divisions: max > min ? divisions ?? (max - min).round() : null,
            label: label,
            onChanged: max > min ? onChanged : null,
          ),
        ),
      ],
    );
  }
}

class _PricePlot extends StatelessWidget {
  const _PricePlot({
    required this.values,
    required this.description,
    this.visibleCount,
    this.stop,
    this.exit,
    this.gapAt,
  });

  final List<double> values;
  final String description;
  final int? visibleCount;
  final double? stop;
  final double? exit;
  final int? gapAt;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      label: description,
      image: true,
      child: SizedBox(
        height: 124,
        width: double.infinity,
        child: CustomPaint(
          painter: _PricePainter(
            values: values,
            visibleCount: visibleCount ?? values.length,
            stop: stop,
            exit: exit,
            gapAt: gapAt,
            ink: tokens.accentInk,
            negative: tokens.negative,
            positive: tokens.positive,
          ),
        ),
      ),
    );
  }
}

class _PricePainter extends CustomPainter {
  const _PricePainter({
    required this.values,
    required this.visibleCount,
    required this.stop,
    required this.exit,
    required this.gapAt,
    required this.ink,
    required this.negative,
    required this.positive,
  });

  final List<double> values;
  final int visibleCount;
  final double? stop;
  final double? exit;
  final int? gapAt;
  final Color ink;
  final Color negative;
  final Color positive;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 7.0;
    final bounds = [...values, ?stop, ?exit];
    final low = bounds.reduce(math.min) - 1;
    final high = bounds.reduce(math.max) + 1;
    final width = math.max(0.0, size.width - 2 * inset);
    final height = math.max(0.0, size.height - 2 * inset);
    double y(double price) => inset + (high - price) / (high - low) * height;
    Offset point(int index) =>
        Offset(inset + index / (values.length - 1) * width, y(values[index]));
    final threshold = Paint()
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    if (stop case final price?) {
      canvas.drawLine(
        Offset(inset, y(price)),
        Offset(inset + width, y(price)),
        threshold..color = negative,
      );
    }
    if (exit case final price?) {
      canvas.drawLine(
        Offset(inset, y(price)),
        Offset(inset + width, y(price)),
        threshold..color = positive,
      );
    }
    final line = Paint()
      ..color = ink
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < visibleCount; i++) {
      if (i == gapAt) continue;
      canvas.drawLine(point(i - 1), point(i), line);
    }
    for (var i = 0; i < visibleCount; i++) {
      canvas.drawCircle(point(i), 3.5, Paint()..color = ink);
    }
  }

  @override
  bool shouldRepaint(_PricePainter oldDelegate) =>
      values != oldDelegate.values ||
      visibleCount != oldDelegate.visibleCount ||
      stop != oldDelegate.stop ||
      exit != oldDelegate.exit ||
      gapAt != oldDelegate.gapAt ||
      ink != oldDelegate.ink ||
      negative != oldDelegate.negative ||
      positive != oldDelegate.positive;
}
