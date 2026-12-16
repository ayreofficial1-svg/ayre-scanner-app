import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/market_models.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_signals_section.dart' show RecommendationCard, RecommendationField;
import '../widgets/ayre_weekly_report.dart' show WeeklyResultCard, ReportField;
import '../widgets/figure.dart';
import '../widgets/responsive.dart';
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
  stop('Stop', Icons.arrow_downward),
  entry('Entry', Icons.drag_handle),
  exit('Exit', Icons.arrow_upward);

  const _Level(this.title, this.icon);
  final String title;
  final IconData icon;
}

class _LevelsLabState extends State<_LevelsLab> {
  static const _height = 232.0;
  static const _initial = [90.0, 100.0, 120.0];

  final _prices = [..._initial];
  _Level _selected = _Level.entry;
  double _dragValue = 0;

  double _min(_Level level) => level == _Level.stop ? 20 : _prices[level.index - 1] + 1;
  double _max(_Level level) => level == _Level.exit ? 220 : _prices[level.index + 1] - 1;

  void _adjust(_Level level, double value) {
    setState(() {
      _selected = level;
      _prices[level.index] = value.roundToDouble().clamp(_min(level), _max(level));
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = LearnColors.of(context);
    final [stop, entry, exit] = _prices;
    final risk = entry - stop;
    final reward = exit - entry;
    final colors = [c.loss, c.ink, c.gain];
    final ratio = (reward / risk).toStringAsFixed(2);
    final low = math.min(70.0, stop - 5);
    final high = math.max(130.0, exit + 5);
    double y(double price) => (high - price) / (high - low) * _height;
    const handleHeight = AppSpace.minTarget;
    final value = _prices[_selected.index];
    final distance = (value - entry) / entry * 100;
    final priceTag = '${_selected.title}  ${labMoney(value)}'
        '${_selected == _Level.entry ? '' : '  ${formatDelta(distance)}'}';

    Widget handle(_Level level) {
      final price = _prices[level.index];
      final color = colors[level.index];
      final active = level == _selected;
      return Positioned(
        top: y(price),
        left: 0,
        right: 0,
        height: handleHeight,
        child: Align(
          alignment: Alignment((level.index - 1) * 0.8, 0),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _selected = level),
            onVerticalDragStart: (_) {
              _dragValue = price;
              setState(() => _selected = level);
            },
            onVerticalDragUpdate: (details) {
              final change = details.delta.dy * (high - low) / _height;
              _dragValue = (_dragValue - change).clamp(_min(level), _max(level));
              _adjust(level, _dragValue);
            },
            child: SizedBox.square(
              dimension: AppSpace.minTarget,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: active ? color : c.paper,
                    border: Border.all(width: 2, color: color),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Icon(level.icon, color: active ? c.paper : color, size: 18),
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
      spacing: 12,
      children: [
        LearnCanvas(
          caption: 'Drag a handle up or down, or select a level and use the slider.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Risk / reward   1 : $ratio', style: AppTypo.cardTitle(t)),
              const SizedBox(height: 8),
              Text(labMoney(high), style: AppTypo.meta(t)),
              Semantics(
                image: true,
                excludeSemantics: true,
                label: 'Stop ${labMoney(stop)} below entry ${labMoney(entry)}. '
                    'Exit ${labMoney(exit)} above entry. Scale from ${labMoney(low)} to ${labMoney(high)}.',
                child: SizedBox(
                  height: _height + handleHeight,
                  child: Stack(
                    children: [
                      for (final (from, to, color) in [
                        (exit, entry, c.gain),
                        (entry, stop, c.loss),
                      ])
                        Positioned(
                          left: 0,
                          right: 0,
                          top: y(from) + handleHeight / 2,
                          height: y(to) - y(from),
                          child: ColoredBox(color: color.withValues(alpha: .09)),
                        ),
                      for (final level in _Level.values)
                        Positioned(
                          left: 0,
                          right: 0,
                          top: y(_prices[level.index]) + handleHeight / 2 - 1,
                          child: Container(
                            height: level == _selected ? 2.5 : 1,
                            color: colors[level.index],
                          ),
                        ),
                      // Keep the active line labelled. Separate controls below
                      // carry all prices when text would crowd the handles.
                      Positioned(
                        top: y(value),
                        height: handleHeight,
                        left: _selected == _Level.stop ? 58 : 0,
                        right: _selected == _Level.stop ? 0 : 58,
                        child: IgnorePointer(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final style = AppTypo.meta(t).copyWith(color: colors[_selected.index]);
                              final available = _selected == _Level.entry
                                  ? (constraints.maxWidth + 58) / 2 - 24
                                  : constraints.maxWidth;
                              final tag = singleLineTextWidth(context, priceTag, style) + 12 <= available
                                  ? priceTag : labMoney(value);
                              if (singleLineTextWidth(context, tag, style) + 12 > available ||
                                  MediaQuery.textScalerOf(context).scale(14) > 30) {
                                return const SizedBox.shrink();
                              }
                              return Align(
                                alignment: _selected == _Level.stop
                                    ? Alignment.centerRight : Alignment.centerLeft,
                                child: ColoredBox(
                                  color: c.surface,
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Text(tag, style: style),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      for (final level in _Level.values) handle(level),
                    ],
                  ),
                ),
              ),
              Text(labMoney(low), style: AppTypo.meta(t)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  for (final level in _Level.values)
                    _Spot(
                      label: level.title,
                      value: labMoney(_prices[level.index]),
                      detail: level == _Level.entry
                          ? '0%'
                          : formatDelta((_prices[level.index] - entry) / entry * 100),
                      color: colors[level.index],
                      icon: level.icon,
                      selected: level == _selected,
                      onTap: () => setState(() => _selected = level),
                    ),
                ],
              ),
            ],
          ),
        ),
        LabSlider(
          title: _selected.title,
          min: _min(_selected),
          max: _max(_selected),
          value: value,
          onChanged: (price) => _adjust(_selected, price),
        ),
        Text(
          'From entry, the stop is ${labMoney(risk)} lower and the target is '
          '${labMoney(reward)} higher. These distances are per share, before costs. '
          'An actual fill can change the result.',
          style: c.reading,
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
  double _multiple = 2;
  double _wins = 40;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = LearnColors.of(context);
    final breakEven = 100 / (1 + _multiple);
    final losses = 100 - _wins;
    final grossWins = (_multiple * 100 * _wins).round();
    final grossLosses = (losses * 100).round();
    final average = (grossWins - grossLosses) / 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        LearnCanvas(
          caption: 'Each block is one outcome. A bar marks a win and a dot marks a loss.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text('Break-even at ${breakEven.toStringAsFixed(1)}% wins',
                  style: AppTypo.cardTitle(t)),
              Semantics(
                image: true,
                label: '${_wins.round()} wins and ${losses.round()} losses out of 100.',
                child: SizedBox(
                  height: 92,
                  child: CustomPaint(painter: _OutcomeGrid(_wins.round(), c.gain, c.loss)),
                ),
              ),
              LearnBars(items: [
                (label: '${_wins.round()} wins', value: grossWins.toDouble(),
                  display: '+${labMoney(grossWins)}', color: c.gain),
                (label: '${losses.round()} losses', value: grossLosses.toDouble(),
                  display: labMoney(-grossLosses), color: c.loss),
              ]),
              Text('Average per trade   ${labMoney(average)}', style: AppTypo.rowLabel(t)),
            ],
          ),
        ),
        LabSlider(
          title: 'Wins out of 100',
          value: _wins,
          min: 0,
          max: 100,
          format: (value) => '${value.round()}',
          onChanged: (value) => setState(() => _wins = value),
        ),
        LabSlider(
          title: 'Reward for each ₹1 of risk',
          value: _multiple,
          min: .5,
          max: 5,
          step: .1,
          format: (value) => '₹${value.toStringAsFixed(1)}',
          onChanged: (value) => setState(() => _multiple = value),
        ),
        Text(
          'Each win gains ${labMoney((_multiple * 100).round())} and each loss costs ₹100. '
          'At break-even, the total gains exactly cover the losses before fees.',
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
            Rect.fromCenter(center: center, width: column * .72, height: row * .8),
            const Radius.circular(2),
          ),
          paint..color = gain,
        );
      } else {
        canvas.drawCircle(center, math.min(column, row) * .3, paint..color = loss);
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
  double _opening = 84;

  void _setOpening(double value) {
    if ((_opening <= 90) != (value <= 90) && !MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.selectionClick();
    }
    setState(() => _opening = value);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final hit = _opening <= 90;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        LearnCanvas(
          child: LearnPlayback(
            key: ValueKey(_opening),
            builder: (context, progress) {
              final opened = progress >= .75;
              final filled = opened && hit;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    progress < .5 ? 'Day one · Entry ₹100'
                        : !opened ? 'Market closed at ₹96'
                        : filled ? 'Stop triggered · Fill ${labMoney(_opening)}'
                        : 'Opened above the stop',
                    style: AppTypo.rowLabel(t),
                  ),
                  _PricePlot(
                    values: [100, 98, 96, _opening],
                    progress: progress,
                    gap: true,
                    description: 'Entry ₹100. Stop at the dashed line, ₹90. '
                        'The market closes at ₹96. '
                        '${opened ? 'It reopens at ${labMoney(_opening)}.' : 'The next session has yet to open.'}',
                  ),
                  Text('Square · ₹90 trigger   /   Circle · next open', style: AppTypo.meta(t)),
                  Text(
                    opened
                        ? '₹96 close → ${labMoney(_opening)} open'
                        : 'Entry ₹100 → ₹96 close',
                    style: AppTypo.rowLabel(t),
                  ),
                ],
              );
            },
          ),
        ),
        LabSlider(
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
              ('Gap down', 84.0), ('At the stop', 90.0), ('Calm open', 96.0),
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
              ? 'The planned loss was ₹10. With a fill at ${labMoney(_opening)}, '
                  'the loss is ${labMoney(100 - _opening)} per share. '
                  'The gap adds ${labMoney(90 - _opening)}.'
              : 'The first price of the second day is above ₹90. The sell stop stays inactive at the open.',
          style: AppTypo.reading(t),
        ),
        Text(
          'This example assumes a stop-market order and a match at the opening price. '
          'The actual fill depends on available orders after the trigger.',
          style: AppTypo.body(t),
        ),
      ],
    );
  }
}

enum _PathKind {
  stop('Stop', [100, 103, 98, 95, 90]),
  exit('Target', [100, 96, 104, 112, 120]),
  neither('Neither', [100, 106, 97, 110, 103]);

  const _PathKind(this.label, this.prices);
  final String label;
  final List<double> prices;
}

class _PricePathLab extends StatelessWidget {
  const _PricePathLab();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return LearnCanvas(
      caption: 'All three start at ₹100. The solid line marks the ₹120 target, '
          'the dashed line the ₹90 stop. Each chart shows the same five moments.',
      child: LearnPlayback(
        builder: (context, progress) {
          final step = (4 * progress).floor();
          Widget path(_PathKind kind) {
            final fraction = Curves.easeInOut.transform(progress * 4 - step);
            final price = step == 4 ? kind.prices.last
                : kind.prices[step] + (kind.prices[step + 1] - kind.prices[step]) * fraction;
            final result = step < 4
                ? labMoney(price)
                : switch (kind) {
                    _PathKind.stop => '−10%',
                    _PathKind.exit => '+20%',
                    _PathKind.neither => 'Open',
                  };
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(kind.label, style: AppTypo.bodyStrong(t)),
                _PricePlot(
                  values: kind.prices,
                  progress: (step + fraction) / 4,
                  description: '${kind.label} path, moment ${step + 1}. Price ${labMoney(price)}.',
                ),
                Figure(result, fontWeight: FontWeight.w700),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text('Moment ${step + 1} of 5', style: AppTypo.meta(t)),
              LayoutBuilder(
                builder: (context, constraints) {
                  final paths = [for (final kind in _PathKind.values) path(kind)];
                  final width = singleLineTextWidth(context, 'Neither', AppTypo.rowLabel(t));
                  if (constraints.maxWidth < 3 * width + 30) {
                    return Column(spacing: 12, children: paths);
                  }
                  return Row(
                    spacing: 12,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final chart in paths) Expanded(child: chart)],
                  );
                },
              ),
              if (step == 4)
                Text(
                  'The first path ends at ₹90, the second at ₹120. The last ends at '
                  '₹103 without touching either boundary, so it has no closed result.',
                  style: AppTypo.reading(t),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PricePlot extends StatelessWidget {
  const _PricePlot({
    required this.values,
    required this.description,
    required this.progress,
    this.gap = false,
  });

  final List<double> values;
  final String description;
  final double progress;
  final bool gap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Semantics(
      label: description,
      image: true,
      child: RepaintBoundary(
        child: SizedBox(
          height: gap ? 170 : 128,
          width: double.infinity,
          child: CustomPaint(
            painter: _PricePainter(values, progress, gap, c.ink, c.loss, c.gain),
          ),
        ),
      ),
    );
  }
}

class _PricePainter extends CustomPainter {
  const _PricePainter(this.values, this.progress, this.gap, this.ink, this.loss, this.gain);

  final List<double> values;
  final double progress;
  final bool gap;
  final Color ink;
  final Color loss;
  final Color gain;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 8.0;
    final low = gap ? 70.0 : 90.0;
    final high = gap ? 105.0 : 120.0;
    final width = math.max(0.0, size.width - 2 * inset);
    final height = math.max(0.0, size.height - 2 * inset);
    double y(double price) => inset + (high - price) / (high - low) * height;
    Offset point(int i) {
      final fraction = gap ? (i == 3 ? .92 : i * .23) : i / (values.length - 1);
      return Offset(inset + fraction * width, y(values[i]));
    }

    final threshold = Paint()..strokeWidth = 1.5;
    threshold.color = loss;
    for (var x = inset; x < inset + width; x += 8) {
      canvas.drawLine(Offset(x, y(90)), Offset(math.min(x + 4, inset + width), y(90)), threshold);
    }
    if (!gap) {
      canvas.drawLine(Offset(inset, y(120)), Offset(inset + width, y(120)), threshold..color = gain);
    }
    final brush = Paint()
      ..color = ink
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final end = gap ? 2 : values.length - 1;
    final cursor = progress * 4;
    canvas.drawCircle(point(0), 3, brush);
    for (var i = 1; i <= end && cursor > i - 1; i++) {
      final current = Offset.lerp(
        point(i - 1),
        point(i),
        (cursor - i + 1).clamp(0.0, 1.0),
      )!;
      canvas.drawLine(point(i - 1), current, brush);
      canvas.drawCircle(current, 3, brush);
    }
    if (gap) {
      final stop = Offset(inset + width * .64, y(90));
      canvas.drawRect(Rect.fromCenter(center: stop, width: 8, height: 8), brush..color = loss);
      if (progress >= .75) {
        final opened = point(3);
        canvas.drawCircle(opened, 5, brush..color = ink);
        if (values.last <= 90) {
          canvas.drawCircle(opened, 7, brush
            ..style = PaintingStyle.stroke
            ..color = loss);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PricePainter old) =>
      old.values != values || old.progress != progress || old.gap != gap ||
      old.ink != ink || old.loss != loss || old.gain != gain;
}

/// A field on a fictional Investee card. Reading an explanation is optional.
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
  final IconData icon;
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
                    Icon(icon, size: 16, color: color),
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
  const _CardTour({required this.fields, required this.card});

  final Map<T, _Callout> fields;
  final Widget Function(Widget Function(T, Widget)) card;

  @override
  State<_CardTour<T>> createState() => _CardTourState<T>();
}

class _CardTourState<T extends Enum> extends State<_CardTour<T>> {
  int _index = 0;
  final _caption = GlobalKey();

  void _select(int index) {
    setState(() => _index = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final caption = _caption.currentContext;
      final box = caption?.findRenderObject();
      if (caption == null || box == null || !box.attached) return;
      Scrollable.maybeOf(caption, axis: Axis.vertical)?.position.ensureVisible(
        box,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(caption)
            ? Duration.zero : const Duration(milliseconds: 220),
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
          color: active ? c.forest.withValues(alpha: .09) : Colors.transparent,
          borderRadius: radius,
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
                      duration: motion ? const Duration(milliseconds: 450) : Duration.zero,
                      curve: Curves.easeOutBack,
                      builder: (context, scale, badge) =>
                          Transform.scale(scale: scale, child: badge),
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                          color: active ? c.forest : c.sage,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        child: Text('${index + 1}',
                            style: c.meta.copyWith(color: active ? c.paper : c.forest)),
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
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(child: Text('${_index + 1} of ${fields.length}',
                      style: c.meta, textAlign: TextAlign.center)),
                  IconButton(
                    tooltip: 'Next field',
                    onPressed: _index + 1 == fields.length
                        ? null : () => _select(_index + 1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Semantics(liveRegion: true, child: Text(field.label, style: c.label)),
              Text(field.explanation, style: c.reading),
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
      Text('Tap a number on this fictional recommendation to explore that field.',
          style: AppTypo.body(context.tokens)),
      _CardTour<RecommendationField>(
        fields: const {
          RecommendationField.identity: (
            label: 'DEMO · Active',
            explanation: 'DEMO is the symbol for a fictional company. Active means the '
                'idea is still open in the research record. A later update can change its status.',
          ),
          RecommendationField.entry: (
            label: 'Entry · ₹100',
            explanation: 'The entry is the starting level used to measure both percentages.',
          ),
          RecommendationField.stop: (
            label: 'Stop · ₹90',
            explanation: 'The stop is ₹10 below entry. This is the planned downside. '
                'An order might fill at a lower price.',
          ),
          RecommendationField.exit: (
            label: 'Exit · ₹120',
            explanation: 'The target is ₹20 above entry. The 20% measures the distance '
                'between them. It says nothing about the chances of reaching the target.',
          ),
          RecommendationField.rationale: (
            label: 'Why the analyst published the idea',
            explanation: 'A rationale describes the evidence and assumptions behind the idea. '
                'Here, a fall in repeat orders would weaken the argument. '
                'When reading a dated report, check for updates since it was published.',
          ),
          RecommendationField.gauge: (
            label: 'Risk and reward · 1 to 2',
            explanation: 'The stop is ₹10 from entry and the exit is ₹20 away. '
                'The needle is one third of the way from stop to exit. '
                'It compares distances and cannot predict which level will be reached.',
          ),
        },
        card: (mark) => RecommendationCard(
          signal: const Signal(
            symbol: 'DEMO', entry: 100, stop: 90, exitPrice: 120,
            rationale: 'Repeat orders grew. The idea depends on customers returning.',
          ),
          current: true,
          claimDraw: () => false,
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
      Text('Compare two fictional outcomes. Tap a number to see how to read it.',
          style: AppTypo.reading(context.tokens)),
      const _ReportExample(target: true),
      const _ReportExample(target: false),
    ],
  );
}

class _ReportExample extends StatelessWidget {
  const _ReportExample({required this.target});

  final bool target;

  @override
  Widget build(BuildContext context) {
    final symbol = target ? 'DEMO' : 'SAMPLE';
    final close = target ? '₹120' : '₹90';
    final change = target ? '+20%' : '−10%';
    final result = target ? '+₹20' : '−₹10';
    final date = target ? '12 Jun' : '11 Jun';
    final stock = WeeklyReportStock(
      symbol: symbol, profitPct: target ? 20 : -10,
      outcome: target ? 'target' : 'stop_loss',
      entryPrice: 100, exitPrice: target ? 120 : 90,
      pnlAmount: target ? 20 : -10,
      dateOfRecommendation: DateTime(2026, 6, 9),
      exitDate: DateTime(2026, 6, target ? 12 : 11),
    );
    return _CardTour<ReportField>(
      fields: {
        ReportField.identity: (
          label: '$symbol · ₹100 to $close',
          explanation: '$symbol identifies this fictional share. An options label such as '
              'BUY SEP 3850 CE also describes the action, expiry month, strike and type.',
        ),
        ReportField.returns: (
          label: '$change · $result per share',
          explanation: 'Subtracting the ₹100 entry from $close gives $result per share before charges. '
              'Divide that change by entry and multiply by 100 to get $change.',
        ),
        ReportField.entry: (
          label: 'Entry · 9 Jun',
          explanation: 'The entry date and starting price of ₹100 anchor the comparison.',
        ),
        ReportField.outcome: (
          label: target ? 'Target hit' : 'Stop-loss hit',
          explanation: target
              ? 'The price reached the target. The report records the outcome at ₹120.'
              : 'The stop was reached. The report records a loss at ₹90.',
        ),
        ReportField.exit: (
          label: 'Exit · $date',
          explanation: 'The report closes this idea at $close, ${target ? 3 : 2} calendar days '
              'after 9 Jun. A personal trade could have a different fill or holding period.',
        ),
      },
      card: (mark) => WeeklyResultCard(
        stock: stock,
        report: WeeklyReport(
          id: 'example', weekStart: DateTime(2026, 6, 8),
          weekEnd: DateTime(2026, 6, 12), stocks: [stock],
        ),
        marker: mark,
      ),
    );
  }
}
