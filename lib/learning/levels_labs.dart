import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/market_models.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_signals_section.dart'
    show RecommendationCard, RecommendationField;
import '../widgets/ayre_weekly_report.dart' show WeeklyResultCard, ReportField;
import '../widgets/figure.dart';
import '../widgets/responsive.dart';
import '../widgets/spring.dart';
import 'lab_memory.dart';
import 'learn_design.dart';
import 'risk_graphics.dart';

Widget? buildLevelsLab(String key) => switch (key) {
  'levels' => const _LevelsLab(),
  'risk_win_rate' => const _RiskWinRateLab(),
  'gap_stop' => const _GapStopLab(),
  'price_path' => const _PricePathLab(),
  'recommendation_card' => const _RecommendationLab(),
  'weekly_report_card' => const _ReportLab(),
  _ => null,
};

class _LevelsLab extends StatefulWidget {
  const _LevelsLab();

  @override
  State<_LevelsLab> createState() => _LevelsLabState();
}

enum _Level {
  stop('Stop', AyreGlyph.down),
  entry('Entry', AyreGlyph.handle),
  exit('Exit price', AyreGlyph.up);

  const _Level(this.title, this.icon);
  final String title;
  final AyreGlyph icon;
}

class _LevelsLabState extends State<_LevelsLab> {
  static const _height = 242.0;
  static const _handleHeight = 60.0;
  final _prices = [90.0, 100.0, 120.0];
  _Level _selected = _Level.stop;
  _Level? _dragging;
  double _dragValue = 0;
  late String _prediction;
  bool _revealing = false;

  @override
  void initState() {
    super.initState();
    _prediction = LabMemory.read(context, 'prediction', '');
    if (_prediction.isNotEmpty) {
      _prices[1] = LabMemory.read(context, 'entry', 100.0).clamp(21.0, 219.0);
      _prices[0] = LabMemory.read(
        context,
        'stop',
        85.0,
      ).clamp(20.0, _prices[1] - 1);
      _prices[2] = LabMemory.read(
        context,
        'exit',
        120.0,
      ).clamp(_prices[1] + 1, 220.0);
      _selected =
          _Level.values[LabMemory.read(context, 'activeLevel', 0).clamp(0, 2)];
    }
  }

  void _predict(String answer) {
    setState(() {
      _prediction = answer;
      _revealing = !MediaQuery.disableAnimationsOf(context);
      _prices[0] = 85;
    });
    LabMemory.save(context, 'prediction', answer);
    LabMemory.save(context, 'stop', 85.0);
  }

  void _reset() {
    setState(() {
      _prices.setAll(0, const [90.0, 100.0, 120.0]);
      _prediction = '';
      _selected = _Level.stop;
    });
    LabMemory.save(context, 'prediction', '');
    LabMemory.save(context, 'activeLevel', _selected.index);
    for (final level in _Level.values) {
      LabMemory.save(context, level.name, _prices[level.index]);
    }
  }

  double _min(_Level level) =>
      level == _Level.stop ? 20 : _prices[level.index - 1] + 1;
  double _max(_Level level) =>
      level == _Level.exit ? 220 : _prices[level.index + 1] - 1;

  void _select(_Level level) {
    setState(() => _selected = level);
    LabMemory.save(context, 'activeLevel', level.index);
  }

  void _adjust(_Level level, double value, {bool tick = true}) {
    final next = value.roundToDouble().clamp(_min(level), _max(level));
    if (next == _prices[level.index]) return;
    if (tick && !MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _selected = level;
      _prices[level.index] = next;
    });
    LabMemory.save(context, 'activeLevel', level.index);
    LabMemory.save(context, level.name, next);
  }

  void _release() => setState(() => _dragging = null);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final ask = _prediction.isEmpty;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final [stop, entry, exit] = _prices;
    return LabColumn(
      children: [
        if (ask) ...[
          Text(
            'Say you buy a share at ₹100, with your stop at ₹90. Now you move the stop down from ₹90 to ₹85. What happens to the loss you planned for?',
            style: c.label,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final answer in [
                'It grows',
                'It shrinks',
                'It stays the same',
              ])
                AyreFilterChip(
                  label: answer,
                  selected: false,
                  onTap: () => _predict(answer),
                ),
              TextButton(
                onPressed: () {
                  setState(() => _prediction = 'skip');
                  LabMemory.save(context, 'prediction', 'skip');
                  LabMemory.save(context, 'stop', 90.0);
                },
                child: const Text('Explore without predicting'),
              ),
            ],
          ),
        ],
        TweenAnimationBuilder<double>(
          key: ValueKey(_revealing),
          tween: Tween<double>(begin: _revealing ? 90 : stop, end: stop),
          duration: _revealing && motion ? AppMotion.chartDraw : Duration.zero,
          curve: Curves.easeInOutCubic,
          onEnd: () {
            if (_revealing && mounted) setState(() => _revealing = false);
          },
          builder: (_, stop, _) =>
              _ladder(context, stop.roundToDouble(), !ask && !_revealing),
        ),
        if (!ask && !_revealing) ...[
          Semantics(
            liveRegion: stop == 85 && entry == 100 && exit == 120,
            child: Text(
              _prediction != 'skip' && stop == 85 && entry == 100 && exit == 120
                  ? 'You chose “$_prediction”. Moving the stop ₹5 lower makes the loss you planned for bigger. It grows from ₹10 to ₹15 per share.'
                  : 'Your entry is ${labMoney(entry)}. The stop sits ${labMoney(entry - stop)} '
                        'below it, and the exit price sits ${labMoney(exit - entry)} above it.',
              style: c.reading,
            ),
          ),
          Text(
            'Drag any handle up or down to move it. You can also tap a level to select it and then adjust it.',
            style: c.meta,
          ),
          AyreSlider(
            title: _selected.title,
            min: _min(_selected),
            max: _max(_selected),
            value: _prices[_selected.index],
            onChanged: (value) => _adjust(_selected, value, tick: false),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: _reset,
              child: const Text('Reset levels'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _ladder(BuildContext context, double stop, bool enabled) {
    final c = LearnColors.of(context);
    final prices = [stop, _prices[1], _prices[2]];
    final entry = prices[1];
    final exit = prices[2];
    final risk = entry - stop;
    final reward = exit - entry;
    final colors = [c.loss, c.ink, c.gain];
    final ratio = (reward / risk).toStringAsFixed(2);
    final low = math.min(70.0, stop - 5);
    final high = math.max(130.0, exit + 5);
    double y(double price) => (high - price) / (high - low) * _height;

    Widget handle(_Level level, double cell) {
      final price = prices[level.index];
      final color = colors[level.index];
      final active = level == _selected;
      final compact =
          cell <
              math.max(
                74.0,
                singleLineTextWidth(context, level.title, c.meta) + 20,
              ) ||
          MediaQuery.textScalerOf(context).scale(14) > 17;
      final canRaise = enabled && price < _max(level);
      final canLower = enabled && price > _min(level);
      return Positioned(
        top: y(price),
        left: cell * level.index,
        width: cell,
        height: _handleHeight,
        child: LabHandle(
          selected: active,
          title: level.title,
          price: price,
          onSelect: enabled ? () => _select(level) : null,
          raise: canRaise ? () => _adjust(level, price + 1) : null,
          lower: canLower ? () => _adjust(level, price - 1) : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => _select(level) : null,
            onVerticalDragStart: !enabled
                ? null
                : (_) {
                    _dragValue = price;
                    _dragging = level;
                    _select(level);
                  },
            onVerticalDragUpdate: !enabled
                ? null
                : (details) {
                    final change = details.delta.dy * (high - low) / _height;
                    _dragValue = (_dragValue - change).clamp(
                      _min(level),
                      _max(level),
                    );
                    _adjust(level, _dragValue);
                  },
            onVerticalDragEnd: !enabled ? null : (_) => _release(),
            onVerticalDragCancel: !enabled ? null : _release,
            child: Center(
              child: SpringValue(
                value: _dragging == level ? 1.1 : 1,
                spring: AppSpring.toggleKnob,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(
                    vertical: 5,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: active ? color : c.paper,
                    border: Border.all(width: 1.5, color: color),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: compact
                      ? AyreIcon(
                          level.icon,
                          color: active ? c.paper : color,
                          size: 23,
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              level.title,
                              style: c.meta.copyWith(
                                color: active ? c.paper : color,
                              ),
                            ),
                            Figure(
                              labMoney(price),
                              color: active ? c.paper : color,
                              fontWeight: FontWeight.w800,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            Text(
              'Risk ${labMoney(risk)} · Reward ${labMoney(reward)}',
              style: c.label,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.sage,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Figure(
                  '1 : $ratio',
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: c.forest,
                  semanticsLabel: 'Risk to reward, 1 to $ratio',
                ),
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            height: _height + _handleHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: LabDrawing(
                    painter: PriceLadderPainter(
                      stop: y(stop) + _handleHeight / 2,
                      entry: y(entry) + _handleHeight / 2,
                      exit: y(exit) + _handleHeight / 2,
                      active: _selected.index,
                      colors: c,
                    ),
                  ),
                ),
                for (final level in _Level.values)
                  handle(level, constraints.maxWidth / 3),
              ],
            ),
          ),
        ),
        if (!enabled)
          Text(
            'Stop ${labMoney(stop)} · Entry ${labMoney(entry)} · Exit price ${labMoney(exit)}',
            style: c.meta,
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              for (final level in _Level.values)
                _Spot(
                  label: level.title,
                  value: labMoney(prices[level.index]),
                  detail: level == _Level.entry
                      ? '0%'
                      : formatDelta(
                          (prices[level.index] - entry) / entry * 100,
                        ),
                  color: colors[level.index],
                  icon: level.icon,
                  selected: level == _selected,
                  onTap: () => _select(level),
                ),
            ],
          ),
      ],
    );
  }
}

class _RiskWinRateLab extends StatefulWidget {
  const _RiskWinRateLab();

  @override
  State<_RiskWinRateLab> createState() => _RiskWinRateLabState();
}

class _RiskWinRateLabState extends State<_RiskWinRateLab> {
  late double _multiple;
  late double _wins;

  @override
  void initState() {
    super.initState();
    _multiple = LabMemory.read(context, 'multiple', 2.0).clamp(.5, 5.0);
    _wins = LabMemory.read(context, 'wins', 40.0).clamp(0.0, 100.0);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = LearnColors.of(context);
    final breakEven = 100 / (1 + _multiple);
    final losses = 100 - _wins;
    final grossWins = (_multiple * 10 * _wins).round();
    final grossLosses = (losses * 10).round();
    final average = (grossWins - grossLosses) / 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        LearnCanvas(
          caption:
              'Each block stands for one trade out of 100. A bar means a win, and a dot means a loss.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                'You break even if you win ${breakEven.toStringAsFixed(1)}% of your trades',
                style: AppTypo.cardTitle(t),
              ),
              Semantics(
                image: true,
                label:
                    '${_wins.round()} wins and ${losses.round()} losses out of 100.',
                child: SizedBox(
                  height: 92,
                  child: LabDrawing(
                    painter: _OutcomeGrid(_wins.round(), c.gain, c.loss),
                  ),
                ),
              ),
              LearnBars(
                items: [
                  (
                    label: '${_wins.round()} wins',
                    value: grossWins.toDouble(),
                    display: '+${labMoney(grossWins)}',
                    color: c.gain,
                  ),
                  (
                    label: '${losses.round()} losses',
                    value: grossLosses.toDouble(),
                    display: labMoney(-grossLosses),
                    color: c.loss,
                  ),
                ],
              ),
              Text(
                'Average per trade: ${labMoney(average)}',
                style: AppTypo.rowLabel(t),
              ),
            ],
          ),
        ),
        AyreSlider(
          title: 'Wins out of 100',
          value: _wins,
          min: 0,
          max: 100,
          format: (value) => '${value.round()}',
          onChanged: (value) {
            setState(() => _wins = value);
            LabMemory.save(context, 'wins', value);
          },
        ),
        AyreSlider(
          title: 'Reward for each ₹1 of risk',
          value: _multiple,
          min: .5,
          max: 5,
          step: .1,
          format: (value) => '₹${value.toStringAsFixed(1)}',
          onChanged: (value) {
            setState(() => _multiple = value);
            LabMemory.save(context, 'multiple', value);
          },
        ),
        Text(
          'Each win gains ${labMoney((_multiple * 10).round())} and each loss costs ₹10. '
          'If your win rate is exactly at break-even, your total gains are exactly equal to your total losses, before fees.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _OutcomeGrid extends CustomPainter {
  const _OutcomeGrid(this.wins, this.gain, this.loss);
  final int wins;
  final Color gain;
  final Color loss;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final column = size.width / 20;
    final row = size.height / 5;
    for (var i = 0; i < 100; i++) {
      final center = Offset((i % 20 + .5) * column, (i ~/ 20 + .5) * row);
      if (i < wins) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center,
              width: column * .72,
              height: row * .8,
            ),
            const Radius.circular(2),
          ),
          paint..color = gain,
        );
      } else {
        canvas.drawCircle(
          center,
          math.min(column, row) * .3,
          paint..color = loss,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_OutcomeGrid old) =>
      old.wins != wins || old.gain != gain || old.loss != loss;
}

class _GapStopLab extends StatefulWidget {
  const _GapStopLab();

  @override
  State<_GapStopLab> createState() => _GapStopLabState();
}

class _GapStopLabState extends State<_GapStopLab> {
  late double _opening;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _opening = LabMemory.read(context, 'opening', 84.0).clamp(70.0, 105.0);
  }

  void _setOpening(double value) {
    if (_opening > 90 &&
        value <= 90 &&
        !MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.lightImpact();
    }
    setState(() {
      _editing = true;
      _opening = value;
    });
    LabMemory.save(context, 'opening', value);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final hit = _opening <= 90;
    return LabColumn(
      children: [
        LearnPlayback(
          key: ValueKey((_opening, _editing)),
          autoPlay: !_editing,
          duration: const Duration(milliseconds: 2400),
          onComplete: hit ? HapticFeedback.lightImpact : null,
          builder: (context, progress) {
            final opened = progress >= 1;
            final filled = opened && hit;
            return LabColumn(
              children: [
                Text(
                  progress < .5
                      ? 'Day 1 · Entry ₹100'
                      : !opened
                      ? 'The market closed at ₹96'
                      : filled
                      ? 'Stop hit · Filled at ${labMoney(_opening)}'
                      : 'Opened above the stop',
                  style: c.label,
                ),
                _PricePlot(
                  values: [100, 98, 96, _opening],
                  progress: progress,
                  gap: true,
                  hit: filled,
                  description:
                      'Entry ₹100. Stop ₹90. The market closes at ₹96. '
                      '${opened ? 'It reopens at ${labMoney(_opening)}.' : 'Waiting for the next session.'}',
                ),
                Text('₹96 close → ${labMoney(_opening)} open', style: c.meta),
                LearnBars(
                  scale: 30,
                  items: [
                    (
                      label: 'Planned loss',
                      value: 10.0,
                      display: '₹10',
                      color: c.muted,
                    ),
                    (
                      label: 'Actual loss in this example',
                      value: filled ? 100 - _opening : 0.0,
                      display: !opened
                          ? 'Waiting'
                          : filled
                          ? labMoney(100 - _opening)
                          : 'No fill',
                      color: c.loss,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        AyreSlider(
          title: 'Next opening price',
          value: _opening,
          min: 70,
          max: 105,
          onChanged: _setOpening,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (label, price) in const [
              ('Gap down', 84.0),
              ('At the stop', 90.0),
              ('Flat open', 96.0),
            ])
              AyreFilterChip(
                label: label,
                selected: _opening == price,
                onTap: () => _setOpening(price),
              ),
          ],
        ),
        Text(
          hit
              ? _opening == 90
                    ? 'In this example, the market order sells at ₹90. You lose the ₹10 you planned for.'
                    : 'The stop triggers a market order, and that order sells at the opening price. '
                          'So you lose ${labMoney(90 - _opening)} more per share than you planned.'
              : 'The first price on day 2 is above ₹90, so the stop does not trigger.',
          style: c.reading,
        ),
      ],
    );
  }
}

enum _PathKind {
  stop('Stop', [100, 103, 98, 95, 90]),
  exit('Exit price', [100, 96, 104, 112, 120]),
  neither('Neither', [100, 106, 97, 110, 103]);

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
  late _PathKind _kind;

  @override
  void initState() {
    super.initState();
    _kind = _PathKind.values[LabMemory.read(context, 'path', 0).clamp(0, 2)];
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final prices = _kind.prices;
    return LabColumn(
      children: [
        Text('You start at ₹100. Pick a path and watch it play.', style: c.label),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final kind in _PathKind.values)
              AyreFilterChip(
                label: kind.label,
                selected: kind == _kind,
                onTap: () {
                  setState(() => _kind = kind);
                  LabMemory.save(context, 'path', kind.index);
                },
              ),
          ],
        ),
        LearnPlayback(
          key: ValueKey(_kind),
          autoPlay: true,
          duration: const Duration(seconds: 3),
          onComplete: _kind == _PathKind.neither
              ? null
              : HapticFeedback.lightImpact,
          builder: (context, progress) {
            final step = (4 * progress).floor();
            final fraction = Curves.easeInOut.transform(progress * 4 - step);
            final price = step == 4
                ? prices.last
                : prices[step] + (prices[step + 1] - prices[step]) * fraction;
            final result = step < 4
                ? 'Moment ${step + 1} of 5'
                : switch (_kind) {
                    _PathKind.stop => 'Stop hit · −10%',
                    _PathKind.exit => 'Exit price hit · +20%',
                    _PathKind.neither => 'Still open · Neither level was reached',
                  };
            return LabColumn(
              children: [
                RiskResult(result, labMoney(price, decimals: 2), roll: false),
                _PricePlot(
                  values: prices,
                  progress: (step + fraction) / 4,
                  hit: step == 4 && _kind != _PathKind.neither,
                  description:
                      '${_kind.label} path, moment ${step + 1}. The price is ${labMoney(price)}. '
                      'The stop is ₹90 and the exit price is ₹120.',
                ),
              ],
            );
          },
        ),
        Text(
          'Whichever level the price touches first ends this example. '
          'The third path never reaches either level, so there is no final result yet.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _PricePlot extends StatelessWidget {
  const _PricePlot({
    required this.values,
    required this.description,
    required this.progress,
    required this.hit,
    this.gap = false,
  });

  final List<double> values;
  final String description;
  final double progress;
  final bool hit;
  final bool gap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final motion = !MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: description,
      image: true,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!gap)
              Text('Exit price ₹120', style: c.meta.copyWith(color: c.gain)),
            TweenAnimationBuilder<double>(
              key: ValueKey(hit),
              tween: Tween(begin: hit && motion ? 0 : 1, end: 1),
              duration: motion
                  ? const Duration(milliseconds: 550)
                  : Duration.zero,
              builder: (_, pulse, _) => SizedBox(
                height: gap ? 200 : 235,
                width: double.infinity,
                child: CustomPaint(
                  painter: _PricePainter(values, progress, gap, c, hit, pulse),
                ),
              ),
            ),
            Text(
              gap ? 'Stop ₹90, drawn as a dashed line.' : 'Stop ₹90 · dashed line',
              style: c.meta.copyWith(color: c.loss),
            ),
            if (gap)
              Text(
                'The shaded band marked “Closed” is the time overnight when '
                'the market is shut, so no price line joins the two days.',
                style: c.meta,
              ),
          ],
        ),
      ),
    );
  }
}

class _PricePainter extends CustomPainter {
  const _PricePainter(
    this.values,
    this.progress,
    this.gap,
    this.c,
    this.hit,
    this.pulse,
  );

  final List<double> values;
  final double progress;
  final bool gap;
  final LearnColors c;
  final bool hit;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 17.0;
    final low = gap ? 70.0 : 90.0;
    final high = gap ? 105.0 : 120.0;
    final width = math.max(0.0, size.width - 2 * inset);
    final height = math.max(0.0, size.height - 2 * inset);
    double y(double price) => inset + (high - price) / (high - low) * height;
    Offset point(int i) {
      final fraction = gap ? (i == 3 ? .92 : i * .23) : i / (values.length - 1);
      return Offset(inset + fraction * width, y(values[i]));
    }

    if (gap) {
      // The market is shut. No line joins prices across the overnight band.
      final closed = Rect.fromLTRB(
        inset + .52 * width,
        inset,
        inset + .82 * width,
        inset + height,
      );
      canvas.drawRect(closed, Paint()..color = c.line.withValues(alpha: .48));
      canvas.save();
      canvas.clipRect(closed);
      for (var i = closed.left; i < closed.right + height; i += 9) {
        canvas.drawLine(
          Offset(i, closed.top),
          Offset(i - height, closed.bottom),
          Paint()..color = c.line,
        );
      }
      canvas.restore();
      final label = TextPainter(
        text: TextSpan(text: 'Closed', style: c.meta),
        textDirection: TextDirection.ltr,
      )..layout();
      if (label.width < closed.width) {
        label.paint(
          canvas,
          Offset(closed.center.dx - label.width / 2, closed.top + 6),
        );
      }
      label.dispose();
    }

    final threshold = Paint()
      ..strokeWidth = 2
      ..color = c.loss;
    for (var x = inset; x < inset + width; x += 8) {
      canvas.drawLine(
        Offset(x, y(90)),
        Offset(math.min(x + 4, inset + width), y(90)),
        threshold,
      );
    }
    if (!gap) {
      canvas.drawLine(
        Offset(inset, y(120)),
        Offset(inset + width, y(120)),
        threshold..color = c.gain,
      );
    }
    final brush = Paint()
      ..color = c.ink
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    final end = gap ? 2 : values.length - 1;
    final cursor = progress * 4;
    var dot = point(0);
    canvas.drawCircle(dot, 3, brush);
    for (var i = 1; i <= end && cursor > i - 1; i++) {
      dot = Offset.lerp(
        point(i - 1),
        point(i),
        (cursor - i + 1).clamp(0.0, 1.0),
      )!;
      canvas.drawLine(point(i - 1), dot, brush);
      canvas.drawCircle(dot, 3, brush);
    }
    if (gap && progress >= 1) dot = point(3);
    final tint = !hit
        ? c.ink
        : values.last <= 90
        ? c.loss
        : c.gain;
    if (hit) {
      canvas.drawCircle(
        dot,
        9 + 9 * pulse,
        brush..color = tint.withValues(alpha: .36 * (1 - pulse)),
      );
    }
    canvas.drawCircle(dot, 8, brush..color = c.paper);
    canvas.drawCircle(dot, 5.5, brush..color = tint);
    if (hit) {
      canvas.drawCircle(dot, 10, brush..style = PaintingStyle.stroke);
    }
  }

  @override
  bool shouldRepaint(_PricePainter old) =>
      old.values != values ||
      old.progress != progress ||
      old.gap != gap ||
      old.c.dark != c.dark ||
      old.c.loss != c.loss ||
      old.c.gain != c.gain ||
      old.pulse != pulse ||
      old.hit != hit;
}

/// A selectable legend for the price ladder, including the distance from entry.
class _Spot extends StatelessWidget {
  const _Spot({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
    required this.icon,
    required this.onTap,
    required this.selected,
  });

  final String label;
  final String value;
  final String detail;
  final Color color;
  final AyreGlyph icon;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = LearnColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $value, $detail',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        borderRadius: BorderRadius.circular(10),
        color: selected ? c.ink.withValues(alpha: .09) : Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AyreIcon(icon, size: 16, color: color),
                    Text(label, style: AppTypo.meta(t)),
                  ],
                ),
                Text(value, style: AppTypo.rowLabel(t, color: color)),
                Text(detail, style: AppTypo.body(t, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

typedef _Callout = ({String label, String explanation});

class _CardTour<T extends Enum> extends StatefulWidget {
  const _CardTour({
    required this.fields,
    required this.card,
    required this.memoryKey,
  });

  final String memoryKey;

  final Map<T, _Callout> fields;
  final Widget Function(Widget Function(T, Widget)) card;

  @override
  State<_CardTour<T>> createState() => _CardTourState<T>();
}

class _CardTourState<T extends Enum> extends State<_CardTour<T>> {
  late int _index;
  final _caption = GlobalKey();

  @override
  void initState() {
    super.initState();
    _index = LabMemory.read(
      context,
      widget.memoryKey,
      0,
    ).clamp(0, widget.fields.length - 1);
  }

  void _select(int index) {
    setState(() => _index = index);
    LabMemory.save(context, widget.memoryKey, index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final caption = _caption.currentContext;
      final box = caption?.findRenderObject();
      if (caption == null || box == null || !box.attached) return;
      Scrollable.maybeOf(caption, axis: Axis.vertical)?.position.ensureVisible(
        box,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(caption)
            ? Duration.zero
            : const Duration(milliseconds: 220),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final fields = widget.fields.keys.toList();
    final field = widget.fields[fields[_index]]!;
    final motion = !MediaQuery.disableAnimationsOf(context);

    Widget mark(T key, Widget child) {
      final index = fields.indexOf(key);
      if (index < 0) return child;
      final active = index == _index;
      final radius = BorderRadius.circular(10);
      return Semantics(
        button: true,
        selected: active,
        label: 'Field ${index + 1}, ${widget.fields[key]!.label}',
        onTap: () => _select(index),
        excludeSemantics: true,
        child: Material(
          color: active ? c.tint('market') : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: active ? BorderSide(color: c.forest, width: 1.5) : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: () => _select(index),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(active),
                      tween: Tween(begin: active && motion ? .72 : 1, end: 1),
                      duration: motion
                          ? const Duration(milliseconds: 450)
                          : Duration.zero,
                      curve: Curves.easeOutBack,
                      builder: (context, scale, badge) =>
                          Transform.scale(scale: scale, child: badge),
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                          color: active ? c.forest : c.sage,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: c.meta.copyWith(
                            color: active ? c.paper : c.forest,
                          ),
                        ),
                      ),
                    ),
                  ),
                  child,
                  const SizedBox(height: 5),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        widget.card(mark),
        LearnCanvas(
          key: _caption,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Previous field',
                    onPressed: _index == 0 ? null : () => _select(_index - 1),
                    icon: AyreIcon(AyreGlyph.back, color: _index == 0 ? c.line : c.forest),
                  ),
                  Expanded(
                    child: Text(
                      '${_index + 1} of ${fields.length}',
                      style: c.meta,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next field',
                    onPressed: _index + 1 == fields.length
                        ? null
                        : () => _select(_index + 1),
                    icon: AyreIcon(
                      AyreGlyph.forward,
                      color: _index + 1 == fields.length ? c.line : c.forest,
                    ),
                  ),
                ],
              ),
              LinearProgressIndicator(
                value: (_index + 1) / fields.length,
                backgroundColor: c.line,
                color: c.forest,
                borderRadius: BorderRadius.circular(3),
                semanticsLabel: 'Field ${_index + 1} of ${fields.length}',
              ),
              const SizedBox(height: 4),
              Semantics(
                liveRegion: true,
                label: '${field.label}. ${field.explanation}',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Text(field.label, style: c.label.copyWith(color: c.forest)),
                    Text(field.explanation, style: c.reading),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecommendationLab extends StatelessWidget {
  const _RecommendationLab();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Text(
        'Tap a number on this made-up recommendation to explore that part of the card.',
        style: AppTypo.body(context.tokens),
      ),
      _CardTour<RecommendationField>(
        memoryKey: 'recommendation',
        fields: const {
          RecommendationField.identity: (
            label: 'DEMO · Active',
            explanation:
                'DEMO is the symbol, or short name, of a made-up company. “Active” means the recommendation is still open in the research record. A later update can change that status.',
          ),
          RecommendationField.entry: (
            label: 'Entry price · ₹100',
            explanation:
                'The entry price is the starting point for both percentages on the card.',
          ),
          RecommendationField.stop: (
            label: 'Stop · ₹90',
            explanation:
                'The stop is ₹10 below your entry. That ₹10 is the loss you plan for. Your order could still be filled at a lower price.',
          ),
          RecommendationField.target: (
            label: 'Exit price · ₹120',
            explanation:
                'The exit price is ₹20 above your entry. The 20% shows how far apart those two prices are. It cannot tell you how likely it is that the price gets there.',
          ),
          RecommendationField.rationale: (
            label: 'Why the analyst published the recommendation',
            explanation:
                'The rationale explains the evidence behind the recommendation. In this example, if repeat orders fell, that would weaken the argument. When you read a report with a date on it, check whether there have been updates since it was published.',
          ),
          RecommendationField.riskReward: (
            label: 'Risk and reward · 1 to 2',
            explanation:
                'The stop is ₹10 from your entry, and the exit price is ₹20 away. The needle sits one third of the way from the stop to the exit price. This gauge only compares distances. It cannot predict which level the price will reach.',
          ),
        },
        card: (mark) => RecommendationCard(
          signal: const Signal(
            symbol: 'DEMO',
            name: 'Date added · 9 June 2026',
            entry: 100,
            stop: 90,
            exitPrice: 120,
            rationale:
                'Repeat orders grew. The recommendation depends on customers returning.',
          ),
          current: true,
          marker: mark,
        ),
      ),
    ],
  );
}

class _ReportLab extends StatelessWidget {
  const _ReportLab();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Text(
        'Compare two made-up results. Tap a number to see how to read it.',
        style: AppTypo.reading(context.tokens),
      ),
      const _ReportExamples(),
    ],
  );
}

class _ReportExamples extends StatefulWidget {
  const _ReportExamples();

  @override
  State<_ReportExamples> createState() => _ReportExamplesState();
}

class _ReportExamplesState extends State<_ReportExamples> {
  late bool _target = LabMemory.read(context, 'report/example', 0) == 0;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (i, label) in const ['DEMO · +20%', 'SAMPLE · −10%'].indexed)
              AyreFilterChip(
                label: label,
                selected: _target == (i == 0),
                onTap: () {
                  setState(() => _target = i == 0);
                  LabMemory.save(context, 'report/example', i);
                },
              ),
          ],
        ),
        _ReportExample(key: ValueKey(_target), target: _target),
        Text(
          'These two rows explain the calculation using fictional prices. They don’t represent the analyst’s past performance or any investor’s trades.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _ReportExample extends StatelessWidget {
  const _ReportExample({super.key, required this.target});

  final bool target;

  @override
  Widget build(BuildContext context) {
    final symbol = target ? 'DEMO' : 'SAMPLE';
    final close = target ? '₹120' : '₹90';
    final change = target ? '+20%' : '−10%';
    final result = target ? '+₹20' : '−₹10';
    final date = target ? '12 Jun' : '11 Jun';
    final stock = WeeklyReportStock(
      symbol: symbol,
      profitPct: target ? 20 : -10,
      outcome: target ? 'target' : 'stop_loss',
      entryPrice: 100,
      exitPrice: target ? 120 : 90,
      pnlAmount: target ? 20 : -10,
      dateOfRecommendation: DateTime(2026, 6, 9),
      exitDate: DateTime(2026, 6, target ? 12 : 11),
    );
    return _CardTour<ReportField>(
      memoryKey: 'report/$symbol',
      fields: {
        ReportField.identity: (
          label: '$symbol · ₹100 to $close',
          explanation:
              '$symbol is the symbol of a made-up share. For options, the label looks different. For example, “BUY SEP 3850 CE” also tells you the action (buy), the expiry month (September), the strike (3850) and the type of option (CE).',
        ),
        ReportField.returns: (
          label: '$change · $result per share',
          explanation:
              'Take the ₹100 entry price away from $close, and you get $result per share, before charges. '
              'Divide that change by the entry price and multiply by 100 to get $change.',
        ),
        ReportField.entry: (
          label: 'Entry price · 9 Jun',
          explanation: 'The report starts on 9 Jun, at ₹100.',
        ),
        ReportField.outcome: (
          label: target ? 'Exit price hit' : 'Stop hit',
          explanation: target
              ? 'The report records the exit price you planned, ₹120.'
              : 'The price reached the stop. The report records a loss at ₹90.',
        ),
        ReportField.exit: (
          label: 'Exit price · $date',
          explanation:
              'The report closes this recommendation at $close. That is ${target ? 3 : 2} calendar days '
              'after 9 Jun. If you had made this trade yourself, your fill price or how long you held it could be different.',
        ),
      },
      card: (mark) => WeeklyResultCard(
        stock: stock,
        report: WeeklyReport(
          id: 'example',
          weekStart: DateTime(2026, 6, 8),
          weekEnd: DateTime(2026, 6, 12),
          stocks: [stock],
        ),
        marker: mark,
      ),
    );
  }
}
