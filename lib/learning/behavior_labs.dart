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
    'A 10% gap between the entry price and the planned exit price tells you the size of a move. '
        'The price could also stay flat or fall.',
    false,
  ),
  (
    'Stop orders',
    '“My order will fill exactly at the stop.”',
    'A stop can trigger at ₹90 and a market order might fill at ₹88. '
        'The next available price matters. A stop-limit order may go unfilled.',
    false,
  ),
  (
    'Loss and recovery',
    '“Even after a 50% rise, I can still be behind after losing half.”',
    '₹100 falls to ₹50. A 50% rise now adds ₹25, leaving ₹75. '
        'Getting from ₹50 back to ₹100 takes a 100% rise.',
    true,
  ),
  (
    'Costs',
    '“A winning trade before costs can lose money after charges.”',
    'A ₹12 gain before costs becomes a ₹3 loss if charges total ₹15.',
    true,
  ),
  (
    'Winning streaks',
    '“Two wins make the third one more likely.”',
    'In a model where each result is independent, the chances stay the same '
        'after each win. A short streak alone tells us little about real odds.',
    false,
  ),
  (
    'Guaranteed claims',
    '“The message says guaranteed, so there’s no risk.”',
    'A promise in a group chat is easy to make. Even a real registration '
        'number can be copied into a fake message.',
    false,
  ),
];

const _stories = [
  (
    'The stop is getting close',
    'Asha’s example starts at ₹100 with a stop at ₹95. At ₹97, '
        'the stop is just ₹2 away.',
    ['Original plan', 'Move to ₹90', 'Remove stop'],
  ),
  (
    'A chat fills with tips',
    'Dev sees a claim that a company has won a big order. More messages '
        'arrive, each forwarding the same post.',
    ['1 message', '6 messages', '18 messages'],
  ),
  (
    'The last two went well',
    'Noor looks at the last two entries in a ten-entry journal. Both are wins.',
    ['Last two', 'Last five', 'All ten'],
  ),
  (
    'Time already spent',
    'Maya’s plan depended on a new store opening this month. The company '
        'has just announced a delay.',
    ['1 hour', '4 hours', '8 hours'],
  ),
  (
    'Trying to get back to even',
    'Ravi has just lost ₹100. He considers a bigger position to recover it. '
        'Compare another ₹4 fall per share before costs.',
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
    const feelings = [
      'Asha wants to avoid admitting a loss.',
      'Dev worries he will be left behind.',
      'Noor’s recent wins make the next one seem certain.',
      'Maya wants those hours to count.',
      'Ravi wants to undo yesterday’s loss in one go.',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.myths
              ? 'Tap to reveal. Swipe to change cards.'
              : 'Pick a response, then swipe for another story.',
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
                child: Text(title, style: AppTypo.sectionTitle(t)),
              ),
              const SizedBox(height: AppSpace.s13),
              if (widget.myths)
                Material(
                  color: c.sage,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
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
                            Text(
                              _revealed
                                  ? (_myths[_index].$4 ? 'Fact' : 'Myth')
                                  : 'Myth or fact?',
                              style: c.label,
                            ),
                            SizedBox(
                              height: 98,
                              child: LearnArt(
                                subject: 'psychology',
                                concept: gallery[_index],
                              ),
                            ),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _revealed ? _myths[_index].$3 : intro,
                                style: _revealed ? c.reading : c.title(23),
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
                Text(intro, style: c.reading),
                const SizedBox(height: 12),
                Text(feelings[_index], style: c.title(21)),
                const SizedBox(height: 16),
                Text('Compare what happens', style: c.meta),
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
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              tooltip: 'Previous',
              onPressed: _index == 0 ? null : () => _move(-1),
              icon: const AyreIcon(AyreGlyph.back),
            ),
            Text(
              '${widget.myths ? 'Claim' : 'Story'} ${_index + 1} of $_count',
              style: AppTypo.meta(t),
            ),
            IconButton(
              tooltip: 'Next',
              onPressed: _index == _count - 1 ? null : () => _move(1),
              icon: const AyreIcon(AyreGlyph.forward),
            ),
          ],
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
            Text(
              'Solid line · ₹100 to ₹97\n'
              '${stop == null ? 'No active stop' : 'Dashed line · stop at ₹$stop'}',
              style: AppTypo.meta(t),
            ),
          ],
        );
        result = stop == null
            ? 'No stop in the plan'
            : '₹${100 - stop} planned loss per share';
        explanation = switch (variant) {
          0 =>
            'At ₹95 the planned loss is ₹5. A gap could make the actual '
                'loss larger. Loss aversion can make a small loss feel hard to accept.',
          1 =>
            'At ₹90 the planned loss doubles to ₹10. The price is still ₹97. '
                'Moving the stop only changes the plan.',
          _ =>
            'A cancelled stop cannot trigger. A fall to ₹80 would mean a '
                '₹20 loss per share from entry, with further losses possible.',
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
            'Fear of missing out can make repetition feel like '
            'confirmation. Following the thread leads back to a single source.';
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
            'The last two wins are real in every view. Overconfidence '
            'can grow when the earlier losses are easy to forget.';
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
            'The ${hours == 1 ? 'hour' : '$hours hours'} already '
            'spent cannot be recovered. This is a sunk cost. The evidence '
            'for opening this month has changed.';
      default:
        final loss = [40, 80, 160][variant];
        visual = LearnBars(
          items: [
            (
              label: 'Earlier loss',
              value: 100.0,
              display: '−₹100',
              color: colors.muted,
            ),
            (
              label: 'New loss',
              value: loss.toDouble(),
              display: '−₹$loss',
              color: colors.loss,
            ),
          ],
        );
        result = '₹${100 + loss} combined loss';
        explanation =
            'The price move is the same in each example. The larger '
            'position magnifies the loss. Chasing a quick recovery is often '
            'called revenge trading.';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(result, style: AppTypo.sectionTitle(t)),
        const SizedBox(height: AppSpace.s13),
        visual,
        const SizedBox(height: AppSpace.xs),
        Text(explanation, style: AppTypo.reading(t)),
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
      'An analyst studies a company and publishes research. Readers with '
          'very different goals can receive the same report.',
    ),
    (
      AyreGlyph.mail,
      'Investment adviser',
      'Personal advice',
      'An adviser considers a client’s goals, finances and comfort with '
          'risk when giving individual advice.',
    ),
    (
      AyreGlyph.swap,
      'Stockbroker',
      'Orders on an exchange',
      'A broker routes a client’s order to an exchange. The broker may '
          'report a complete fill, a partial fill or no fill.',
    ),
    (
      AyreGlyph.instrument,
      'Portfolio manager',
      'Portfolio services',
      'The agreement sets out how the client’s investments are managed '
          'and who makes decisions.',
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
              Text(_services[_selected].$2, style: colors.label),
              AyreIcon(AyreGlyph.down, color: colors.muted),
              Text(
                _services[_selected].$3,
                style: colors.title(22),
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
              Text(_services[_selected].$4, style: colors.reading),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'One firm may offer several services. Check the role and registration for each one.',
          style: colors.meta,
        ),
      ],
    );
  }
}
