import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/journal/learning_journal.dart';
import 'package:ayre_scanner/features/learning/lessons/story_choice.dart';
import 'package:ayre_scanner/features/learning/lessons/swipe_stack.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'lab_memory.dart';
import 'lab_widgets.dart';

Widget? buildBehaviorLab(String key) => switch (key) {
  'behavior_scenarios' => const _Scenarios(),
  'pretrade_checklist' => const ReviewChecklist(),
  'trade_journal' => const TradeJournalLab(),
  'match_roles' => const _MarketRoles(),
  'myth_fact' => const _Claims(),
  _ => null,
};

const _myths = [
  (
    'Potential return',
    '“A 10% potential return means I’ll earn 10%.”',
    'A target of ₹110 is 10% above a ₹100 entry. The price could stay at '
        '₹100 or fall before it ever reaches the target.',
    false,
  ),
  (
    'Stop loss orders',
    '“My order will fill exactly at the stop loss.”',
    'A stop at ₹90 can trigger a market order that sells at ₹88. A '
        'stop-limit order could stay open without selling.',
    false,
  ),
  (
    'Loss and recovery',
    '“After losing half, I can gain 50% and still be behind.”',
    'When ₹100 falls to ₹50, a 50% gain adds ₹25. You’re at ₹75. '
        'Getting from ₹50 to ₹100 takes a 100% rise.',
    true,
  ),
  (
    'Costs',
    '“A trade can turn into a loss after charges.”',
    'A gain of ₹12 less ₹15 in charges leaves a loss of ₹3.',
    true,
  ),
  (
    'Winning streaks',
    '“Two wins always make a third win more likely.”',
    'In a game with independent rounds and fixed odds, the chance of a '
        'win stays the same. Two trades also tell you little about real '
        'market odds.',
    false,
  ),
  (
    'Promises',
    '“The group guarantees a profit, so my money is safe.”',
    'A promise in a chat can’t remove market risk. A sender can even '
        'copy a genuine registration number.',
    false,
  ),
];

/// Each claim stays visible alongside its feedback. The old deck saved
/// reveals without a learner verdict, so those open with a neutral answer.
class _Claims extends StatelessWidget {
  const _Claims();

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, claim) in _myths.indexed) ...[
          if (i > 0) Divider(height: 32, color: c.line),
          Semantics(
            header: true,
            child: AyreText('${i + 1} · ${claim.$1}', style: c.kicker),
          ),
          const SizedBox(height: 6),
          AyreText(claim.$2, style: c.reading),
          const SizedBox(height: 10),
          _Verdict(index: i),
        ],
      ],
    );
  }
}

class _Verdict extends StatefulWidget {
  const _Verdict({required this.index});

  final int index;

  @override
  State<_Verdict> createState() => _VerdictState();
}

class _VerdictState extends State<_Verdict> {
  late bool _shown = LabMemory.read(context, 'revealed.${widget.index}', false);
  late bool? _choice = LabMemory.read<bool?>(
    context,
    'verdict.${widget.index}',
    null,
  );

  void _respond(bool? choice) {
    setState(() {
      _choice = choice;
      _shown = choice != null;
    });
    LabMemory.save(context, 'revealed.${widget.index}', _shown);
    if (choice != null) {
      LabMemory.save(context, 'verdict.${widget.index}', choice);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final claim = _myths[widget.index];
    if (!_shown) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final fact in [false, true])
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(88, 48),
                foregroundColor: c.forest,
                textStyle: c.label,
                shape: RoundedRectangleBorder(borderRadius: AppShape.field),
              ),
              onPressed: () => _respond(fact),
              child: Text(fact ? 'Fact' : 'Myth'),
            ),
        ],
      );
    }

    final answer = claim.$4 ? 'Fact' : 'Myth';
    final status = _choice == null
        ? answer
        : _choice == claim.$4
        ? 'Correct · $answer'
        : 'Answer · $answer';
    return DecoratedBox(
      decoration: BoxDecoration(color: c.sage, borderRadius: AppShape.field),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 10, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AyreText(status, style: c.label.copyWith(color: c.forest)),
                TextButton(
                  onPressed: () => _respond(null),
                  child: const Text('Try again'),
                ),
              ],
            ),
            Semantics(
              liveRegion: true,
              label: '$status. ${claim.$3}',
              excludeSemantics: true,
              child: AyreText(claim.$3, style: c.reading),
            ),
          ],
        ),
      ),
    );
  }
}

const _stories = [
  (
    'Stops',
    'Asha wants to avoid a loss',
    'She bought at ₹100. The price is now ₹97, just ₹2 above her stop. '
        'Compare her choices per share.',
    ['Keep ₹95', 'Move to ₹90', 'Cancel'],
  ),
  (
    'Tips',
    'Dev fears missing out',
    'A post says a company won a big order. Every new message forwards '
        'the same post. How many independent sources does Dev have?',
    ['1 message', '6 messages', '18 messages'],
  ),
  (
    'Wins',
    'Noor feels sure of another win',
    'The last two journal entries are wins. Look further back to see how '
        'often Noor won across a longer stretch.',
    ['Last two', 'Last five', 'All ten'],
  ),
  (
    'Time',
    'Maya has put in hours of research',
    'Her forecast depends on a shop opening this month. The company '
        'announces a delay. Can more hours already spent change the news?',
    ['1 hour', '4 hours', '8 hours'],
  ),
  (
    'Losses',
    'Ravi wants to win back ₹100',
    'He considers buying more shares to catch up. Compare his losses '
        'if the price falls ₹4 per share, before costs.',
    ['10 shares', '20 shares', '40 shares'],
  ),
];

class _Scenarios extends StatefulWidget {
  const _Scenarios();

  @override
  State<_Scenarios> createState() => _ScenariosState();
}

class _ScenariosState extends State<_Scenarios> {
  late final _variants = [
    for (var i = 0; i < _stories.length; i++)
      LabMemory.read(context, 'story.$i', 0).clamp(0, 2),
  ];
  late int _index = LabMemory.read(
    context,
    'index',
    0,
  ).clamp(0, _stories.length - 1);

  void _choose(int index) {
    setState(() => _index = index);
    LabMemory.save(context, 'index', index);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final story = _stories[_index];
    final variant = _variants[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (i, item) in _stories.indexed)
              StoryChoice(
                label: item.$1,
                selected: _index == i,
                onTap: () => _choose(i),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SwipeStack(
          key: ValueKey(_index),
          onPrevious: _index == 0 ? null : () => _choose(_index - 1),
          onNext: _index == _stories.length - 1
              ? null
              : () => _choose(_index + 1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Scenario ${_index + 1} of ${_stories.length} · Fictional',
                style: c.kicker,
              ),
              const SizedBox(height: 6),
              Semantics(
                liveRegion: true,
                header: true,
                child: AyreText(story.$2, style: c.sectionTitle),
              ),
              const SizedBox(height: 8),
              AyreText(story.$3, style: c.reading),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (i, label) in story.$4.indexed)
                    StoryChoice(
                      label: label,
                      selected: i == variant,
                      onTap: () {
                        setState(() => _variants[_index] = i);
                        LabMemory.save(context, 'story.$_index', i);
                      },
                    ),
                ],
              ),
              Divider(height: 28, color: c.line),
              Semantics(
                liveRegion: true,
                child: AppMotion.resize(
                  context,
                  duration: AppMotion.controlChange,
                  curve: AppMotion.ease,
                  alignment: Alignment.topCenter,
                  child: _Consequences(
                    key: ValueKey(variant),
                    story: _index,
                    variant: variant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Consequences extends StatelessWidget {
  const _Consequences({super.key, required this.story, required this.variant});

  final int story;
  final int variant;

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final t = context.tokens;
    late final Widget visual;
    late final String result;
    late final String explanation;
    switch (story) {
      case 0:
        final stop = [95, 90, null][variant];
        visual = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 104,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _StopPlot(
                    stop,
                    colors.ink,
                    colors.line,
                    colors.loss,
                  ),
                ),
              ),
            ),
            AyreText(
              'Solid line · price goes from ₹100 to ₹97\n'
              '${stop == null ? 'No active stop loss' : 'Dashed line · stop loss at ₹$stop'}',
              style: AppTypo.meta(t),
            ),
          ],
        );
        result = stop == null
            ? 'No stop loss in the plan'
            : '↓ −₹${100 - stop} planned loss per share';
        explanation = switch (variant) {
          0 =>
            'With the stop loss at ₹95, the loss you planned for is ₹5. '
                'If the price jumps past the stop loss, the loss you actually take could be bigger. '
                'People often find even a small loss hard to accept, because losses feel worse than gains of the same size. '
                'This is called loss aversion.',
          1 =>
            'With the stop loss at ₹90, the loss you planned for doubles to ₹10. '
                'The price is still ₹97. '
                'Moving the stop loss doesn’t change the price, only the plan.',
          _ =>
            'A stop loss that has been cancelled can’t trigger. '
                'If the price fell to ₹80, you’d have lost ₹20 per share from your entry price, and it could fall even further.',
        };
      case 1:
        final messages = [1, 6, 18][variant];
        visual = Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < messages; i++)
              AyreIcon(
                i == 0 ? AyreGlyph.mail : AyreGlyph.forward,
                color: colors.ink,
              ),
          ],
        );
        result = 'One original claim';
        explanation =
            'The fear of missing out can make repetition feel like proof. '
            'But if you follow the thread back, it leads to a single source.';
      case 2:
        const history = [
          false,
          true,
          false,
          false,
          true,
          false,
          true,
          false,
          true,
          true,
        ];
        final count = [2, 5, 10][variant];
        final visible = history.skip(history.length - count);
        final wins = visible.where((won) => won).length;
        visual = Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final win in visible)
              AyreIcon(
                win ? AyreGlyph.gain : AyreGlyph.loss,
                semanticLabel: win ? 'Win' : 'Loss',
                color: win ? colors.gain : colors.loss,
              ),
          ],
        );
        result = '$wins wins in $count examples';
        explanation =
            'The last two wins are real, however many entries you look at. '
            'But you can start feeling overconfident when the earlier losses are easy to forget.';
      case 3:
        final hours = [1, 4, 8][variant];
        visual = Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (var i = 0; i < hours; i++)
              AyreIcon(AyreGlyph.history, color: colors.ink),
          ],
        );
        result = 'The store is still delayed';
        explanation =
            'The ${hours == 1 ? 'hour' : '$hours hours'} you’ve already spent can’t be got back. '
            'That’s called a sunk cost. '
            'What matters now is that the evidence for the store opening this month has changed.';
      default:
        final loss = [40, 80, 160][variant];
        visual = LearnBars(
          items: [
            (
              label: 'Earlier loss',
              value: -100.0,
              display: '↓ −₹100',
              color: colors.muted,
            ),
            (
              label: 'New loss',
              value: -loss.toDouble(),
              display: '↓ −₹$loss',
              color: colors.loss,
            ),
          ],
        );
        result = '↓ −₹${100 + loss} combined loss';
        explanation =
            'The price moves by the same amount in each example. '
            'A bigger position magnifies the loss. '
            'Trying to win a loss back quickly is often called revenge trading.';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AyreText(result, style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s13),
        visual,
        const SizedBox(height: AppSpace.xs),
        AyreText(explanation, style: AppTypo.reading(t)),
      ],
    );
  }
}

class _StopPlot extends CustomPainter {
  const _StopPlot(this.stop, this.ink, this.line, this.loss);

  final int? stop;
  final Color ink;
  final Color line;
  final Color loss;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 16) return;
    double y(int price) => 6 + (100 - price) * (size.height - 12) / 20;
    final pen = Paint()..color = line;
    for (final price in [100, 95, 90, 85, 80]) {
      canvas.drawLine(Offset(0, y(price)), Offset(size.width, y(price)), pen);
    }
    final chart = Path();
    const prices = [100, 98, 99, 98, 99, 97];
    for (final (i, price) in prices.indexed) {
      final x = 5 + i * (size.width - 10) / (prices.length - 1);
      if (i == 0) {
        chart.moveTo(x, y(price));
      } else {
        chart.lineTo(x, y(price));
      }
    }
    pen
      ..color = ink
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(chart, pen);
    pen.style = PaintingStyle.fill;
    canvas.drawCircle(Offset(5, y(100)), 4, pen);
    canvas.drawCircle(Offset(size.width - 5, y(prices.last)), 4, pen);
    if (stop case final price?) {
      pen.color = loss;
      for (var x = 0.0; x + 8 <= size.width; x += 12) {
        canvas.drawLine(Offset(x, y(price)), Offset(x + 8, y(price)), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_StopPlot oldDelegate) =>
      oldDelegate.stop != stop ||
      oldDelegate.ink != ink ||
      oldDelegate.line != line ||
      oldDelegate.loss != loss;
}

class _MarketRoles extends StatefulWidget {
  const _MarketRoles();

  @override
  State<_MarketRoles> createState() => _MarketRolesState();
}

class _MarketRolesState extends State<_MarketRoles> {
  late int _selected = LabMemory.read(
    context,
    "service",
    0,
  ).clamp(0, _services.length - 1);
  static const _services = [
    (
      AyreGlyph.document,
      'Research analyst',
      'Research reports',
      'An analyst studies a company and publishes research. Readers with very different goals can get the same report.',
    ),
    (
      AyreGlyph.mail,
      'Investment adviser',
      'Personal advice',
      'An adviser looks at a client’s goals, finances and comfort with risk before giving advice tailored to that person.',
    ),
    (
      AyreGlyph.swap,
      'Stockbroker',
      'Orders on an exchange',
      'A broker sends a client’s order to an exchange. The broker may report that it filled completely, filled only partly, or didn’t fill at all.',
    ),
    (
      AyreGlyph.instrument,
      'Portfolio manager',
      'Portfolio services',
      'The agreement sets out how the client’s investments will be managed and who makes the decisions.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Who works with an investor?', style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s13),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.s8,
          children: [
            for (final (i, role) in _services.indexed)
              StoryChoice(
                label: role.$2,
                selected: _selected == i,
                onTap: () {
                  setState(() => _selected = i);
                  LabMemory.save(context, 'service', i);
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        Semantics(
          liveRegion: true,
          child: Column(
            spacing: 8,
            children: [
              AyreIcon(_services[_selected].$1, color: colors.forest, size: 38),
              AyreText(_services[_selected].$2, style: colors.label),
              AyreIcon(AyreGlyph.down, color: colors.muted),
              AyreText(
                _services[_selected].$3,
                style: colors.sectionTitle,
                textAlign: TextAlign.center,
              ),
              AyreIcon(AyreGlyph.down, color: colors.muted),
              Text(
                const [
                  'Readers of the report',
                  'The individual client',
                  'The exchange, with fills reported back to the client',
                  'The client’s portfolio',
                ][_selected],
                style: colors.label,
                textAlign: TextAlign.center,
              ),
              AyreText(_services[_selected].$4, style: colors.reading),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'One firm can offer several of these services. Check the role and the registration for each one separately.',
          style: colors.meta,
        ),
      ],
    );
  }
}
