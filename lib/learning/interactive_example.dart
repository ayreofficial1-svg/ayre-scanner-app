import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import 'lab_memory.dart';
import 'learn_art.dart';
import 'learn_design.dart';
import 'learning_catalog.dart';
import 'learning_repository.dart';
import 'lesson_stage.dart';

/// A recall prompt has no choices, grade or completion requirement.
/// Only the reveal state is retained. Guesses are never sent to a service.
class PredictionPrompt extends StatefulWidget {
  const PredictionPrompt({super.key, required this.lesson});
  final Lesson lesson;

  @override
  State<PredictionPrompt> createState() => _PredictionPromptState();
}

class _PredictionPromptState extends State<PredictionPrompt> {
  late bool _revealed = LabMemory.read(context, 'revealed', false);

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final question = lesson.questions.firstOrNull;
    if (question == null) return const SizedBox.shrink();
    final c = LearnColors.of(context);
    return LearnCanvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text('Make a prediction · Optional', style: c.meta),
          Text(question.prompt, style: c.label),
          if (_revealed)
            Entrance(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(question.options[question.answer], style: c.title(21)),
                    Text(question.explanation, style: c.reading),
                  ],
                ),
              ),
            ),
          TextButton.icon(
            icon: AyreIcon(
              _revealed ? AyreGlyph.refresh : AyreGlyph.insights,
              color: c.forest,
            ),
            onPressed: () {
              setState(() => _revealed = !_revealed);
              LabMemory.save(context, 'revealed', _revealed);
              if (!MediaQuery.disableAnimationsOf(context)) {
                HapticFeedback.selectionClick();
              }
            },
            label: Text(_revealed ? 'Hide the answer' : 'Reveal and see why'),
          ),
        ],
      ),
    );
  }
}

/// Small numerical experiments complement the full simulators. Each one
/// varies just one quantity while the reference amount stays fixed.
class InteractiveExample extends StatefulWidget {
  const InteractiveExample({super.key, required this.guide});
  final Guide guide;

  // Give the learner the information needed to make a prediction before
  // revealing its consequence. The next step works through the arithmetic.
  static (String, String, String)? sceneFor(String key) => switch (key) {
    'liquidity' => (
      'You want 30 shares. Sellers offer 10 at ₹100 and 20 at ₹102.',
      'Match all 30 shares',
      'Only the first ten cost ₹100 each. The rest lift the average price to about ₹101.33.',
    ),
    'index_investing' => (
      'You put in ₹500 each time. The unit price falls from ₹25 to ₹20.',
      'Compare the two purchases',
      'You get five extra units the second time. Each one costs ₹5 less.',
    ),
    'research_limits' => (
      'Expected sales are ₹1,000. A customer cancels a ₹200 order.',
      'Remove the order',
      'That leaves ₹800 if the rest of the orders hold. The old forecast assumed this customer would pay.',
    ),
    'disclosures' => (
      'A firm forecasts rising sales at a bakery. The bakery also paid that firm ₹5,000 for other work.',
      'Inspect the relationship',
      'The payment gives the firm a possible conflict of interest. You still need evidence for the sales forecast.',
    ),
    'personal_results' => (
      'The report starts at ₹100. You pay ₹105. Both sales take place at ₹110.',
      'Compare gains before costs',
      'You earn ₹5 on ₹105. The report shows ₹10 on ₹100. Both the gain and the starting amount changed.',
    ),
    'annualised' => (
      'You start with ₹1,000. It grows 10% each year and you keep the first year’s gain invested.',
      'Advance two years',
      'Year two starts with ₹100 more. That extra ₹100 earns another ₹10.',
    ),
    'correlation' => (
      'Two shares start at ₹100 each. One gains ₹5 and the other loses ₹5.',
      'Combine the two prices',
      '₹105 and ₹95 still add up to ₹200. One day tells you little about how often they move together.',
    ),
    'fundamentals' => (
      'Profit rose from ₹100 to ₹120. The share started at ₹100 and ended at ₹90.',
      'Compare the changes',
      'Profit rose while the price fell. Buyers may have expected even higher earnings.',
    ),
    'cash_flow' => (
      'You bill a café ₹100 today. It pays next month. You pay ₹60 for supplies now.',
      'Look in the till',
      'Cash falls ₹60 today, even with a ₹40 profit on paper. The café still owes you the money.',
    ),
    'confirmation_bias' => (
      'Your favourite company sold ₹100 more this month. A footnote says costs rose ₹120.',
      'Include the footnote',
      'Profit fell ₹20. Reading just the sales headline would have supported the story you wanted to believe.',
    ),
    'outcome_bias' => (
      'You paid ₹100 after hearing a rumour. You sold for ₹110 before anyone verified the story.',
      'Separate evidence from result',
      'The sale confirms a gain. The price could have risen for many reasons, so the rumour still needs a source.',
    ),
    'survivorship' => (
      '60 shops earn ₹10 each. Another 40 close after losing ₹20 each.',
      'Bring back the closed shops',
      'The open shops made ₹600. The closed shops lost ₹800. Together they lost ₹200.',
    ),
    'moneyness' => (
      'The right to buy a share for ₹100 costs ₹12. The share trades at ₹108.',
      'Split the premium',
      'The price difference accounts for ₹8. The other ₹4 reflects the time still left.',
    ),
    'implied_volatility' => (
      'A share stays at ₹100 through an announcement. Uncertainty about the news fades.',
      'See the new premium',
      'The option fell ₹3 even though the share stood still. Buyers may now expect a smaller move.',
    ),
    'contract_settlement' => (
      'Compare taking 20 shares at ₹100 each with paying a cash difference of ₹5 per unit.',
      'Compare settlement amounts',
      'Delivery requires ₹2,000 for the shares. The cash difference alone is ₹100. The contract sets which applies.',
    ),
    'impersonation' => (
      '“Your renewal is due today. Pay ₹500 using this new link.” The message shows a familiar logo.',
      'Check with the official provider',
      'The provider confirms nothing is due. Anyone can copy a logo. Use contact details you find independently.',
    ),
    'performance_claims' => (
      'A screenshot shows three gains of ₹20 each. The full record also lists a loss of ₹80.',
      'Restore the missing loss',
      'The displayed ₹60 gain becomes a ₹20 loss before costs when you include all four trades.',
    ),
    _ => null,
  };

  @override
  State<InteractiveExample> createState() => _InteractiveExampleState();
}

class _InteractiveExampleState extends State<InteractiveExample> {
  late double _position = LabMemory.read(
    context,
    'position',
    switch (widget.guide.key) {
      'shares' => 100.0,
      'exchange' => 99.0,
      'demat' => 2.0,
      'volume' => 800.0,
      'results' => 1140.0,
      'revenue' => 850.0,
      'balance_sheet' => 400.0,
      'pe' => 10.0,
      'roe' => 600.0,
      'debt' => 30.0,
      'absolute_return' => 500.0,
      'long_short' => 100.0,
      _ => 0.0,
    },
  );
  late bool _open = LabMemory.read(context, 'open', false);

  @override
  Widget build(BuildContext context) {
    final g = widget.guide;
    final c = LearnColors.of(context);
    final experiment = switch (g.key) {
      'shares' => ('Total shares', 100, 500, 50, false),
      'exchange' => ('Your bid', 97, 103, 1, true),
      'demat' => ('Shares filled', 0, 3, 1, false),
      'volume' => ('Monday volume', 100, 1000, 100, false),
      'results' => ('Costs this quarter', 900, 1200, 20, true),
      'revenue' => ('Costs and tax', 500, 1000, 50, true),
      'balance_sheet' => ('What the bakery owes', 0, 1000, 50, true),
      'pe' => ('Yearly profit per share', 5, 25, 1, true),
      'roe' => ('Average equity', 200, 800, 50, true),
      'debt' => ('Profit before interest and tax', 0, 50, 5, true),
      'absolute_return' => ('Starting amount', 100, 1000, 50, true),
      'long_short' => ('Share price', 80, 120, 1, true),
      _ => null,
    };
    if (experiment != null) {
      final (title, min, max, step, money) = experiment;
      final n = _position.toInt().clamp(min, max);
      final (headline, first, a, second, b) = switch (g.key) {
        'shares' => (
          'You own ${(200 / n).toStringAsFixed(2)}% of the bakery',
          'Your shares',
          2,
          'Shares in all',
          n,
        ),
        'exchange' => (
          n < 101
              ? '₹${101 - n} apart · waiting'
              : 'Matched at ₹101 with the waiting seller',
          'Your bid',
          n,
          'Lowest ask',
          101,
        ),
        'demat' => (
          '₹${n * 50} paid before fees · $n delivered after settlement',
          'Shares ordered',
          3,
          'Shares matched',
          n,
        ),
        'volume' => (
          n > 200
              ? 'Monday is busier. Tuesday has the wider price range.'
              : n < 200
              ? 'Tuesday has higher volume and the wider price range.'
              : 'Equal volume, different price ranges',
          'Monday shares',
          n,
          'Tuesday shares',
          200,
        ),
        'results' => (
          '₹${1200 - n} profit on ₹1,200 sales',
          'Profit in the same quarter last year',
          100,
          'This quarter profit',
          1200 - n,
        ),
        'revenue' => (
          '₹${1000 - n} left · ${(1000 - n) ~/ 10}% margin',
          'Revenue',
          1000,
          'Costs',
          n,
        ),
        'balance_sheet' => (
          '₹${1000 - n} belongs to owners on paper',
          'Assets',
          1000,
          'Liabilities',
          n,
        ),
        'pe' => (
          'P/E of ${(200 / n).toStringAsFixed(1)}×',
          'Share price',
          200,
          'Profit per share',
          n,
        ),
        'roe' => (
          'ROE of ${(6000 / n).toStringAsFixed(1)}%',
          'Profit',
          60,
          'Average equity',
          n,
        ),
        'debt' => (
          'Interest coverage of ${(n / 10).toStringAsFixed(1)}×',
          'Profit before interest and tax',
          n,
          'Interest',
          10,
        ),
        'absolute_return' => (
          '₹50 is ${(5000 / n).toStringAsFixed(1)}% of ₹$n',
          'Starting amount',
          n,
          'Gain',
          50,
        ),
        _ => (
          'Long ${labMoney(n - 100)}   ·   Short ${labMoney(100 - n)}',
          'Opening price',
          100,
          'Current price',
          n,
        ),
      };
      String display(num v) => money ? labMoney(v) : '${v.toInt()}';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 15,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(headline, style: c.title(22)),
          ),
          if (g.key == 'exchange')
            _BidAndAsk(bid: n)
          else if (g.key == 'shares')
            _ShareGrid(count: n)
          else if (g.key == 'demat')
            _Delivery(matched: n)
          else if (g.key == 'balance_sheet' || g.key == 'revenue')
            _Breakdown(amount: n, debt: g.key == 'balance_sheet')
          else
            LearnBars(
              items: [
                (
                  label: first,
                  value: a.toDouble(),
                  display: display(a),
                  color: c.forest,
                ),
                (
                  label: second,
                  value: b.toDouble(),
                  display: display(b),
                  color: c.gold,
                ),
              ],
            ),
          if (g.key == 'volume')
            Text(
              'Monday spans ₹99–₹101. Tuesday spans ₹94–₹106.',
              style: c.meta,
            ),
          if (g.key == 'results')
            Text(
              'A year ago, ₹1,000 in sales left ₹100 after costs of ₹900. Move this year’s costs to see when profit catches up.',
              style: c.meta,
            ),
          AyreSlider(
            title: title,
            value: n.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            step: step.toDouble(),
            format: display,
            onChanged: (value) {
              setState(() => _position = value);
              LabMemory.save(context, 'position', value);
            },
          ),
        ],
      );
    }

    final pair = g.pair;
    final (situation, action, result) =
        InteractiveExample.sceneFor(g.key) ?? (g.hook, 'Show me why', g.simple);
    String amount(double value, String unit) => unit == '₹'
        ? labMoney(value)
        : '${value.toStringAsFixed(value % 1 == 0 ? 0 : 2)}$unit';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Make a prediction · Optional', style: c.meta),
        Text(situation, style: c.reading),
        Text(g.prediction ?? g.title, style: c.label),
        if (!_open)
          SizedBox(
            height: 120,
            child: LearnArt(
              subject:
                  LearningScope.of(context).find(g.key)?.subject.id ??
                  'library',
              concept: g.key,
            ),
          ),
        if (_open)
          Entrance(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                if (pair != null)
                  LearnBars(
                    items: [
                      (
                        label: pair.first,
                        value: pair.a,
                        display: amount(pair.a, pair.unit),
                        color: c.forest,
                      ),
                      (
                        label: pair.second,
                        value: pair.b,
                        display: amount(pair.b, pair.unit),
                        color: c.gold,
                      ),
                    ],
                  ),
                Semantics(
                  liveRegion: true,
                  child: Text(result, style: c.reading),
                ),
              ],
            ),
          ),
        TextButton(
          onPressed: () {
            if (!MediaQuery.disableAnimationsOf(context)) {
              HapticFeedback.selectionClick();
            }
            setState(() => _open = !_open);
            LabMemory.save(context, 'open', _open);
          },
          child: Text(_open ? 'Back to the situation' : action),
        ),
      ],
    );
  }
}

class _ShareGrid extends StatelessWidget {
  const _ShareGrid({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          'You hold two of the $count shares. Each dot is one share.',
          style: c.label,
        ),
        RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: count.toDouble()),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 280),
            builder: (_, value, _) => SizedBox(
              height: 168,
              child: CustomPaint(
                painter: _OwnershipDots(value.round(), c.forest, c.muted),
              ),
            ),
          ),
        ),
        Text(
          'The first two dots stay filled as the bakery issues more shares.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _OwnershipDots extends CustomPainter {
  const _OwnershipDots(this.count, this.owned, this.other);
  final int count;
  final Color owned;
  final Color other;

  @override
  void paint(Canvas canvas, Size size) {
    const columns = 25;
    const rows = 20;
    final side = (size.width / columns).clamp(0.0, size.height / rows);
    if (side <= 0) return;
    final inset = (size.width - columns * side) / 2;
    final top = (size.height - (count / columns).ceil() * side) / 2;
    final ours = Paint()..color = owned;
    final rest = Paint()
      ..color = other
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < count; i++) {
      final point = Offset(
        inset + (i % columns + .5) * side,
        top + (i ~/ columns + .5) * side,
      );
      canvas.drawCircle(point, side * .36, i < 2 ? ours : rest);
    }
  }

  @override
  bool shouldRepaint(_OwnershipDots old) =>
      count != old.count || owned != old.owned || other != old.other;
}

class _BidAndAsk extends StatelessWidget {
  const _BidAndAsk({required this.bid});
  final int bid;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text('Your bid is ₹$bid. The lowest ask is ₹101.', style: c.label),
        for (final (label, price, color) in [
          ('Your limit', bid, c.forest),
          ('Waiting seller', 101, c.gold),
        ]) ...[
          Text(label, style: c.meta),
          ExcludeSemantics(
            child: Row(
              children: [
                for (var tick = 97; tick <= 103; tick++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: tick == price ? color : c.surface,
                        border: Border.all(
                          color: tick == 101 ? c.gold : c.line,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$tick',
                          style: c.label.copyWith(
                            color: tick == price ? c.paper : c.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        Text(
          bid >= 101
              ? 'The seller was waiting at ₹101. That price fits your limit.'
              : 'Your limit is below the price the seller will accept.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _Delivery extends StatelessWidget {
  const _Delivery({required this.matched});
  final int matched;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text('You ordered three shares at ₹50 each.', style: c.label),
        ExcludeSemantics(
          child: Row(
            spacing: 8,
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 240),
                    height: 66,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: i < matched ? c.sage : c.surface,
                      border: Border.all(
                        color: i < matched ? c.forest : c.line,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AyreIcon(
                      i < matched ? AyreGlyph.check : AyreGlyph.history,
                      color: i < matched ? c.forest : c.muted,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Text(
          '$matched matched · ${3 - matched} waiting. Only matched shares can reach your demat account.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.amount, required this.debt});
  final int amount;
  final bool debt;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(
          debt ? 'Total assets · ₹1,000' : 'Total revenue · ₹1,000',
          style: c.label,
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ColoredBox(
            color: c.forest,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: amount / 1000),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              builder: (_, fraction, _) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: fraction,
                child: ColoredBox(
                  color: c.gold,
                  child: const SizedBox(height: 32),
                ),
              ),
            ),
          ),
        ),
        for (final (label, value, color) in [
          (debt ? 'Liabilities' : 'Costs and tax', amount, c.gold),
          (debt ? 'Equity' : 'Profit', 1000 - amount, c.forest),
        ])
          Row(
            spacing: 10,
            children: [
              SizedBox.square(dimension: 12, child: ColoredBox(color: color)),
              Expanded(
                child: Text('$label · ${labMoney(value)}', style: c.label),
              ),
            ],
          ),
      ],
    );
  }
}
