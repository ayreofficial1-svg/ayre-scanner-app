import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_icons.dart';
import 'lab_memory.dart';
import 'learn_art.dart';
import 'learn_design.dart';
import 'learning_journal.dart';
import 'story_choice.dart';
import 'swipe_stack.dart';

Widget? buildBehaviorLab(String key) => switch (key) {
  'behavior_scenarios' => const _StoryDeck(key: ValueKey('stories')),
  'pretrade_checklist' => const ReviewChecklist(),
  'trade_journal' => const TradeJournalLab(),
  'match_roles' => const _MarketRoles(),
  'myth_fact' => const _StoryDeck(key: ValueKey('myths'), myths: true),
  _ => null,
};

const _myths = [
  (
    'Potential return',
    '“That percentage is how much I’ll earn.”',
    'A 10% gap between your entry price and your target tells you how big a move you’re hoping for. It isn’t a promise. The price could also stay flat or fall.',
    false,
  ),
  (
    'Stop loss orders',
    '“My order will fill exactly at the stop loss.”',
    'A stop loss can trigger at ₹90, but a market order could still fill at ₹88, because it fills at the next price available. And a stop-limit order might not fill at all.',
    false,
  ),
  (
    'Loss and recovery',
    '“Even after a 50% rise, I can still be behind after losing half.”',
    'Say ₹100 falls to ₹50. A 50% rise now adds only ₹25, which leaves you at ₹75. To get from ₹50 back to ₹100, you need a 100% rise.',
    true,
  ),
  (
    'Costs',
    '“A trade that wins before costs can lose money after charges.”',
    'A ₹12 gain before costs turns into a ₹3 loss if your charges add up to ₹15.',
    true,
  ),
  (
    'Winning streaks',
    '“Two wins make the third one more likely.”',
    'Imagine a model where every result is independent of the others. There, the chances stay the same after each win. A short winning streak on its own tells you very little about your real odds.',
    false,
  ),
  (
    'Guaranteed claims',
    '“The message says guaranteed, so there’s no risk.”',
    'Anyone can promise something in a group chat. Even a real registration number can be copied into a fake message.',
    false,
  ),
];

const _stories = [
  (
    'The stop loss is getting close',
    'Asha’s example starts with a price of ₹100 and a stop loss at ₹95. The price is now ₹97, so the stop loss is only ₹2 away.\n\n'
        'Asha doesn’t want to admit she’s losing.',
    ['Original plan', 'Move to ₹90', 'Remove stop loss'],
  ),
  (
    'A chat fills with tips',
    'Dev sees a claim that a company has won a big order. More and more messages arrive, and each one just forwards the same post.\n\n'
        'Dev worries he’ll be left behind.',
    ['1 message', '6 messages', '18 messages'],
  ),
  (
    'The last two went well',
    'Noor looks at the last two entries in a journal of ten entries. Both are wins.\n\nNoor’s recent wins make the next one feel certain.',
    ['Last two', 'Last five', 'All ten'],
  ),
  (
    'Time already spent',
    'Maya’s plan depended on a new store opening this month. The company has just announced a delay.\n\n'
        'Maya wants those hours to count for something.',
    ['1 hour', '4 hours', '8 hours'],
  ),
  (
    'Trying to get back to even',
    'Ravi has just lost ₹100. He’s thinking about taking a bigger position to win it back. Compare what happens if the price falls another ₹4 per share, before costs.\n\n'
        'Ravi wants to undo yesterday’s loss in one go.',
    ['10 shares', '20 shares', '40 shares'],
  ),
];

class _StoryDeck extends StatefulWidget {
  const _StoryDeck({super.key, this.myths = false});

  final bool myths;

  @override
  State<_StoryDeck> createState() => _StoryDeckState();
}

class _StoryDeckState extends State<_StoryDeck> {
  late final _variants = <int, int>{
    for (var i = 0; i < _stories.length; i++)
      i: LabMemory.read(context, 'story.$i', 0).clamp(0, 2),
  };
  late int _index = LabMemory.read(context, 'index', 0).clamp(0, _count - 1);
  late bool _revealed = LabMemory.read(context, 'revealed.$_index', false);

  int get _count => widget.myths ? _myths.length : _stories.length;

  void _move(int direction) {
    final next = _index + direction;
    if (next < 0 || next >= _count) return;
    setState(() {
      _index = next;
      _revealed = LabMemory.read(context, "revealed.$_index", false);
      LabMemory.save(context, "index", _index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final title = widget.myths ? _myths[_index].$1 : _stories[_index].$1;
    final intro = widget.myths ? _myths[_index].$2 : _stories[_index].$2;
    final variant = _variants[_index] ?? 0;
    final c = LearnColors.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    const scenes = [
      'gap_stop',
      'volume',
      'small_sample',
      'trading_day',
      'leverage_lots',
    ];
    const gallery = [
      'potential_return',
      'gap_stop',
      'loss_recovery',
      'cost_drag',
      'small_sample',
      'scams',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              tooltip: widget.myths ? 'Previous claim' : 'Previous story',
              onPressed: _index == 0 ? null : () => _move(-1),
              icon: const AyreIcon(AyreGlyph.back),
            ),
            AyreText(
              '${widget.myths ? 'Claim' : 'Story'} ${_index + 1} of $_count',
              style: AppTypo.meta(t),
            ),
            IconButton(
              tooltip: widget.myths ? 'Next claim' : 'Next story',
              onPressed: _index == _count - 1 ? null : () => _move(1),
              icon: const AyreIcon(AyreGlyph.forward),
            ),
          ],
        ),
        Text(
          widget.myths
              ? 'Tap the claim to reveal the answer.'
              : 'Choose a response to compare outcomes.',
          style: c.meta,
        ),
        const SizedBox(height: 8),
        SwipeStack(
          key: ValueKey(_index),
          onPrevious: _index == 0 ? null : () => _move(-1),
          onNext: _index == _count - 1 ? null : () => _move(1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                header: true,
                child: AyreText(title, style: AppTypo.sectionTitle(t)),
              ),
              const SizedBox(height: AppSpace.s13),
              if (widget.myths)
                Material(
                  color: c.tint('psychology'),
                  borderRadius: AppShape.field,
                  child: InkWell(
                    borderRadius: AppShape.field,
                    onTap: () {
                      setState(() => _revealed = !_revealed);
                      LabMemory.save(context, 'revealed.$_index', _revealed);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: AnimatedSwitcher(
                        duration: reduced
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(
                              scale: Tween(
                                begin: .93,
                                end: 1.0,
                              ).animate(animation),
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child: Column(
                          key: ValueKey((_index, _revealed)),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 10,
                          children: [
                            AyreText(
                              _revealed
                                  ? (_myths[_index].$4 ? 'Fact' : 'Myth')
                                  : 'Myth or fact?',
                              style: c.label,
                            ),
                            if (!_revealed)
                              SizedBox(
                                height: 88,
                                child: LearnArt(
                                  subject: 'psychology',
                                  concept: gallery[_index],
                                  compact: true,
                                ),
                              ),
                            if (_revealed) AyreText(intro, style: c.label),
                            Semantics(
                              liveRegion: true,
                              child: AyreText(
                                _revealed ? _myths[_index].$3 : intro,
                                style: _revealed ? c.reading : c.sectionTitle,
                              ),
                            ),
                            Text(
                              _revealed ? 'Show the claim' : 'See why',
                              style: c.label,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else ...[
                SizedBox(
                  height: 90,
                  child: LearnArt(
                    subject: 'psychology',
                    concept: scenes[_index],
                  ),
                ),
                AyreText(intro, style: c.reading),
                const SizedBox(height: 16),
                Text('Compare what happens', style: c.kicker),
                Wrap(
                  spacing: AppSpace.xs,
                  runSpacing: AppSpace.xxs,
                  children: [
                    for (final (i, label) in _stories[_index].$3.indexed)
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
                const SizedBox(height: AppSpace.s13),
                Semantics(
                  liveRegion: true,
                  child: AnimatedSwitcher(
                    duration: reduced
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    child: _Consequences(
                      key: ValueKey(variant),
                      story: _index,
                      variant: variant,
                    ),
                  ),
                ),
              ],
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
              value: 100.0,
              display: '↓ −₹100',
              color: colors.muted,
            ),
            (
              label: 'New loss',
              value: loss.toDouble(),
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
        Wrap(
          spacing: 6,
          runSpacing: 6,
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
