import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../onboarding/onboarding_sample_data.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_instrument_tile.dart';
import '../widgets/figure.dart';
import '../widgets/responsive.dart';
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
  stop('Stop loss'),
  entry('Entry'),
  exit('Target');

  const _Level(this.title);
  final String title;
}

class _LevelsLabState extends State<_LevelsLab> {
  final _prices = [90.0, 100.0, 120.0];
  late _Level _selected;

  @override
  void initState() {
    super.initState();
    // Keep old price drafts even when the prediction step is no longer used.
    _prices[1] = LabMemory.read(context, 'entry', 100.0).clamp(21.0, 219.0);
    _prices[0] = LabMemory.read(
      context,
      'stop',
      90.0,
    ).clamp(20.0, _prices[1] - 1);
    _prices[2] = LabMemory.read(
      context,
      'exit',
      120.0,
    ).clamp(_prices[1] + 1, 220.0);
    _selected =
        _Level.values[LabMemory.read(context, 'activeLevel', 0).clamp(0, 2)];
  }

  double _min(_Level level) =>
      level == _Level.stop ? 20 : _prices[level.index - 1] + 1;
  double _max(_Level level) =>
      level == _Level.exit ? 220 : _prices[level.index + 1] - 1;

  void _select(_Level level) {
    setState(() => _selected = level);
    LabMemory.save(context, 'activeLevel', level.index);
  }

  void _adjust(_Level level, double value) {
    final next = value.roundToDouble().clamp(_min(level), _max(level));
    if (next == _prices[level.index]) return;
    setState(() => _prices[level.index] = next);
    LabMemory.save(context, level.name, next);
  }

  void _preset(double stop) {
    setState(() {
      _selected = _Level.stop;
      _prices.setAll(0, [stop, 100.0, 120.0]);
    });
    LabMemory.save(context, 'activeLevel', _selected.index);
    for (final level in _Level.values) {
      LabMemory.save(context, level.name, _prices[level.index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final [stop, entry, target] = _prices;
    final loss = entry - stop;
    final gain = target - entry;
    final ratio = gain / loss;
    final rounded = gain * 100 % loss != 0;
    final division = '${labMoney(gain)} ÷ ${labMoney(loss)}';
    final roundedRatio = (ratio * 100).round() / 100;
    final units = roundedRatio.toStringAsFixed(roundedRatio % 1 == 0 ? 0 : 2);
    final result = ratio < .01
        ? '$division < 0.01'
        : '$division ${rounded ? '≈' : '='} $units';
    final original = entry == 100 && target == 120 && stop == 90;
    final wider = entry == 100 && target == 120 && stop == 85;
    final number = AppTypo.value(context.tokens, fontSize: 17);
    final label = c.meta.copyWith(fontWeight: FontWeight.w700);

    Widget price(_Level level, bool stacked) {
      final active = level == _selected;
      final ink = active ? c.onAccent : c.ink;
      final value = labMoney(_prices[level.index]);
      final title = Text(level.title, style: label.copyWith(color: ink));
      final figure = AyreText(value, style: number.copyWith(color: ink));
      return Semantics(
        selected: active,
        inMutuallyExclusiveGroup: true,
        child: FilledButton(
          onPressed: () => _select(level),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: AppShape.field),
            foregroundColor: ink,
            backgroundColor: active ? c.accent : c.track,
          ).copyWith(side: c.optionFocus(selected: active)),
          child: stacked
              ? Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [title, figure],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [title, figure],
                ),
        ),
      );
    }

    return LearnCanvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Select a price to change', style: c.label),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, bounds) {
              final width = (bounds.maxWidth - 12) / 3;
              final stack =
                  singleLineTextWidth(context, '₹220', number) + 14 > width ||
                  _Level.values.any(
                    (level) =>
                        singleLineTextWidth(context, level.title, label) + 14 >
                        width,
                  );
              return stack
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        for (final level in _Level.values) price(level, true),
                      ],
                    )
                  : Row(
                      spacing: 6,
                      children: [
                        for (final level in _Level.values)
                          Expanded(child: price(level, false)),
                      ],
                    );
            },
          ),
          const SizedBox(height: 6),
          AyreSlider(
            key: ValueKey(_selected),
            title: 'Adjust ${_selected.title.toLowerCase()}',
            min: _min(_selected),
            max: _max(_selected),
            value: _prices[_selected.index],
            onChanged: (value) => _adjust(_selected, value),
          ),
          Divider(height: 20, color: c.line),
          LearnBars(
            items: [
              (
                label: 'Planned loss',
                display:
                    '${labMoney(entry)} − ${labMoney(stop)} = ${labMoney(loss)}',
                value: loss,
                color: c.loss,
              ),
              (
                label: 'Potential gain',
                display:
                    '${labMoney(target)} − ${labMoney(entry)} = ${labMoney(gain)}',
                value: gain,
                color: c.gain,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.sage,
                borderRadius: AppShape.field,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 5,
                children: [
                  Text('Potential gain per ₹1 at risk', style: c.label),
                  AyreText(
                    ratio < .01
                        ? 'Less than ₹0.01'
                        : '${rounded ? 'About ' : ''}₹$units',
                    style: AppTypo.value(
                      context.tokens,
                      fontSize: 24,
                      color: c.forest,
                    ),
                  ),
                  AyreText(result, style: AppTypo.value(context.tokens)),
                  Text(
                    ratio < .01
                        ? 'Before costs'
                        : 'Risk to reward · 1:$units before costs',
                    style: c.meta,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          AyreText(
            original
                ? 'What if you lower the stop to ₹85?'
                : wider
                ? 'The planned loss rose to ₹15. With a ₹20 potential gain, that leaves about ₹1.33 per ₹1 at risk.'
                : gain == loss
                ? 'Both exits are equally far from entry.'
                : gain > loss
                ? 'The target is farther from entry than the stop.'
                : 'The stop is farther from entry than the target.',
            style: c.reading.copyWith(fontSize: 15, height: 1.4),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _preset(original ? 85 : 90),
              icon: AyreIcon(
                original ? AyreGlyph.down : AyreGlyph.refresh,
                size: 17,
                color: c.link,
              ),
              label: Text(original ? 'Set stop to ₹85' : 'Reset prices'),
            ),
          ),
        ],
      ),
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
          caption: 'Each block stands for one trade out of 100. A bar means a win, and a dot means a loss.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AyreText(
                'Break-even win rate · ${breakEven.toStringAsFixed(1)}%',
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
                signed: true,
                items: [
                  (
                    label: '${_wins.round()} wins',
                    value: grossWins.toDouble(),
                    display: signedLabMoney(grossWins),
                    color: c.gain,
                  ),
                  (
                    label: '${losses.round()} losses',
                    value: -grossLosses.toDouble(),
                    display: signedLabMoney(-grossLosses),
                    color: c.loss,
                  ),
                ],
              ),
              Semantics(
                liveRegion: true,
                child: AyreText(
                  'Total before fees · ${signedLabMoney(grossWins - grossLosses)}\n'
                  'Average per trade · ${signedLabMoney(average)}',
                  style: AppTypo.rowLabel(t).copyWith(height: 1.55),
                ),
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
          title: 'Gain for each ₹1 of risk',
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
        AyreText(
          'Each win gains ${labMoney((_multiple * 10).round())} and each loss costs ₹10. '
          'At break-even the two totals cancel, before fees.',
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
          builder: (context, progress) {
            final opened = progress >= 1;
            final filled = opened && hit;
            return LabColumn(
              children: [
                AyreText(
                  progress < .5
                      ? 'Day 1 · Entry ₹100'
                      : !opened
                      ? 'The market closed at ₹96'
                      : filled
                      ? 'Stop loss hit · Filled at ${labMoney(_opening)}'
                      : 'Opened above the stop loss',
                  style: c.label,
                ),
                _PricePlot(
                  values: [100, 98, 96, _opening],
                  progress: progress,
                  gap: true,
                  hit: filled,
                  description:
                      'Entry ₹100. Stop loss ₹90. The market closes at ₹96. '
                      '${opened ? 'It reopens at ${labMoney(_opening)}.' : 'Waiting for the next session.'}',
                ),
                AyreText(
                  '₹96 close → ${labMoney(_opening)} open',
                  style: c.meta,
                ),
                LearnBars(
                  scale: 30,
                  items: [
                    (
                      label: 'Planned loss',
                      value: 10.0,
                      display: '↓ −₹10',
                      color: c.muted,
                    ),
                    (
                      label: 'Actual loss in this example',
                      value: filled ? 100 - _opening : 0.0,
                      display: !opened
                          ? 'Waiting'
                          : filled
                          ? signedLabMoney(_opening - 100)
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
              ('At the stop loss', 90.0),
              ('Flat open', 96.0),
            ])
              AyreFilterChip(
                label: label,
                selected: _opening == price,
                onTap: () => _setOpening(price),
              ),
          ],
        ),
        AyreText(
          hit
              ? _opening == 90
                    ? 'In this example, the market order sells at ₹90. You lose the ₹10 you planned for.'
                    : 'The stop loss triggers a market order, and that order sells at the opening price. '
                          'So you lose ${labMoney(90 - _opening)} more per share than you planned.'
              : 'The first price on day 2 is above ₹90, so the stop loss does not trigger.',
          style: c.reading,
        ),
      ],
    );
  }
}

enum _PathKind {
  stop('Stop loss', [100, 103, 98, 95, 90]),
  exit('Target', [100, 96, 104, 112, 120]),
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
        AyreText(
          'You start at ₹100. Pick a path and watch it play.',
          style: c.label,
        ),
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
          builder: (context, progress) {
            final step = (4 * progress).floor();
            final fraction = Curves.easeInOut.transform(progress * 4 - step);
            final price = step == 4
                ? prices.last
                : prices[step] + (prices[step + 1] - prices[step]) * fraction;
            final result = step < 4
                ? 'Moment ${step + 1} of 5'
                : switch (_kind) {
                    _PathKind.stop => 'Stop loss hit · ↓ −10%',
                    _PathKind.exit => 'Target hit · ↑ +20%',
                    _PathKind.neither =>
                      'Still open · Neither level was reached',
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
                      'The stop loss is ₹90 and the target is ₹120.',
                ),
              ],
            );
          },
        ),
        AyreText(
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
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      label: description,
      image: true,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!gap)
              AyreText('Target ₹120', style: c.meta.copyWith(color: c.gain)),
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
                  painter: _PricePainter(
                    values,
                    progress,
                    gap,
                    c,
                    hit,
                    pulse,
                    scaler,
                  ),
                ),
              ),
            ),
            AyreText(
              gap
                  ? 'Stop loss ₹90, drawn as a dashed line.'
                  : 'Stop loss ₹90 · dashed line',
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
    this.scaler,
  );

  final List<double> values;
  final double progress;
  final bool gap;
  final LearnColors c;
  final bool hit;
  final double pulse;
  final TextScaler scaler;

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
        textScaler: scaler,
      )..layout();
      if (label.width + 4 <= closed.width &&
          label.height + 6 <= closed.height) {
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
      old.c != c ||
      old.scaler != scaler ||
      old.pulse != pulse ||
      old.hit != hit;
}

/// A labelled figure stays on the same baseline as its caption when it fits.
class _LabelValue extends StatelessWidget {
  const _LabelValue(this.label, this.value, {this.ink}) : group = const [];

  _LabelValue.at(this.group, int index, {required this.ink})
    : label = group[index].$1,
      value = group[index].$2;

  final String label;
  final String value;
  final Color? ink;
  // Matching rows in the two examples must change layout together.
  final List<(String, String)> group;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final style = AppTypo.value(context.tokens, fontSize: 17, color: ink);
    final caption = AyreText(label, style: c.label);
    final amount = AyreText(
      value,
      style: style,
      textDirection: TextDirection.ltr,
    );
    return LayoutBuilder(
      builder: (context, size) {
        double requiredWidth(String a, String b) =>
            singleLineTextWidth(context, a, c.label) +
            12 +
            singleLineTextWidth(context, b, style);
        if (requiredWidth(label, value) > size.maxWidth ||
            group.any((row) => requiredWidth(row.$1, row.$2) > size.maxWidth)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [caption, amount],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [caption, amount],
        );
      },
    );
  }
}

class _RecommendationLab extends StatefulWidget {
  const _RecommendationLab();

  @override
  State<_RecommendationLab> createState() => _RecommendationLabState();
}

class _RecommendationLabState extends State<_RecommendationLab> {
  static const _plan = OnboardingSamples.recommendation;
  late bool _higher = LabMemory.read(context, 'higherFill', false);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final entry = _plan.entry!;
    final target = _plan.exitPrice!;
    final stop = _plan.stop!;
    final paid = _higher ? entry + 5 : entry;
    final date = formatDisplayDate(
      DateTime.parse(_plan.addedOn!),
      includeYear: false,
    );
    final note = c.reading.copyWith(fontSize: 14, height: 1.4, color: c.muted);

    Widget level(String label, num price, String meaning, Color color) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            _LabelValue(label, labMoney(price), ink: color),
            AyreText(meaning, style: note),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LearnCanvas(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AyreInstrumentTile(symbol: _plan.symbol, name: _plan.name),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          children: [
                            Text(_plan.symbol, style: c.sectionTitle),
                            Text('Published $date', style: c.meta),
                          ],
                        ),
                        Text('${_plan.name} · Fictional stock', style: c.meta),
                      ],
                    ),
                  ),
                ],
              ),
              Divider(height: 22, color: c.line),
              level(
                'Entry price',
                entry,
                'The analyst’s starting price.',
                c.ink,
              ),
              const SizedBox(height: 12),
              level(
                'Target',
                target,
                'A possible exit, 20% above entry.',
                c.gain,
              ),
              const SizedBox(height: 12),
              level(
                'Stop loss',
                stop,
                'A planned exit, 10% below entry.',
                c.loss,
              ),
              Divider(height: 22, color: c.line),
              Text('Rationale · Why this stock?', style: c.label),
              const SizedBox(height: 4),
              Text(
                'Repeat orders grew. The analyst expects customers to keep coming back.',
                style: note,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('What if you pay more?', style: c.sectionTitle),
        const SizedBox(height: 6),
        Text('Keep the same target and stop.', style: note),
        const SizedBox(height: 10),
        AyreSegmented<bool>(
          segments: [
            AyreSegment(value: false, label: 'Pay ${labMoney(entry)}'),
            AyreSegment(value: true, label: 'Pay ${labMoney(entry + 5)}'),
          ],
          value: _higher,
          onChanged: (value) {
            setState(() => _higher = value);
            LabMemory.save(context, 'higherFill', value);
          },
        ),
        const SizedBox(height: 12),
        LearnCanvas(
          child: LabColumn(
            children: [
              LearnBars(
                items: [
                  (
                    label: 'Planned loss',
                    value: (paid - stop).toDouble(),
                    display: labMoney(paid - stop),
                    color: c.loss,
                  ),
                  (
                    label: 'Potential gain',
                    value: (target - paid).toDouble(),
                    display: labMoney(target - paid),
                    color: c.gain,
                  ),
                ],
                scale: (target - entry).toDouble(),
              ),
              Semantics(
                liveRegion: true,
                child: AyreText(
                  _higher
                      ? 'At ₹105, both exits are ₹15 away. You could gain ₹1 per ₹1 at risk.'
                      : 'At ₹100, the target is twice as far away as the stop. You could gain ₹2 per ₹1 at risk.',
                  style: c.reading.copyWith(fontSize: 15, height: 1.42),
                ),
              ),
              Text('Per share before costs', style: c.meta),
            ],
          ),
        ),
      ],
    );
  }
}

/// Both outcomes stay visible. Only the position size changes.
class _ReportLab extends StatefulWidget {
  const _ReportLab();

  @override
  State<_ReportLab> createState() => _ReportLabState();
}

class _ReportLabState extends State<_ReportLab> {
  late int _shares = LabMemory.read(context, 'shareCount', 1) == 5 ? 5 : 1;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final stocks = OnboardingSamples.report.stocks;
    final note = c.reading.copyWith(fontSize: 14, height: 1.4, color: c.muted);
    String change(num value) =>
        '${value < 0 ? '−' : '+'}${labMoney(value.abs())}';

    final outcomes = [
      for (final stock in stocks)
        (
          '${stock.symbol} · ${stock.targetHit ? 'Target hit' : 'Stop loss hit'}',
          '${stock.profitPct! > 0 ? '+' : '−'}${stock.profitPct!.abs().toInt()}%',
        ),
    ];
    final differences = [
      for (final stock in stocks)
        (
          '${labMoney(stock.exitPrice!)} − ${labMoney(stock.entryPrice!)}',
          '${change(stock.pnlAmount!)} per share',
        ),
    ];
    final totals = [
      for (final stock in stocks)
        (
          '${stock.symbol} ${stock.targetHit ? 'gain' : 'loss'}',
          '$_shares × ${labMoney(stock.pnlAmount!.abs())} = ${labMoney(stock.pnlAmount!.abs() * _shares)}',
        ),
    ];

    Widget result(int index) {
      final stock = stocks[index];
      final date = stock.exitDate!;
      final start = stock.dateOfRecommendation!;
      final days = DateTime.utc(
        date.year,
        date.month,
        date.day,
      ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
      final tone = stock.targetHit ? c.gain : c.loss;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          _LabelValue.at(outcomes, index, ink: tone),
          AyreText(
            'Exit ${formatDisplayDate(date, includeYear: false)} · $days calendar days',
            style: note,
          ),
          _LabelValue.at(differences, index, ink: tone),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LearnCanvas(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Two fictional stocks · ₹100 entry on 9 Jun',
                style: c.kicker,
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < stocks.length; i++) ...[
                if (i > 0) Divider(height: 26, color: c.line),
                result(i),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        AyreText(
          'SAMPLE closed a day earlier. Divide its ₹10 loss by the ₹100 entry to get a 10% loss.',
          style: c.reading.copyWith(fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 18),
        Text('One share or five?', style: c.sectionTitle),
        const SizedBox(height: 10),
        AyreSegmented<int>(
          segments: const [
            AyreSegment(value: 1, label: '1 share'),
            AyreSegment(value: 5, label: '5 shares'),
          ],
          value: _shares,
          onChanged: (value) {
            setState(() => _shares = value);
            LabMemory.save(context, 'shareCount', value);
          },
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: LearnCanvas(
            child: LabColumn(
              children: [
                Text('Total change before costs', style: c.kicker),
                for (final (index, stock) in stocks.indexed)
                  _LabelValue.at(
                    totals,
                    index,
                    ink: stock.targetHit ? c.gain : c.loss,
                  ),
                AyreText(
                  _shares == 1
                      ? 'Switch to five shares to see which numbers change.'
                      : 'Five shares cost ₹500. The rupee amounts are five times larger. Returns stay at +20% and −10%.',
                  style: note,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
