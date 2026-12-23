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
        '3 Jun · Recommendation is live',
        'The recommendation gives an entry price of ₹100. It says sales could rise if new stores open on time.',
      ),
      (
        AyreGlyph.history,
        '10 Jun · New information',
        'The company delays the store openings by six months.',
      ),
      (
        AyreGlyph.document,
        '10 Jun · Exit update',
        'The analyst closes the recommendation at ₹110. Your broker has no sell order from you, so you still own the share.',
      ),
    ],
  ),
  'rationale' => const _AnnotatedText(
    title: 'A research note, line by line',
    instruction: 'Tap each sentence to see what job it does in the argument.',
    lines: [
      (
        '“The bakery could sell more bread this quarter.”',
        'Claim',
        'The analyst expects sales to grow.',
      ),
      (
        '“Last month it signed two new cafés as customers.”',
        'Evidence',
        "The signings are a fact you can check against the company’s own announcement.",
      ),
      (
        '“Both cafés expect to begin ordering this month.”',
        'Assumption',
        'The sales estimate only works if the orders actually start when expected.',
      ),
      (
        '“If both openings slip to next quarter, the extra sales will have to wait.”',
        'What could weaken the claim',
        "If the cafés start later, there’s no longer a reason to expect those sales this quarter.",
      ),
    ],
  ),
  'potential_return' => const _DistanceAndChance(),
  'correlation' => const _PairedReturns(),
  'corporate_actions' => const _ShareChanges(0),
  'bonus_issue' => const _ShareChanges(1),
  'dividend' => const _ShareChanges(2),
  'news_gaps' => const _Timeline(
    heading: 'What happens overnight?',
    steps: [
      (
        AyreGlyph.sun,
        'When the market closes · ₹100',
        'The last trade of the day is at ₹100.',
      ),
      (
        AyreGlyph.moon,
        'After the market closes · New results',
        'The company reports an unexpected rise in costs. That changes what some buyers are willing to pay.',
      ),
      (
        AyreGlyph.sun,
        'When the market next opens · ₹94',
        'The first trade is ₹6 below the close. In this example, nobody traded at any of the prices in between.',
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
        'A screenshot might show only the winners, leave out charges, or have been edited.',
      ),
      (
        '“Deposit ₹2,000. Your ₹500 daily profit is guaranteed.”',
        'A promise of certainty',
        "No one can control what the market returns, so a sender can’t truly guarantee profits.",
      ),
      (
        '“Only five minutes left to join.”',
        'Time pressure',
        'A deadline leaves you less time to check the claim yourself.',
      ),
      (
        '“Send the fee to my personal account.”',
        'Payment details',
        "The name of a genuine firm can be copied. Check who you’re paying using contact details from the official register.",
      ),
    ],
  ),
  'verify_registration' => const _AnnotatedText(
    title: 'Message from “Lotus Research”',
    instruction:
        "Spot what doesn’t match. In this made-up register, the entry reads: Lotus Research, research analyst, reference 001, with a contact number ending in 84.",
    lines: [
      (
        '“Lotus Research · 001”',
        'A matching name can be copied',
        "Look up the legal name and number in the official directory. The message alone can’t prove who sent it.",
      ),
      (
        '“I’ll create a plan just for you.”',
        'The service is different',
        'This register entry is for research. Personal investment advice is a different service.',
      ),
      (
        '“Call the number ending 98 to pay ₹2,000.”',
        'The phone number is different',
        "The register shows a number ending in 84. Check the request using contact details that you’ve found independently.",
      ),
    ],
  ),
  'complaints' => const _Timeline(
    heading: 'Where to take a concern',
    steps: [
      (
        AyreGlyph.mail,
        'Start with the provider',
        'Suppose a ₹250 fee appears twice. Tell the provider what happened, and keep the receipt, the statement and the complaint number.',
      ),
      (
        AyreGlyph.report,
        'SCORES · Complaints',
        'If your complaint is eligible and still unresolved, you can file it on SEBI’s complaint portal and track the replies there.',
      ),
      (
        AyreGlyph.mail,
        'SMART ODR · Disputes',
        'Before using online dispute resolution, check who can use it and whether any fees apply.',
      ),
    ],
  ),
  'account_safety' => const _AnnotatedText(
    title: 'What would this request let someone do?',
    instruction: 'Tap a message to see the action behind it.',
    lines: [
      (
        '“Read me the code that just arrived.”',
        'One-time password',
        "That code may be what approves a login or a payment. Read the message that came with it to see what it’s for, and keep the code to yourself.",
      ),
      (
        '“Share your TPIN to update your profile.”',
        'Depository authorisation',
        "A TPIN can authorise a transfer of securities. Keep it private, and use the depository’s official process for actions you start yourself.",
      ),
      (
        '“Enter your UPI PIN to receive a refund.”',
        'Payment approval',
        "You don’t need your UPI PIN to receive money. A request to approve a payment could send money out of your account.",
      ),
    ],
  ),
  'tax_basics' => const _TaxGuide(),
  _ => null,
};

/// Each series has a mean daily return of zero. Keeping A fixed isolates
/// what changes when the same dates are paired with a different share.
class _PairedReturns extends StatefulWidget {
  const _PairedReturns();

  @override
  State<_PairedReturns> createState() => _PairedReturnsState();
}

class _PairedReturnsState extends State<_PairedReturns> {
  static const _a = [4, -2, 2, -4];
  static const _others = {
    'B': (
      [2, -1, 1, -2],
      'B moves with A each day, by half as much. Their returns have positive '
          'correlation in this sample.',
    ),
    'C': (
      [-2, 1, -1, 2],
      'C falls when A rises and rises when A falls. Their returns have '
          'negative correlation in this sample.',
    ),
    'D': (
      [2, 4, -4, -2],
      'A and D rise together on day 1, then move in opposite directions on '
          'day 2. Across all four days there’s no linear relationship.',
    ),
  };
  late String _share = LabMemory.read(context, 'comparisonShare', 'B');

  String _percent(int value) => '${value > 0 ? '+' : '−'}${value.abs()}%';

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final (returns, explanation) = _others[_share] ?? _others['B']!;
    Widget amount(int value) => Expanded(
      child: AyreText(
        _percent(value),
        textAlign: TextAlign.end,
        style: c.label.copyWith(color: value > 0 ? c.gain : c.loss),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final share in _others.keys)
              StoryChoice(
                label: 'Share $share',
                selected: _share == share,
                onTap: () {
                  setState(() => _share = share);
                  LabMemory.save(context, 'comparisonShare', share);
                },
              ),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text('Day', style: c.meta)),
            Expanded(child: Text('A', textAlign: TextAlign.end, style: c.meta)),
            Expanded(child: Text(_share, textAlign: TextAlign.end, style: c.meta)),
          ],
        ),
        for (final (i, change) in _a.indexed)
          Semantics(
            excludeSemantics: true,
            label: 'Day ${i + 1}, A ${_percent(change)}, '
                '$_share ${_percent(returns[i])}',
            child: Row(
              children: [
                Expanded(child: AyreText('${i + 1}', style: c.label)),
                amount(change),
                amount(returns[i]),
              ],
            ),
          ),
        Divider(height: 1, color: c.line),
        Semantics(
          liveRegion: true,
          child: Text(explanation, style: c.reading),
        ),
      ],
    );
  }
}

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
        : AppMotion.controlChange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AyreText(widget.heading, style: c.sectionTitle),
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
                  borderRadius: AppShape.field,
                  onTap: () {
                    setState(() => _selected = index);
                    LabMemory.save(context, 'event', index);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _selected ? c.accent : c.sage,
                          ),
                          child: AnimatedScale(
                            scale: index == _selected ? 1.05 : 1,
                            duration: duration,
                            curve: AppMotion.ease,
                            child: AyreIcon(
                              step.$1,
                              size: 18,
                              color: index == _selected ? c.onAccent : c.forest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AyreText(
                            step.$2,
                            style: c.label.copyWith(
                              color: index == _selected ? c.forest : c.ink,
                            ),
                          ),
                        ),
                        if (index == _selected)
                          AyreIcon(AyreGlyph.check, size: 18, color: c.forest),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.tint('market'),
            borderRadius: AppShape.field,
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AyreText('${_selected + 1} of ${steps.length}', style: c.kicker),
                  const SizedBox(height: 6),
                  AppMotion.resize(
                    context,
                    duration: AppMotion.controlChange,
                    curve: Curves.linear,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: double.infinity,
                      child: AyreText(steps[_selected].$3, style: c.reading),
                    ),
                  ),
                ],
              ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        AyreText(widget.instruction, style: c.reading),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.paper,
            border: Border.all(color: c.line),
            borderRadius: AppShape.field,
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
                    Expanded(child: AyreText(widget.title, style: c.label)),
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
                      color: _picked == i ? c.tint('risk') : c.surface,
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
                                child: AyreText(
                                  item.$1,
                                  style: c.label,
                                ),
                              ),
                              const SizedBox(width: 8),
                              AyreIcon(
                                _picked == i ? AyreGlyph.up : AyreGlyph.down,
                                size: 18,
                                color: _picked == i ? c.gold : c.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  AppMotion.resize(
                    context,
                    duration: const Duration(milliseconds: 210),
                    curve: Curves.linear,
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
                                  AyreText(item.$2, style: c.sectionTitle),
                                  AyreText(item.$3, style: c.reading),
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
          child: AyreText(
            distance == 0 ? '0% potential return' : '↑ +$distance% potential return',
            style: c.sectionTitle,
          ),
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
              label: 'Target',
              value: _exit,
              display: labMoney(_exit),
              color: c.forest,
            ),
          ],
        ),
        const SizedBox(height: 8),
        AyreText('₹$distance ÷ ₹100 = $distance%', style: c.label),
        const SizedBox(height: 14),
        AyreSlider(
          title: 'Move the target',
          min: 100,
          max: 150,
          value: _exit,
          onChanged: (value) {
            setState(() => _exit = value);
            LabMemory.save(context, 'exitPrice', value);
          },
        ),
        Text('How likely?', style: c.sectionTitle),
        const SizedBox(height: 8),
        AyreText(
          "The gap between the two prices changes as you move the target. But these two prices alone can’t tell you how likely it is that the price will actually get there.",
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
        "Your share splits in two. It’s like cutting the same pizza into smaller pieces: the total stays the same.",
      ),
      (
        'Bonus issue',
        '2 × ₹60 = ₹120',
        '4 × ₹30 = ₹120',
        'You hold two shares worth ₹60 each.',
        'You get one extra share for each share you own. Now four shares share the same total value.',
      ),
      (
        'Dividend',
        '10 × ₹30 = ₹300',
        '10 × ₹27 + ₹30 cash = ₹300',
        'You hold ten shares worth ₹30 each.',
        'Each share pays ₹3 in cash. The gold slice shows the ₹30 that leaves the company as cash.',
      ),
    ][widget.event];
    final caption = _after ? result : offer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Semantics(liveRegion: true, child: AyreText(caption, style: c.sectionTitle)),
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
        AyreText(_after ? why : before, style: c.reading),
        AyreText(
          'This only shows the adjustment itself. Market prices can still move, and tax may apply.',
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
      old.t != t ||
      old.event != event ||
      old.c != c;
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
        AyreText(
          _period == 0
              ? 'Within one day'
              : '${_length[_period]} trading sessions',
          style: c.sectionTitle,
        ),
        // One timeline for all thirty bars, with the current theme's inks.
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: _length[_period].toDouble()),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.expand,
          curve: AppMotion.easeInOut,
          builder: (_, days, _) => Row(
            children: [
              for (var i = 0; i < 30; i++)
                Expanded(
                  child: Container(
                    height: i % 5 == 0 ? 38 : 26,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: Color.lerp(
                        c.raised,
                        c.accent,
                        (days - i).clamp(0.0, 1.0).toDouble(),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            for (final day in [1, 15, 30]) AyreText('Day $day', style: c.meta),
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
        AyreText(
          _period == 0
              ? 'You buy and sell the share in the same trading session.'
              : 'You keep the share across more than one session. Swing and positional holdings can both involve delivery, which means the shares actually reach your demat account.',
          style: c.reading,
        ),
        AyreText(
          'Each bar stands for one trading session. How long people actually hold varies.',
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
          child: AyreText('Basket · ${labMoney(100 + change)}', style: c.sectionTitle),
        ),
        AyreText(
          "The basket starts at ₹100. Company A gains ↑ +10% and company B loses ↓ −10%.",
          style: c.reading,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (var i = 0; i < 10; i++)
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: i * 10 < _weight ? 1 : 0),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : AppMotion.buttonPress,
                    curve: AppMotion.ease,
                    builder: (context, amount, label) => Container(
                      decoration: BoxDecoration(
                        color: Color.lerp(c.loss, c.gain, amount),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(9),
                        ),
                      ),
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      child: label,
                    ),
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
              child: AyreText(
                'A · $_weight%   B · ${100 - _weight}%',
                style: c.label,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        AyreSlider(
          title: "A’s weight",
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
        AyreText(
          change == 0
              ? 'The two moves cancel each other out.'
              : 'The company with the bigger weight pulls the whole basket ${change < 0 ? 'down' : 'up'} by ${change.abs().round()}%.',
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
        RiskResult("B’s market cap at ₹50 a share", labMoney(_count * 50)),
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
        Semantics(
          liveRegion: true,
          child: AyreText(
            _count == 40
                ? 'The market caps match because 40 × ₹50 = ₹2,000.'
                : "Market cap is the share price times the number of shares. Change how many shares B has. How many does it need to match A’s market cap?",
            style: c.reading,
          ),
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
        Text('Two airlines · one fuel price', style: c.sectionTitle),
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
        AyreText(
          _rise == 0
              ? 'At zero neither bill rises.'
              : 'Both companies are in the same sector, so the same fuel price rise hits both. Airline A uses twice as much fuel, so the same rise costs it twice as much.',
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
    String outcome(double amount) =>
        amount == 0 ? 'even' : amount > 0 ? 'gain' : 'loss';

    Color outcomeColor(double amount) =>
        amount == 0 ? c.muted : amount > 0 ? c.gain : c.loss;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        AyreText(
          widget.option
              ? 'The right to ${_put ? 'sell' : 'buy'} at ₹100'
              : 'Both sides agree on ₹100',
          style: c.sectionTitle,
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
              label: 'Buyer · ${outcome(buyer)}',
              value: buyer,
              display: signedLabMoney(buyer),
              color: outcomeColor(buyer),
            ),
            (
              label: 'Seller · ${outcome(-buyer)}',
              value: -buyer,
              display: signedLabMoney(-buyer),
              color: outcomeColor(-buyer),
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
          AyreText(
            'The right is worth ${labMoney(value)}. The buyer paid ₹4 for it, and the seller received ₹4 but now owes the payoff.',
            style: c.reading,
          )
        else
          AyreText(
            'The buyer and the seller have to settle the difference. If the price rises, the buyer gains. If it falls, the seller gains.',
            style: c.reading,
          ),
        AyreText(
          'This is for one unit, before fees. It ignores when the cash actually changes hands.',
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
    final dayTwo = (_second - 97) * 10;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        RiskResult(
          'You bought at ₹100 · your change for ten units',
          signedLabMoney((_second - 100) * 10),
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
              'Day one costs you ₹30. Day two changes your balance by ${signedLabMoney(dayTwo)}.',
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
        AyreText(
          'Day one costs you ₹30. Day two starts from ₹97, so that day on its own changes your balance by ${signedLabMoney(dayTwo)}.',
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
  ).clamp(0, widget.continuous ? 2 : 1);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final continuous = widget.continuous;
    // Show all 1,000 dots for the five-year comparison so the 0.5% group
    // remains visible at its actual size.
    final (labels, percentages) = continuous
        ? (
            ['Lost money each year', 'Made a profit each year', 'Neither'],
            [65.6, 0.5, 33.9],
          )
        : (['FY25', 'FY26'], [90.9, 87.7]);
    final total = continuous ? 1000 : 100;
    final rate = percentages[_selected];
    final count = (rate * total / 100).round();
    final metric = !continuous
        ? 'lost money after costs in ${labels[_selected]}'
        : const [
            'lost money each year',
            'made a profit each year',
            'fit neither pattern',
          ][_selected];
    Color seriesColor(int index) => !continuous || index == 0
        ? c.loss
        : index == 1
        ? c.gain
        : c.muted;
    return LabColumn(
      children: [
        AyreText(
          continuous ? 'Active in all five years' : 'Net losses after costs',
          style: c.sectionTitle,
        ),
        AyreText(
          continuous
              ? 'SEBI followed individuals who traded equity derivatives in every year from FY22 through FY26.'
              : "Compare two years of SEBI’s study of individual traders in equity derivatives.",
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
          child: AyreText('$rate% $metric', style: c.label),
        ),
        // Switching between groups should never briefly paint the previous
        // group's count in the new group's colour.
        ExcludeSemantics(
          child: RepaintBoundary(
            child: SizedBox(
              height: continuous ? 165 : 122,
              width: double.infinity,
              child: CustomPaint(
                painter: _StudyDots(seriesColor(_selected), c.muted, count, total),
              ),
            ),
          ),
        ),
        AyreText(
          continuous
              ? _selected == 2
                  ? 'The remaining $count of the 1,000 dots stand for traders who fit neither pattern.'
                  : 'The reported percentage fills $count of the 1,000 dots. Other traders may have had a mix of profit and loss across the years.'
              : 'About $count in 100 lost money in ${labels[_selected]}. Each dot stands for one in every hundred traders in the group.',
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
                color: seriesColor(index),
              ),
          ],
        ),
        AyreText(
          continuous
              ? 'SEBI · Trading behaviour study · 20 Aug 2026. The bars use a scale of 0 to 100%.'
              : 'SEBI · Profitability study · 20 Aug 2026. The bars use a scale of 0 to 100%.',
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
          child: AyreText(
            '$units · ${labMoney(average)} each on average',
            style: c.sectionTitle,
          ),
        ),
        const SizedBox(height: 12),
        AyreText(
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
        AyreText(
          'Each tile is one share. The gold tiles are the new shares.',
          style: c.meta,
        ),
        const SizedBox(height: 10),
        AyreSlider(
          title: 'Extra shares bought at ₹80',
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
          child: AyreText(
            "You’ve spent ₹$spent for $units, and they’re now worth ₹$value. "
            'The original ₹20 loss is still there. If the price fell another ₹10, '
            'the value would drop by ₹${quantity * 10}.',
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
      if (i == 0) {
        canvas.drawCircle(rect.center, 2.7, pen..style = PaintingStyle.fill);
      }
    }
  }

  @override
  bool shouldRepaint(_Stacks old) =>
      old.count != count || old.c != c;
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
      "Imagine a model where every trade’s result is independent of the others. Even then, several losses can bunch together, although each trade has the same odds.",
    ),
    (
      'Conditions',
      'A change in the market could have affected several similar holdings at once. Compare what was going on around all three losses.',
    ),
    (
      'Decisions',
      'Larger positions or unexpected costs could have changed the results. Compare your records with what you originally assumed.',
    ),
  ];

  late int _index = LabMemory.read(context, "cause", 0).clamp(0, 2);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Three losses, several explanations', style: c.sectionTitle),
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
          child: AyreText(_views[_index].$2, style: c.reading),
        ),
        const SizedBox(height: 10),
        AyreText(
          "The sequence on its own can’t tell you which explanation is right.",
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
        AyreText('The same ₹30 gain, from two sources', style: c.sectionTitle),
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
                AyreText(
                  _business
                      ? 'You earn ₹30 from an eligible exchange-traded futures contract, as part of a business.'
                      : 'You sell a share you held as an investment for ₹130, after buying it for ₹100.',
                  style: c.reading,
                ),
                Center(child: AyreIcon(AyreGlyph.down, color: c.forest)),
                AyreText(
                  _business ? 'Business income' : 'Capital gain',
                  style: c.sectionTitle,
                ),
                AyreText(
                  _business
                      ? 'Eligible trades generally count as non-speculative business income. The rules for filing and record-keeping can be different.'
                      : 'How long you held the share helps decide whether the gain is short term (STCG) or long term (LTCG).',
                  style: c.reading,
                ),
              ],
            ),
          ),
        ),
        AyreText(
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
    final rows = total ~/ columns;
    final pitch = math.min(size.width / columns, size.height / rows);
    final origin = Offset(
      (size.width - columns * pitch) / 2,
      (size.height - rows * pitch) / 2,
    );
    final radius = pitch * .36;
    final filled = Paint()..color = fill;
    final hollow = Paint()
      ..color = outline
      ..strokeWidth = math.min(1.0, radius * .3)
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < total; i++) {
      final center = origin +
          Offset((i % columns + .5) * pitch, (i ~/ columns + .5) * pitch);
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
