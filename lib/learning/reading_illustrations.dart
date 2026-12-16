import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_icons.dart';
import 'lab_memory.dart';
import 'learn_design.dart';
import 'risk_graphics.dart';
import 'story_choice.dart';

/// Each key is the same stable topic suffix used by the bundled catalogue.
Widget? readingIllustration(String key) => switch (key) {
  'exit_updates' => const _Timeline(
    heading: 'One recommendation, two dates',
    steps: [
      (
        AyreGlyph.document,
        '3 June · Active',
        'The recommendation lists an entry price of ₹100. Sales could rise if new stores open on time.',
      ),
      (
        AyreGlyph.history,
        '10 June · New information',
        'The company delays the openings by six months.',
      ),
      (
        AyreGlyph.document,
        '10 June · Exit update',
        'The analyst closes the recommendation at ₹110. Your broker has no sell order from you. You still own the share.',
      ),
    ],
  ),
  'rationale' => const _AnnotatedText(
    title: 'A research note, line by line',
    instruction: 'Open each sentence to see its role in the argument.',
    lines: [
      (
        '“The bakery could sell more bread this quarter.”',
        'Claim',
        'Sales growth is the idea being proposed.',
      ),
      (
        '“Last month it signed two new cafés as customers.”',
        'Evidence',
        'The signings are a detail to check against the company’s announcement.',
      ),
      (
        '“Both cafés expect to begin ordering this month.”',
        'Assumption',
        'The sales estimate depends on when orders actually start.',
      ),
      (
        '“If both openings slip to next quarter, the extra sales will have to wait.”',
        'What could weaken the claim',
        'A delay would remove the reason to expect those sales this quarter.',
      ),
    ],
  ),
  'potential_return' => const _DistanceAndChance(),
  'corporate_actions' => const _ShareChanges(0),
  'bonus_issue' => const _ShareChanges(1),
  'dividend' => const _ShareChanges(2),
  'news_gaps' => const _Timeline(
    heading: 'What happens overnight?',
    steps: [
      (
        AyreGlyph.sun,
        'At the close · ₹100',
        'The last trade of the session is at ₹100.',
      ),
      (
        AyreGlyph.moon,
        'After hours · New results',
        'An unexpected rise in costs changes what some buyers are willing to pay.',
      ),
      (
        AyreGlyph.sun,
        'Next open · ₹94',
        'The first trade is ₹6 below the close. In this example no one traded '
            'at any of the prices in between.',
      ),
    ],
  ),
  'holding_styles' => const _HoldingPeriods(),
  'indices' => const _Basket(),
  'market_cap' => const _MarketCap(),
  'sectors' => const _MarketMap(),
  'call_put' => const _Contract(option: true),
  'mark_to_market' => const _DailyChange(),
  'sebi_behaviour' => const _ResearchFigures(continuous: true),
  'futures_options' => const _Contract(),
  'sebi_derivatives' => const _ResearchFigures(),
  'averaging_down' => const _AverageCost(),
  'losing_streak' => const _SameSequence(),
  'scams' => const _AnnotatedText(
    title: 'A forwarded message',
    instruction: 'Tap each line to reveal a warning sign.',
    lines: [
      (
        '“All my followers earned 20% last month.”',
        'Missing information',
        'A screenshot may show only winners, omit charges or have been edited.',
      ),
      (
        '“Deposit ₹2,000. Your ₹500 daily profit is guaranteed.”',
        'Promise of certainty',
        'The sender cannot control market returns.',
      ),
      (
        '“Only five minutes left to join.”',
        'Time pressure',
        'A deadline leaves less time to check the claim independently.',
      ),
      (
        '“Send the fee to my personal account.”',
        'Payment details',
        'A genuine firm’s name can be copied. Check the payee using contact '
            'details from the official register.',
      ),
    ],
  ),
  'verify_registration' => const _AnnotatedText(
    title: 'Message from “Lotus Research”',
    instruction:
        'Spot the mismatch. The fictional register lists Lotus Research, research analyst, reference 001, with contact ending 84.',
    lines: [
      (
        '“Lotus Research · 001”',
        'A matching name can be copied',
        'Look up the legal name and number in the official directory. The message alone cannot prove who sent it.',
      ),
      (
        '“I’ll create a plan just for you.”',
        'The service differs',
        'This entry is for research. Personal investment advice is a different service.',
      ),
      (
        '“Call the number ending 98 to pay ₹2,000.”',
        'The phone number differs',
        'The register shows 84. Check the request through independently listed contact details.',
      ),
    ],
  ),
  'complaints' => const _Timeline(
    heading: 'Where to take a concern',
    steps: [
      (
        AyreGlyph.mail,
        'Start with the provider',
        'A ₹250 fee appears twice. Tell the provider what happened and keep the receipt, statement and complaint number.',
      ),
      (
        AyreGlyph.report,
        'SCORES · Complaints',
        'If an eligible securities complaint remains unresolved, use SEBI’s '
            'complaint portal to submit it and track replies.',
      ),
      (
        AyreGlyph.mail,
        'SmartODR · Disputes',
        'For an eligible dispute, review the online resolution process, '
            'including its conditions and possible fees.',
      ),
    ],
  ),
  'account_safety' => const _AnnotatedText(
    title: 'What would this request authorise?',
    instruction: 'Open a message to see the action behind it.',
    lines: [
      (
        '“Read me the code that just arrived.”',
        'One-time password',
        'The code may approve a login or transaction. Read the message about '
            'the action and keep the code private.',
      ),
      (
        '“Share your TPIN to update your profile.”',
        'Depository authorisation',
        'A TPIN can authorise a securities transfer. Keep it private and use '
            'the official depository flow for actions you initiate.',
      ),
      (
        '“Enter your UPI PIN to receive a refund.”',
        'Payment approval',
        'Receiving money does not require your UPI PIN. A request to approve '
            'a payment could send money out of your account.',
      ),
    ],
  ),
  'tax_basics' => const _TaxGuide(),
  _ => null,
};

class _Timeline extends StatefulWidget {
  const _Timeline({required this.heading, required this.steps});

  final String heading;
  final List<(AyreGlyph, String, String)> steps;

  @override
  State<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends State<_Timeline> {
  late int _selected = LabMemory.read(
    context,
    'event',
    0,
  ).clamp(0, widget.steps.length - 1);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final steps = widget.steps;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.heading, style: c.title(22)),
        const SizedBox(height: 6),
        Text('Tap a point on the timeline to see what changed.', style: c.meta),
        const SizedBox(height: 10),
        for (final (index, step) in steps.indexed)
          Stack(
            children: [
              if (index < steps.length - 1)
                PositionedDirectional(
                  start: 15,
                  top: 40,
                  bottom: 0,
                  child: Container(width: 2, color: c.line),
                ),
              Semantics(
                button: true,
                selected: index == _selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() => _selected = index);
                    LabMemory.save(context, 'event', index);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: duration,
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _selected ? c.forest : c.sage,
                          ),
                          child: AyreIcon(
                            step.$1,
                            size: 18,
                            color: index == _selected ? c.paper : c.forest,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(step.$2, style: c.label)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: AnimatedSwitcher(
            duration: duration,
            child: Text(
              steps[_selected].$3,
              key: ValueKey(_selected),
              style: c.reading,
            ),
          ),
        ),
      ],
    );
  }
}

class _AnnotatedText extends StatefulWidget {
  const _AnnotatedText({
    required this.title,
    required this.instruction,
    required this.lines,
  });
  final String title;
  final String instruction;
  final List<(String, String, String)> lines;
  @override
  State<_AnnotatedText> createState() => _AnnotatedTextState();
}

class _AnnotatedTextState extends State<_AnnotatedText> {
  late int _picked = LabMemory.read(
    context,
    'line',
    -1,
  ).clamp(-1, widget.lines.length - 1);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(widget.instruction, style: c.reading),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.paper,
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  children: [
                    AyreIcon(AyreGlyph.mail, color: c.muted),
                    const SizedBox(width: 10),
                    Expanded(child: Text(widget.title, style: c.label)),
                  ],
                ),
                Divider(color: c.line, height: 12),
                for (final (i, item) in widget.lines.indexed) ...[
                  Semantics(
                    button: true,
                    expanded: _picked == i,
                    child: Material(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      color: _picked == i
                          ? c.gold.withValues(alpha: .15)
                          : c.surface,
                      child: InkWell(
                        onTap: () {
                          setState(() => _picked = _picked == i ? -1 : i);
                          LabMemory.save(context, 'line', _picked);
                        },
                        child: Container(
                          alignment: AlignmentDirectional.centerStart,
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.$1,
                                  style: c.label.copyWith(fontSize: 15),
                                ),
                              ),
                              if (_picked == i)
                                AyreIcon(
                                  AyreGlyph.flag,
                                  size: 18,
                                  color: c.gold,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: reduced
                        ? Duration.zero
                        : const Duration(milliseconds: 210),
                    alignment: Alignment.topCenter,
                    child: _picked != i
                        ? const SizedBox.shrink()
                        : Semantics(
                            liveRegion: true,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(8, 2, 8, 10),
                              child: Column(
                                spacing: 4,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(item.$2, style: c.title(20)),
                                  Text(item.$3, style: c.reading),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DistanceAndChance extends StatefulWidget {
  const _DistanceAndChance();

  @override
  State<_DistanceAndChance> createState() => _DistanceAndChanceState();
}

class _DistanceAndChanceState extends State<_DistanceAndChance> {
  late double _exit = LabMemory.read(
    context,
    'exitPrice',
    120.0,
  ).clamp(100.0, 150.0);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final distance = (_exit - 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text('$distance% potential return', style: c.title(23)),
        ),
        const SizedBox(height: 12),
        LearnBars(
          scale: 150,
          items: [
            (
              label: 'Entry price',
              value: 100.0,
              display: '₹100',
              color: c.muted,
            ),
            (
              label: 'Planned exit price',
              value: _exit,
              display: labMoney(_exit),
              color: c.forest,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('₹$distance ÷ ₹100 = $distance%', style: c.label),
        const SizedBox(height: 14),
        AyreSlider(
          title: 'Move the exit price',
          min: 100,
          max: 150,
          value: _exit,
          onChanged: (value) {
            setState(() => _exit = value);
            LabMemory.save(context, 'exitPrice', value);
          },
        ),
        Text('How likely?', style: c.title(21)),
        const SizedBox(height: 8),
        Text(
          'The gap changes as you move the exit price. These two prices alone cannot tell you how likely that move is.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _ShareChanges extends StatefulWidget {
  const _ShareChanges(this.event);
  final int event;
  @override
  State<_ShareChanges> createState() => _ShareChangesState();
}

class _ShareChangesState extends State<_ShareChanges> {
  late bool _after = LabMemory.read(context, 'after', false);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final (event, offer, result, before, why) = const [
      (
        'Split',
        '1 × ₹200 = ₹200',
        '2 × ₹100 = ₹200',
        'You hold one share worth ₹200.',
        'Your share splits in two. Cutting the same pizza into smaller pieces leaves the total unchanged.',
      ),
      (
        'Bonus issue',
        '2 × ₹60 = ₹120',
        '4 × ₹30 = ₹120',
        'You hold two shares worth ₹60 each.',
        'One extra share for each you own. Four shares now divide the same total.',
      ),
      (
        'Dividend',
        '10 × ₹30 = ₹300',
        '10 × ₹27 + ₹30 cash = ₹300',
        'You hold ten shares worth ₹30 each.',
        'Each share pays ₹3 in cash. The gold slice shows ₹30 leaving the company.',
      ),
    ][widget.event];
    final caption = _after ? result : offer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Semantics(liveRegion: true, child: Text(caption, style: c.title(23))),
        RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.chartDraw,
            tween: Tween(begin: 0, end: _after ? 1 : 0),
            curve: Curves.easeInOut,
            builder: (_, t, _) => SizedBox(
              height: 154,
              child: CustomPaint(painter: _Pizza(c, t, widget.event)),
            ),
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final after in [false, true])
              StoryChoice(
                label: after ? event : 'Before',
                selected: _after == after,
                onTap: () {
                  setState(() => _after = after);
                  LabMemory.save(context, 'after', after);
                },
              ),
          ],
        ),
        Text(_after ? why : before, style: c.reading),
        Text(
          'This assumes only the adjustment. Market prices can still move and taxes may apply.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _Pizza extends CustomPainter {
  const _Pizza(this.c, this.t, this.event);
  final LearnColors c;
  final double t;
  final int event;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = math.min(size.width, size.height) / 2 - 10;
    if (r <= 0) return;
    final pen = Paint();
    final cash = event == 2 ? math.pi * t / 5 : 0.0;
    final circle = Rect.fromCircle(center: center, radius: r);
    const top = -math.pi / 2;
    canvas.drawArc(
      circle,
      top + cash,
      2 * math.pi - cash,
      true,
      pen..color = c.forest,
    );
    if (cash > 0) {
      canvas.drawArc(
        circle.shift(Offset(2 * t, -8 * t)),
        top,
        cash,
        true,
        pen..color = c.gold,
      );
    }
    for (var i = 0; i < 18; i++) {
      final theta = i * math.pi / 9;
      final direction = Offset(math.cos(theta), math.sin(theta));
      final inCash =
          event == 2 && theta >= 1.5 * math.pi && theta < 1.5 * math.pi + cash;
      if (inCash) continue;
      final dot = center + direction * (r * (i % 2 == 0 ? .45 : .76));
      canvas.drawCircle(
        dot,
        r * .072,
        pen..color = c.paper.withValues(alpha: .68),
      );
    }
    pen
      ..strokeWidth = 3
      ..color = c.paper;
    void cut(double angle, [double length = 1]) {
      canvas.drawLine(
        center,
        center + Offset(math.cos(angle), math.sin(angle)) * (r * length),
        pen,
      );
    }

    switch (event) {
      case 0:
        cut(top, t);
        cut(top + math.pi, t);
      case 1:
        cut(top);
        cut(top + math.pi);
        cut(0, t);
        cut(math.pi, t);
      case 2:
        for (var i = 0; i < 10; i++) {
          cut(top + cash + i * (2 * math.pi - cash) / 10);
        }
    }
  }

  @override
  bool shouldRepaint(_Pizza old) =>
      old.t != t || old.event != event || old.c.dark != c.dark;
}

class _HoldingPeriods extends StatefulWidget {
  const _HoldingPeriods();
  @override
  State<_HoldingPeriods> createState() => _HoldingPeriodsState();
}

class _HoldingPeriodsState extends State<_HoldingPeriods> {
  late int _period = LabMemory.read(context, 'period', 0).clamp(0, 2);
  static const _length = [1, 5, 30];
  static const _labels = ['Intraday', 'Swing', 'Positional'];
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          _period == 0
              ? 'Within one day'
              : '${_length[_period]} trading sessions',
          style: c.title(22),
        ),
        Row(
          children: [
            for (var i = 0; i < 30; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  height: i % 5 == 0 ? 38 : 26,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: i < _length[_period] ? c.forest : c.line,
                  ),
                ),
              ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            for (final day in [1, 15, 30]) Text('Day $day', style: c.meta),
          ],
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (i, label) in _labels.indexed)
              StoryChoice(
                label: label,
                selected: i == _period,
                onTap: () {
                  setState(() => _period = i);
                  LabMemory.save(context, 'period', i);
                },
              ),
          ],
        ),
        Text(
          _period == 0
              ? 'The share is bought and sold in the same session.'
              : 'This holding lasts across sessions. Swing and positional holdings can both involve delivery.',
          style: c.reading,
        ),
        Text(
          'Each bar marks a session. Actual holding times vary.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _Basket extends StatefulWidget {
  const _Basket();
  @override
  State<_Basket> createState() => _BasketState();
}

class _BasketState extends State<_Basket> {
  late int _weight = LabMemory.read(context, 'weight', 80).clamp(10, 90);
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final change = (_weight - 50) / 5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Semantics(
          liveRegion: true,
          child: Text('Basket · ${labMoney(100 + change)}', style: c.title(23)),
        ),
        Text(
          'From ₹100, company A gains 10% and B loses 10%.',
          style: c.reading,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (var i = 0; i < 10; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 260),
                    decoration: BoxDecoration(
                      color: i * 10 < _weight ? c.gain : c.loss,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(9),
                      ),
                    ),
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          i * 10 < _weight ? 'A' : 'B',
                          style: c.label.copyWith(color: c.paper),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -22),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.sage,
              border: Border.all(color: c.forest, width: 2),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(22),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                'A · $_weight%   B · ${100 - _weight}%',
                style: c.label,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        AyreSlider(
          title: 'A’s weight',
          value: _weight.toDouble(),
          min: 10,
          max: 90,
          step: 10,
          format: (n) => '${n.round()}%',
          onChanged: (n) {
            setState(() => _weight = n.round());
            LabMemory.save(context, 'weight', _weight);
          },
        ),
        Text(
          change == 0
              ? 'The two moves cancel out.'
              : 'The larger share of the basket pulls it ${change < 0 ? 'down' : 'up'} by ${change.abs().round()}%.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _MarketCap extends StatefulWidget {
  const _MarketCap();
  @override
  State<_MarketCap> createState() => _MarketCapState();
}

class _MarketCapState extends State<_MarketCap> {
  late double _count = LabMemory.read(
    context,
    'count',
    20.0,
  ).clamp(10.0, 500.0);
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        RiskResult('B’s market cap at ₹50 a share', labMoney(_count * 50)),
        LearnBars(
          items: [
            (
              label: 'A · 100 shares at ₹20',
              value: 2000.0,
              display: '₹2,000',
              color: c.muted,
            ),
            (
              label: 'B · ${_count.round()} shares at ₹50',
              value: _count * 50,
              display: labMoney(_count * 50),
              color: c.forest,
            ),
          ],
        ),
        AyreSlider(
          title: 'Shares in B',
          value: _count,
          min: 10,
          max: 500,
          step: 10,
          format: (v) => v.round().toString(),
          onChanged: (v) {
            setState(() => _count = v);
            LabMemory.save(context, 'count', v);
          },
        ),
        Text(
          'Change how many shares B has. How many does it need to match A’s market cap?',
          style: c.reading,
        ),
      ],
    );
  }
}

class _MarketMap extends StatefulWidget {
  const _MarketMap();
  @override
  State<_MarketMap> createState() => _MarketMapState();
}

class _MarketMapState extends State<_MarketMap> {
  late double _rise = LabMemory.read(context, 'rise', 2.0).clamp(0.0, 10.0);
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LabColumn(
      children: [
        Text('Two airlines · one fuel price', style: c.title(23)),
        LearnBars(
          scale: 1000,
          items: [
            (
              label: 'Airline A · 100 litres',
              value: 100 * _rise,
              display: labMoney(100 * _rise),
              color: c.forest,
            ),
            (
              label: 'Airline B · 50 litres',
              value: 50 * _rise,
              display: labMoney(50 * _rise),
              color: c.gold,
            ),
          ],
        ),
        AyreSlider(
          title: 'Extra cost per litre',
          value: _rise,
          min: 0,
          max: 10,
          onChanged: (v) {
            setState(() => _rise = v);
            LabMemory.save(context, 'rise', v);
          },
        ),
        Text(
          'Both companies are in the same sector. A uses twice as much fuel, so the same price rise costs it twice as much.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _Contract extends StatefulWidget {
  const _Contract({this.option = false});
  final bool option;
  @override
  State<_Contract> createState() => _ContractState();
}

class _ContractState extends State<_Contract> {
  late bool _put = LabMemory.read(context, 'put', false);
  late double _price = LabMemory.read(
    context,
    'price',
    widget.option ? 110.0 : 94.0,
  ).clamp(80.0, 120.0);
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final change = _price - 100;
    final value = widget.option
        ? math.max(0.0, _put ? -change : change)
        : change;
    final buyer = widget.option ? value - 4 : value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          widget.option
              ? 'Right to ${_put ? 'sell' : 'buy'} at ₹100'
              : 'Both sides agree on ₹100',
          style: c.title(22),
        ),
        if (widget.option)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final put in [false, true])
                StoryChoice(
                  label: put ? 'Put · PE' : 'Call · CE',
                  selected: _put == put,
                  onTap: () {
                    setState(() => _put = put);
                    LabMemory.save(context, 'put', put);
                  },
                ),
            ],
          ),
        LearnBars(
          scale: 20,
          items: [
            (
              label: 'Buyer',
              value: buyer,
              display: labMoney(buyer),
              color: buyer < 0 ? c.loss : c.gain,
            ),
            (
              label: 'Seller',
              value: -buyer,
              display: labMoney(-buyer),
              color: buyer > 0 ? c.loss : c.gain,
            ),
          ],
        ),
        AyreSlider(
          title: 'Price at expiry',
          min: 80,
          max: 120,
          value: _price,
          onChanged: (value) {
            setState(() => _price = value);
            LabMemory.save(context, 'price', value);
          },
        ),
        if (widget.option)
          Text(
            'The right is worth ${labMoney(value)}. The buyer paid ₹4 for it. The seller received ₹4 and owes the payoff.',
            style: c.reading,
          )
        else
          Text(
            'The buyer and seller must settle the difference. A rise helps the buyer. A fall helps the seller.',
            style: c.reading,
          ),
        Text(
          'One unit before fees. These totals ignore when cash changes hands.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _DailyChange extends StatefulWidget {
  const _DailyChange();
  @override
  State<_DailyChange> createState() => _DailyChangeState();
}

class _DailyChangeState extends State<_DailyChange> {
  late double _second = LabMemory.read(
    context,
    'second',
    99.0,
  ).clamp(90.0, 110.0);
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        RiskResult(
          'Bought at ₹100 · change for ten units',
          labMoney((_second - 100) * 10),
        ),
        RiskPlot(
          series: [
            RiskSeries(
              [100, 97, _second],
              c.forest,
              '₹100 → ₹97 → ${labMoney(_second)}',
            ),
          ],
          description:
              'Day one costs ₹30. Day two changes the balance by ${labMoney((_second - 97) * 10)}.',
          axis: 'Start → Day 1 → Day 2',
          format: labMoney,
        ),
        AyreSlider(
          title: 'Day 2 settlement price',
          min: 90,
          max: 110,
          value: _second,
          onChanged: (v) {
            setState(() => _second = v);
            LabMemory.save(context, 'second', v);
          },
        ),
        Text(
          'Day one costs ₹30. Day two starts from ₹97, so that day alone changes your balance by ${labMoney((_second - 97) * 10)}.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _ResearchFigures extends StatefulWidget {
  const _ResearchFigures({this.continuous = false});
  final bool continuous;

  @override
  State<_ResearchFigures> createState() => _ResearchFiguresState();
}

class _ResearchFiguresState extends State<_ResearchFigures> {
  late int _selected = LabMemory.read(
    context,
    'comparison',
    widget.continuous ? 0 : 1,
  ).clamp(0, 1);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final continuous = widget.continuous;
    // Show all 1,000 dots for the five-year comparison so the 0.5% group
    // remains visible at its actual size.
    final (labels, percentages) = continuous
        ? (['Loss each year', 'Profit each year'], [65.6, 0.5])
        : (['FY25', 'FY26'], [90.9, 87.7]);
    final total = continuous ? 1000 : 100;
    final rate = percentages[_selected];
    final count = (rate * total / 100).round();
    final metric = !continuous
        ? 'lost money after costs in ${labels[_selected]}'
        : _selected == 0
        ? 'lost money each year'
        : 'made a profit each year';
    final dotColor = continuous && _selected == 1 ? c.gain : c.loss;
    return LabColumn(
      children: [
        Text(
          continuous ? 'Active in all five years' : 'Net losses after costs',
          style: c.title(22),
        ),
        Text(
          continuous
              ? 'SEBI followed individuals who traded equity derivatives every year from FY22 through FY26.'
              : 'Compare two years of SEBI’s study of individual equity derivatives traders.',
          style: c.reading,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (index, label) in labels.indexed)
              StoryChoice(
                label: label,
                selected: _selected == index,
                onTap: () {
                  setState(() => _selected = index);
                  LabMemory.save(context, 'comparison', index);
                },
              ),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: Text('$rate% $metric', style: c.label),
        ),
        ExcludeSemantics(
          child: SizedBox(
            height: continuous ? 165 : 122,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: count.toDouble()),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 520),
              curve: Curves.easeOut,
              builder: (_, t, _) => RepaintBoundary(
                child: CustomPaint(
                  painter: _StudyDots(dotColor, c.muted, t.round(), total),
                ),
              ),
            ),
          ),
        ),
        Text(
          continuous
              ? 'The reported percentage fills $count of 1,000 dots. Other traders could have a mixture of yearly results.'
              : 'About $count in 100 lost money in ${labels[_selected]}. Each dot stands for one in a hundred.',
          style: c.meta,
        ),
        LearnBars(
          scale: 100,
          items: [
            for (final (index, label) in labels.indexed)
              (
                label: label,
                value: percentages[index],
                display: '${percentages[index]}%',
                color: continuous && index == 1 ? c.gain : c.loss,
              ),
          ],
        ),
        Text(
          'SEBI · ${continuous ? 'Trading behaviour' : 'Profitability'} study · 20 August 2026. Bars use a 0–100% scale.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _AverageCost extends StatefulWidget {
  const _AverageCost();

  @override
  State<_AverageCost> createState() => _AverageCostState();
}

class _AverageCostState extends State<_AverageCost> {
  late int _extra = LabMemory.read(context, 'extra', 1).clamp(0, 20);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final quantity = 1 + _extra;
    final units = quantity == 1 ? '1 share' : '$quantity shares';
    final spent = 100 + _extra * 80;
    final average = spent / quantity;
    final value = quantity * 80;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            '$units · ${labMoney(average)} each on average',
            style: c.title(22),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'You paid ₹100 for the first share. Now the price is ₹80.',
          style: c.reading,
        ),
        const SizedBox(height: 12),
        RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 250),
            tween: Tween(begin: 1, end: quantity.toDouble()),
            builder: (_, t, _) => SizedBox(
              height: 128,
              child: CustomPaint(painter: _Stacks(c, t)),
            ),
          ),
        ),
        Text(
          'Each tile is one share. Gold tiles are new shares.',
          style: c.meta,
        ),
        const SizedBox(height: 10),
        AyreSlider(
          title: 'Extra shares at ₹80',
          min: 0,
          max: 20,
          value: _extra.toDouble(),
          format: (v) => '${v.round()}',
          onChanged: (v) {
            setState(() => _extra = v.round());
            LabMemory.save(context, 'extra', _extra);
          },
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            '₹$spent spent for $units, now worth ₹$value. '
            'The original ₹20 loss remains. A further ₹10 drop would '
            'reduce the value by ₹${quantity * 10}.',
            style: c.reading,
          ),
        ),
      ],
    );
  }
}

class _Stacks extends CustomPainter {
  const _Stacks(this.c, this.count);
  final LearnColors c;
  final double count;
  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width / 3;
    if (width <= 12) return;
    final pen = Paint();
    for (var i = 0; i < count; i++) {
      final row = i % 10;
      final x = (i ~/ 10) * width;
      final y =
          size.height - 12 - row * 11 - (1 - (count - i).clamp(0.0, 1.0)) * 12;
      final rect = Rect.fromLTWH(x + 6, y, width - 12, 11);
      final tile = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(
        tile,
        pen
          ..color = i == 0 ? c.forest : c.gold
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        tile,
        pen
          ..color = c.paper
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
  }

  @override
  bool shouldRepaint(_Stacks old) => old.count != count || old.c.dark != c.dark;
}

class _SameSequence extends StatefulWidget {
  const _SameSequence();

  @override
  State<_SameSequence> createState() => _SameSequenceState();
}

class _SameSequenceState extends State<_SameSequence> {
  static const _views = [
    (
      'Chance',
      'In a model with independent outcomes, several losses can '
          'cluster together even when each trade has the same odds.',
    ),
    (
      'Conditions',
      'A change in the market could affect several similar holdings. '
          'Compare the circumstances around all three losses.',
    ),
    (
      'Decisions',
      'Larger positions or unexpected costs could have affected the '
          'results. Compare the records with the original assumptions.',
    ),
  ];

  late int _index = LabMemory.read(context, "cause", 0).clamp(0, 2);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Three losses, several explanations', style: c.title(22)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final gain in [true, false, false, false, true])
              AyreIcon(
                gain ? AyreGlyph.gain : AyreGlyph.loss,
                color: gain ? c.gain : c.loss,
                semanticLabel: gain ? 'Win' : 'Loss',
                size: 32,
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (index, view) in _views.indexed)
              StoryChoice(
                label: view.$1,
                selected: _index == index,
                onTap: () {
                  setState(() => _index = index);
                  LabMemory.save(context, "cause", index);
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(_views[_index].$2, style: c.reading),
        ),
        const SizedBox(height: 10),
        Text(
          'The sequence alone cannot tell you which explanation fits.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _TaxGuide extends StatefulWidget {
  const _TaxGuide();

  @override
  State<_TaxGuide> createState() => _TaxGuideState();
}

class _TaxGuideState extends State<_TaxGuide> {
  late bool _business = LabMemory.read(context, 'business', false);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LabColumn(
      children: [
        Text('Same ₹30 gain, two sources', style: c.title(22)),
        Text(
          'Choose a transaction to see why the source matters.',
          style: c.reading,
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final business in [false, true])
              StoryChoice(
                label: business ? 'Futures trade' : 'Share investment',
                selected: business == _business,
                onTap: () {
                  setState(() => _business = business);
                  LabMemory.save(context, 'business', business);
                },
              ),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            child: Column(
              key: ValueKey(_business),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(
                  _business
                      ? 'You earn ₹30 on an eligible exchange-traded futures contract as part of a business.'
                      : 'You sell a share you held as an investment for ₹130 after buying it for ₹100.',
                  style: c.reading,
                ),
                Center(child: AyreIcon(AyreGlyph.down, color: c.forest)),
                Text(
                  _business ? 'Business income' : 'Capital gain',
                  style: c.title(21),
                ),
                Text(
                  _business
                      ? 'Eligible trades generally count as non-speculative business income. Filing and record-keeping rules can differ.'
                      : 'The holding period helps determine whether the capital gain is short term (STCG) or long term (LTCG).',
                  style: c.reading,
                ),
              ],
            ),
          ),
        ),
        Text(
          'India · Check the official guidance for the relevant tax year. The treatment depends on the facts of each case.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _StudyDots extends CustomPainter {
  const _StudyDots(this.fill, this.outline, this.count, this.total);

  final int count;
  final int total;
  final Color fill;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = total == 100 ? 10 : 40;
    final dx = size.width / columns;
    final dy = size.height / (total ~/ columns);
    final radius = (dx < dy ? dx : dy) * .36;
    final filled = Paint()..color = fill;
    final hollow = Paint()
      ..color = outline
      ..strokeWidth = math.min(1.0, radius * .3)
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < total; i++) {
      final center = Offset((i % columns + .5) * dx, (i ~/ columns + .5) * dy);
      canvas.drawCircle(center, radius, i < count ? filled : hollow);
    }
  }

  @override
  bool shouldRepaint(_StudyDots oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.total != total ||
      oldDelegate.fill != fill ||
      oldDelegate.outline != outline;
}
