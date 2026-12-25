import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_charts.dart' show ChartDrawOn;
import '../widgets/ayre_components.dart';
import 'lab_memory.dart';
import 'learn_design.dart';
import 'risk_graphics.dart';
import 'story_choice.dart';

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
          'The buyer pays for a right. A seller who opens a position takes '
          'on an obligation instead.',
    ),
    (
      part: 'ABC',
      title: 'Underlying',
      text: 'This option follows the price of a made-up share called ABC.',
    ),
    (
      part: 'SEP',
      title: 'Expiry',
      text:
          'This contract ends in September. The full contract tells you the '
          'exact date and year.',
    ),
    (
      part: '100',
      title: 'Strike',
      text:
          '₹100 is the price written into the contract. The fee you pay for '
          'the option is a separate amount, called the premium.',
    ),
    (
      part: 'CE',
      title: 'Option type',
      text: 'European-style options can be exercised only at expiry.',
    ),
  ];

  late int _part = LabMemory.read(context, 'part', 0).clamp(0, 4);
  late bool _put = LabMemory.read(context, 'put', false);

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final t = context.tokens;
    final selected = _parts[_part];
    final right = _put ? 'PE means Put European.' : 'CE means Call European.';
    final inks = [
      colors.forest,
      colors.ink,
      colors.muted,
      colors.ink,
      colors.gold,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s13,
      children: [
        Text('Tap a word on the contract.', style: colors.meta),
        ClipPath(
          clipper: const _TicketClipper(),
          child: ColoredBox(
            color: colors.sunken,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text('ABC · Option ticket', style: colors.meta),
                      AyreText('₹6 per unit', style: colors.label),
                    ],
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 4,
                    runSpacing: 6,
                    children: [
                      for (final (index, item) in _parts.indexed)
                        _LabelSegment(
                          text: index == 4 && _put ? 'PE' : item.part,
                          description: item.title,
                          ink: inks[index],
                          selected: _part == index,
                          onTap: () {
                            setState(() => _part = index);
                            LabMemory.save(context, 'part', index);
                          },
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < 21; i++)
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            height: 1,
                            color: colors.line,
                          ),
                        ),
                    ],
                  ),
                  AyreText(
                    _put ? 'Right to sell at ₹100' : 'Right to buy at ₹100',
                    style: colors.label,
                  ),
                ],
              ),
            ),
          ),
        ),
        Wrap(
          spacing: AppSpace.xs,
          runSpacing: 6,
          children: [
            for (final put in [false, true])
              StoryChoice(
                label: put ? 'PE · Put' : 'CE · Call',
                selected: _put == put,
                onTap: () {
                  setState(() {
                    _put = put;
                    _part = 4;
                  });
                  LabMemory.save(context, 'part', 4);
                  LabMemory.save(context, 'put', put);
                },
              ),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              AyreText(selected.title, style: AppTypo.cardTitle(t)),
              AyreText(
                _part == 4 ? '$right ${selected.text}' : selected.text,
                style: colors.reading,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper();
  @override
  Path getClip(Size size) {
    final ticket = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      );
    final notches = Path();
    for (final x in [0.0, size.width]) {
      notches.addOval(
        Rect.fromCircle(center: Offset(x, size.height * .5), radius: 9),
      );
    }
    return Path.combine(PathOperation.difference, ticket, notches);
  }

  @override
  bool shouldReclip(_TicketClipper oldClipper) => false;
}

class _LabelSegment extends StatelessWidget {
  const _LabelSegment({
    required this.text,
    required this.description,
    required this.ink,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final String description;
  final Color ink;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$text, $description',
    selected: selected,
    button: true,
    onTap: onTap,
    excludeSemantics: true,
    child: Material(
      color: selected
          ? context.tokens.accent
          : context.tokens.isDark
          ? context.tokens.optionTrack
          : context.tokens.surface,
      borderRadius: AppShape.field,
      child: InkWell(
        borderRadius: AppShape.field,
        focusColor: (selected ? context.tokens.onAccent : context.tokens.focusRing)
            .withValues(alpha: .15),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppSpace.minTarget,
            minWidth: AppSpace.minTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
          child: AyreText(
            text,
            textAlign: TextAlign.center,
            style: AppTypo.num(
              fontSize: 21,
              color: selected ? context.tokens.onAccent : ink,
            ),
          ),
        ),
      ),
    ),
  );
}

enum _OptionType {
  call('Call buyer'),
  put('Put buyer');

  const _OptionType(this.label);

  final String label;
}

// Illustrative smoothing of intrinsic value, with a known gap at the strike.
// At zero time value the result is exactly max(distance, 0) for both rights.
double _illustrativeValue(double distance, double timeAtStrike) =>
    (distance +
        math.sqrt(distance * distance + 4 * timeAtStrike * timeAtStrike)) /
    2;

class _OptionPayoffLab extends StatefulWidget {
  const _OptionPayoffLab();

  @override
  State<_OptionPayoffLab> createState() => _OptionPayoffLabState();
}

class _OptionPayoffLabState extends State<_OptionPayoffLab> {
  // This range contains every possible strike ± premium in the controls.
  static const _low = 50.0;
  static const _high = 150.0;
  late _OptionType _type =
      _OptionType.values[LabMemory.read(context, 'type', 0).clamp(0, 1)];
  late double _strike = LabMemory.read(
    context,
    'strike',
    100.0,
  ).clamp(80.0, 120.0);
  late double _premium = LabMemory.read(
    context,
    'premium',
    6.0,
  ).clamp(1.0, 25.0);
  late double _expiryPrice = LabMemory.read(
    context,
    'price',
    104.0,
  ).clamp(_low, _high);

  void _price(double value) {
    setState(() => _expiryPrice = value);
    LabMemory.save(context, 'price', value);
  }

  double _pnl(double price) {
    final distance = _type == _OptionType.call
        ? price - _strike
        : _strike - price;
    return math.max(0.0, distance) - _premium;
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final t = context.tokens;
    final result = _pnl(_expiryPrice);
    final breakEven = _type == _OptionType.call
        ? _strike + _premium
        : _strike - _premium;
    final prices = List.generate(
      (_high - _low).round() + 1,
      (index) => _pnl(_low + index),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.sm,
      children: [
        RiskResult(
          'Result per unit at expiry',
          signedLabMoney(result),
          roll: false,
        ),
        ChartDrawOn(
          key: ValueKey(_type),
          builder: (_, progress) => RiskPlot(
            series: [
              RiskSeries(
                prices,
                colors.forest,
                '${_type.label} at ${labMoney(_expiryPrice)} · ${signedLabMoney(result)}',
              ),
            ],
            description:
                'The horizontal line marks zero. The break-even price is '
                '${labMoney(breakEven)}. The most a buyer can lose on the '
                'option, before costs, is ${labMoney(_premium)}.',
            axis: 'Underlying price · ${labMoney(_low)} to ${labMoney(_high)}',
            format: signedLabMoney,
            square: Offset(_strike - _low, -_premium),
            diamond: Offset(breakEven - _low, 0),
            highlightLoss: true,
            entrance: progress,
            cursor: (_expiryPrice - _low) / (_high - _low),
            pointLabel: (index) =>
                'Underlying price ${labMoney(_low + index)}. Result per unit',
            onSelect: (fraction) =>
                _price((_low + fraction * (_high - _low)).roundToDouble()),
          ),
        ),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.xxs,
          children: [
            AyreText('■ Strike ${labMoney(_strike)}', style: AppTypo.body(t)),
            AyreText(
              '◆ Break-even ${labMoney(breakEven)}',
              style: AppTypo.body(t),
            ),
          ],
        ),
        Text(
          'Anything above zero is profit. The striped area below zero is a loss.',
          style: colors.meta,
        ),
        Wrap(
          spacing: AppSpace.xs,
          children: [
            for (final type in _OptionType.values)
              AyreFilterChip(
                selected: type == _type,
                label: type.label,
                onTap: () {
                  setState(() => _type = type);
                  LabMemory.save(context, 'type', type.index);
                },
              ),
          ],
        ),
        AyreSlider(
          title: 'Underlying price at expiry',
          value: _expiryPrice,
          min: _low,
          max: _high,
          format: labMoney,
          onChanged: _price,
        ),
        AyreText(
          'The option is worth ${labMoney(result + _premium)} at expiry. '
          "Take off the ${labMoney(_premium)} premium you paid, and you’re "
          'left with ${labMoney(result)} per unit, before fees and taxes.',
          style: colors.reading,
        ),
        RiskControls(
          label: 'Change premium and strike',
          children: [
            AyreSlider(
              title: 'Premium paid per unit',
              value: _premium,
              min: 1,
              max: 25,
              format: labMoney,
              onChanged: (value) {
                setState(() => _premium = value);
                LabMemory.save(context, 'premium', value);
              },
            ),
            AyreSlider(
              title: 'Strike',
              value: _strike,
              min: 80,
              max: 120,
              format: labMoney,
              onChanged: (value) {
                setState(() => _strike = value);
                LabMemory.save(context, 'strike', value);
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _TimeDecayLab extends StatelessWidget {
  const _TimeDecayLab();

  static final _curve = List.generate(
    31,
    (elapsed) => 20 * math.sqrt((30 - elapsed) / 30),
  );

  // A stylised rounded call value. Its extra value is largest at the
  // strike and vanishes at expiry for every underlying price.
  static final _expiry = List.generate(81, (i) => math.max(0.0, i - 40.0));

  List<double> _valueCurve(double timeValue) => List.generate(81, (i) {
    final distance = i - 40.0;
    return _illustrativeValue(distance, timeValue);
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.sm,
    children: [
      LearnPlayback(
        autoPlay: true,
        duration: const Duration(seconds: 8),
        steps: 30,
        builder: (context, t) {
          final elapsed = (30 * t).round();
          final left = 30 - elapsed;
          final timeLabel = left == 0
              ? 'At expiry'
              : (left == 1 ? '1 day left' : '$left days left');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.xs,
            children: [
              RiskResult(
                '$timeLabel · Time value per unit',
                labMoney(_curve[elapsed], decimals: 2),
                roll: false,
              ),
              ClipRRect(
                borderRadius: AppShape.field,
                child: ColoredBox(
                  color: LearnColors.of(context).line,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: _curve[elapsed] / 20,
                      child: ColoredBox(
                        color: LearnColors.of(context).gold,
                        child: const SizedBox(height: 14),
                      ),
                    ),
                  ),
                ),
              ),
              RiskPlot(
                series: [
                  RiskSeries(
                    _curve,
                    LearnColors.of(context).forest,
                    'Time value falls from ₹20 to zero over 30 days.',
                  ),
                ],
                description:
                    'The curve drops more steeply as expiry gets closer. '
                    "On the day you’ve picked, there is "
                    '${labMoney(_curve[elapsed], decimals: 2)} of time value per unit.',
                axis: '30 days left → Expiry',
                format: labMoney,
                cursor: elapsed / 30,
              ),
              LearnDisclosure(
                title: 'Why the share price matters',
                subtitle: 'Compare a call today and at expiry',
                child: RiskPlot(
                  series: [
                    RiskSeries(
                      _valueCurve(_curve[elapsed]),
                      LearnColors.of(context).forest,
                      '$timeLabel · ${labMoney(_curve[elapsed], decimals: 2)} per unit at ₹100',
                    ),
                    RiskSeries(
                      _expiry,
                      LearnColors.of(context).gold,
                      'At expiry · ₹0 per unit at the ₹100 strike',
                      dashed: true,
                    ),
                  ],
                  description: left == 0
                      ? 'The two curves now sit on top of each other at every price.'
                      : 'The solid curve sits above the dashed line, which '
                            'shows what the call is worth at expiry. At ₹100, '
                            'the gap between them is '
                            '${labMoney(_curve[elapsed], decimals: 2)}.',
                  axis: 'Share price · ₹60 to ₹140',
                  cursor: .5,
                  format: labMoney,
                ),
              ),
            ],
          );
        },
      ),
      AyreText(
        'In this example, the share stays at the ₹100 strike the whole time. '
        'All ₹20 of the premium is time value, which is the extra amount '
        'people pay for the time left until expiry. The bar shrinks faster '
        'as expiry gets closer.',
        style: LearnColors.of(context).reading,
      ),
    ],
  );
}

class _LeverageLab extends StatefulWidget {
  const _LeverageLab();

  @override
  State<_LeverageLab> createState() => _LeverageLabState();
}

class _LeverageLabState extends State<_LeverageLab> {
  late double _lots = LabMemory.read(context, 'lots', 1.0).clamp(1.0, 5.0);
  late double _lotSize = LabMemory.read(
    context,
    'lotSize',
    50.0,
  ).clamp(5.0, 100.0);
  late double _marginPercent = LabMemory.read(
    context,
    'marginPercent',
    20.0,
  ).clamp(10.0, 100.0);
  late int _move = LabMemory.read(context, 'move', 0).clamp(-1, 1);
  int _pulse = 0;

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final units = _lots.round() * _lotSize.round();
    final notional = units * 100.0;
    final margin = notional * _marginPercent / 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s13,
      children: [
        RiskResult(
          'Futures buyer · $units units at ₹100',
          labMoney(notional),
          roll: false,
        ),
        LearnBars(
          scale: notional,
          items: [
            (
              label: 'Notional exposure (the full value of what the contract controls)',
              value: notional,
              display: labMoney(notional),
              color: colors.forest,
            ),
            (
              label: 'Margin deposit (the money you put up to open it)',
              value: margin,
              display: labMoney(margin),
              color: colors.gold,
            ),
          ],
        ),
        AyreText('Move the price by ₹1', style: colors.label),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final shift in [-1, 1])
              StoryChoice(
                label: shift < 0 ? 'Down ₹1' : 'Up ₹1',
                selected: shift == _move,
                onTap: () {
                  setState(() {
                    _move = shift;
                    _pulse++;
                  });
                  LabMemory.save(context, 'move', shift);
                },
              ),
          ],
        ),
        if (_move != 0)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              RepaintBoundary(
                child: SizedBox(
                  height: 56,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(_pulse),
                    duration: MediaQuery.disableAnimationsOf(context) || _pulse == 0
                        ? Duration.zero
                        : AppMotion.chartDraw,
                    tween: Tween(begin: 0, end: 1),
                    builder: (_, t, _) => CustomPaint(
                      painter: _Ripple(
                        t,
                        _move > 0 ? colors.gain : colors.loss,
                        units,
                      ),
                    ),
                  ),
                ),
              ),
              Semantics(
                liveRegion: true,
                child: AyreText(
                  '${_move < 0 ? 'Loss' : 'Gain'} ${signedLabMoney(_move * units)} · '
                  '${signedLabMoney(_move)} per unit × $units units · '
                  '${(units / margin * 100).toStringAsFixed(1)}% of your margin',
                  style: colors.label,
                ),
              ),
            ],
          ),
        AyreSlider(
          title: 'Sample margin rate',
          value: _marginPercent,
          min: 10,
          max: 100,
          step: 5,
          format: (value) => '${value.round()}%',
          onChanged: (value) {
            setState(() => _marginPercent = value);
            LabMemory.save(context, 'marginPercent', value);
          },
        ),
        AyreText(
          'Every unit moves by the same ₹1, so a small price change adds up '
          'across all the units. A big loss can be larger than the deposit '
          'you put up.',
          style: colors.reading,
        ),
        RiskControls(
          label: 'Change the sample contract',
          children: [
            AyreSlider(
              title: 'Number of lots',
              value: _lots,
              min: 1,
              max: 5,
              format: (value) => '${value.round()}',
              onChanged: (value) {
                setState(() => _lots = value);
                LabMemory.save(context, 'lots', value);
              },
            ),
            AyreSlider(
              title: 'Units per lot',
              value: _lotSize,
              min: 5,
              max: 100,
              step: 5,
              format: (value) => '${value.round()}',
              onChanged: (value) {
                setState(() => _lotSize = value);
                LabMemory.save(context, 'lotSize', value);
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _Ripple extends CustomPainter {
  const _Ripple(this.progress, this.ink, this.quantity);
  final double progress;
  final Color ink;
  final int quantity;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = math.max(1, (size.width / 8).floor());
    final rows = (quantity / columns).ceil();
    final dx = size.width / columns;
    final dy = size.height / rows;
    final radius = math.min(4.0, math.min(dx, dy) * .36);
    final pen = Paint();
    for (var i = 0; i < quantity; i++) {
      final point = Offset((i % columns + .5) * dx, (i ~/ columns + .5) * dy);
      final t = ((progress - .62 * i / quantity) / .38).clamp(0.0, 1.0);
      canvas.drawCircle(
        point,
        radius * (.5 + .5 * t + .44 * math.sin(t * math.pi)),
        pen..color = ink.withValues(alpha: .17 + .83 * t),
      );
    }
  }

  @override
  bool shouldRepaint(_Ripple old) =>
      old.progress != progress || old.ink != ink || old.quantity != quantity;
}
