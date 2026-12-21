import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import 'lab_memory.dart';
import 'learn_art.dart';
import 'learn_design.dart';
import 'learning_catalog.dart';
import 'learning_repository.dart';
import 'lesson_stage.dart';

/// The first card doubles as an optional check. A guess is private to this
/// view. Only the reveal state persists when the reader changes layouts.
class PredictionPrompt extends StatefulWidget {
  const PredictionPrompt({super.key, required this.lesson});
  final Lesson lesson;

  @override
  State<PredictionPrompt> createState() => _PredictionPromptState();
}

class _PredictionPromptState extends State<PredictionPrompt> {
  late bool _revealed = LabMemory.read(context, 'revealed', false);
  int? _choice;

  void _reveal([int? choice]) {
    setState(() {
      _choice = choice;
      _revealed = !_revealed;
    });
    LabMemory.save(context, 'revealed', _revealed);
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.lesson.questions.firstOrNull;
    if (question == null) return const SizedBox.shrink();
    final c = LearnColors.of(context);
    return LearnCanvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          AyreText(question.prompt, style: c.label),
          if (!_revealed)
            for (final (i, option) in question.options.indexed)
              FilledButton(
                style: FilledButton.styleFrom(
                  foregroundColor: c.ink,
                  backgroundColor: c.track,
                  minimumSize: const Size(48, 48),
                  alignment: AlignmentDirectional.centerStart,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppShape.field,
                  ),
                ).copyWith(side: c.optionFocus()),
                onPressed: () => _reveal(i),
                child: Row(
                  children: [
                    Text(
                      String.fromCharCode(65 + i),
                      style: c.label.copyWith(color: c.forest),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: AyreText(option, style: c.reading)),
                  ],
                ),
              )
          else
            Entrance(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    if (_choice case final choice?)
                      AyreText('Your choice · ${question.options[choice]}', style: c.meta),
                    AyreText(
                      'Answer · ${question.options[question.answer]}',
                      style: c.label.copyWith(color: c.forest),
                    ),
                    AyreText(question.explanation, style: c.reading),
                  ],
                ),
              ),
            ),
          TextButton.icon(
            icon: AyreIcon(
              _revealed ? AyreGlyph.refresh : AyreGlyph.insights,
              color: c.forest,
            ),
            onPressed: () => _reveal(),
            label: Text(_revealed ? 'Try again' : 'Reveal the answer'),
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
  static (String, String, String)? sceneFor(String key) {
    final scene = switch (key) {
      'liquidity' => (
        'You want to buy 30 shares. Sellers are offering 10 shares at ₹100 and 20 shares at ₹102.',
        'Buy all 30 shares',
      ),
      'index_investing' => (
        'You put in ₹500 each time. The price per unit falls from ₹25 to ₹20.',
        'Compare the two purchases',
      ),
      'research_limits' => (
        'You expect sales of ₹1,000. Then a customer cancels a ₹200 order.',
        'Remove the order',
      ),
      'disclosures' => (
        'A research analyst forecasts rising sales at a bakery. That same bakery also paid the analyst ₹5,000 for other work.',
        'Look at the relationship',
      ),
      'personal_results' => (
        'The report says the entry price was ₹100, but you paid ₹105. Both the report and you sell at ₹110.',
        'Compare gains before costs',
      ),
      'annualised' => (
        "You start with ₹1,000. It grows 10% each year, and you leave the first year's gain invested.",
        'Move ahead two years',
      ),
      'correlation' => (
        'Two shares each start at ₹100. One gains ₹5 and the other loses ₹5.',
        'Combine the two prices',
      ),
      'fundamentals' => (
        'Profit rose from ₹100 to ₹120. The share price started at ₹100 and ended at ₹90.',
        'Compare the changes',
      ),
      'cash_flow' => (
        'You send a café a bill for ₹100 today, and it will pay next month. You pay ₹60 for supplies now.',
        'Look in the till',
      ),
      'confirmation_bias' => (
        'Your favourite company sold ₹100 more this month. A footnote says its costs rose by ₹120.',
        'Include the footnote',
      ),
      'outcome_bias' => (
        'You bought at ₹100 after hearing a rumour. You sold at ₹110 before anyone had checked whether the story was true.',
        'Separate evidence from result',
      ),
      'survivorship' => (
        '60 shops each earn ₹10. Another 40 shops close after losing ₹20 each.',
        'Bring back the closed shops',
      ),
      'moneyness' => (
        'The right to buy a share for ₹100 costs ₹12. The share is trading at ₹108.',
        'Split the premium',
      ),
      'implied_volatility' => (
        'A share stays at ₹100 through an announcement. As the announcement passes, the uncertainty about the news fades.',
        'See the new premium',
      ),
      'contract_settlement' => (
        'Compare two ways a contract can end. You can take 20 shares at ₹100 each, or you can be paid a cash difference of ₹5 per unit.',
        'Compare settlement amounts',
      ),
      'impersonation' => (
        'The message says: “Your renewal is due today. Pay ₹500 using this new link.” It shows a logo you know.',
        'Check with the official provider',
      ),
      'performance_claims' => (
        'A screenshot shows three gains of ₹20 each. The full record also lists a loss of ₹80.',
        'Put the missing loss back',
      ),
      _ => null,
    };
    if (scene == null) return null;
    final guide = guides.firstWhere((item) => item.key == key);
    return (scene.$1, scene.$2, guide.activity);
  }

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
      'shares' => ('Total shares in the company', 100, 500, 50, false),
      'exchange' => ('Your bid', 97, 103, 1, true),
      'demat' => ('Shares filled', 0, 3, 1, false),
      'volume' => ("Monday's volume", 100, 1000, 100, false),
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
          'You own ${(200 / n).toStringAsFixed(2)}% of the bakery.',
          'Your shares',
          2,
          'Shares in all',
          n,
        ),
        'exchange' => (
          n < 101
              ? "Your bid is ₹${101 - n} short of the seller's price, so your order waits."
              : 'Your order is matched at ₹101 with the seller who was waiting.',
          'Your bid',
          n,
          'Lowest ask',
          101,
        ),
        'demat' => (
          'You pay ₹${n * 50} before fees, and $n '
          '${n == 1 ? 'share reaches' : 'shares reach'} you after settlement.',
          'Shares ordered',
          3,
          'Shares matched',
          n,
        ),
        'volume' => (
          n > 200
              ? 'Monday is busier. Tuesday has the wider price range.'
              : n < 200
              ? 'Tuesday has the higher volume and the wider price range.'
              : 'Both days have the same volume, but different price ranges.',
          'Monday shares',
          n,
          'Tuesday shares',
          200,
        ),
        'results' => (
          'Profit is ₹${1200 - n} on ₹1,200 of sales.',
          'Profit in the same quarter last year',
          100,
          'Profit this quarter',
          1200 - n,
        ),
        'revenue' => (
          '₹${1000 - n} is left over, which is a profit margin of ${(1000 - n) ~/ 10}%.',
          'Revenue',
          1000,
          'Costs',
          n,
        ),
        'balance_sheet' => (
          'On paper, ₹${1000 - n} belongs to the owners.',
          'Assets',
          1000,
          'Liabilities',
          n,
        ),
        'pe' => (
          'The P/E is ${(200 / n).toStringAsFixed(1)}×. That means the share costs ${(200 / n).toStringAsFixed(1)} times its yearly profit per share.',
          'Share price',
          200,
          'Profit per share',
          n,
        ),
        'roe' => (
          'ROE is ${(6000 / n).toStringAsFixed(1)}%.',
          'Profit',
          60,
          'Average equity',
          n,
        ),
        'debt' => (
          'Interest coverage is ${(n / 10).toStringAsFixed(1)}×. That means the profit covers the interest that many times.',
          'Profit before interest and tax',
          n,
          'Interest',
          10,
        ),
        'absolute_return' => (
          '₹50 is ${(5000 / n).toStringAsFixed(1)}% of ₹$n.',
          'Starting amount',
          n,
          'Gain',
          50,
        ),
        _ => (
          "If you're long, meaning you bought the share, your result is ${signedLabMoney(n - 100)}. If you're short, meaning you sold it first, your result is ${signedLabMoney(100 - n)}.",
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
            child: AyreText(headline, style: c.sectionTitle),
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
                  display: g.key == 'absolute_return' ? signedLabMoney(b) : display(b),
                  color: g.key == 'absolute_return' ? c.gain : c.gold,
                ),
              ],
            ),
          if (g.key == 'volume')
            AyreText(
              'On Monday the price ranged from ₹99 to ₹101. On Tuesday it ranged from ₹94 to ₹106.',
              style: c.meta,
            ),
          if (g.key == 'results')
            AyreText(
              "A year ago, ₹1,000 of sales left ₹100 after ₹900 of costs. Move this year's costs to see when profit catches up.",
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
        Text('Make a prediction (optional)', style: c.meta.copyWith(color: c.forest)),
        AyreText(situation, style: c.reading),
        AyreText(g.prediction, style: c.label),
        if (!_open)
          SizedBox(
            height: 104,
            child: LearnArt(
              subject:
                  LearningScope.catalogueOf(context).find(g.key)?.subject.id ??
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
                  child: AyreText(result, style: c.reading),
                ),
              ],
            ),
          ),
        TextButton(
          onPressed: () {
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
        AyreText(
          'You hold 2 of the $count shares. Each dot is one share.',
          style: c.label,
        ),
        RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: count.toDouble()),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.expand,
            curve: AppMotion.ease,
            builder: (_, value, _) => SizedBox(
              height: 168,
              child: CustomPaint(
                painter: _OwnershipDots(value.round(), c.forest, c.muted),
              ),
            ),
          ),
        ),
        AyreText(
          "The first two dots stay filled in. They're yours, even as the bakery issues more shares and your slice gets smaller.",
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
        AyreText(
          "Your bid, the most you're willing to pay, is ₹$bid. The lowest ask, the least any seller will accept, is ₹101.",
          style: c.label,
        ),
        for (final (label, price, color) in [
          ('Your limit', bid, c.forest),
          ('Waiting seller', 101, c.gold),
        ]) ...[
          AyreText(label, style: c.meta),
          ExcludeSemantics(
            child: Row(
              children: [
                for (var tick = 97; tick <= 103; tick++)
                  Expanded(
                    child: Container(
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
                        child: AnimatedScale(
                          scale: tick == price ? 1 : .96,
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : AppMotion.buttonPress,
                          curve: AppMotion.ease,
                          child: AyreText(
                            '$tick',
                            style: c.label.copyWith(
                              color: tick == price ? c.paper : c.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        AyreText(
          bid >= 101
              ? 'The seller was waiting at ₹101. That price works for your limit.'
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
        AyreText('You ordered three shares at ₹50 each.', style: c.label),
        ExcludeSemantics(
          child: Row(
            spacing: 8,
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Container(
                    height: 66,
                    decoration: BoxDecoration(
                      borderRadius: AppShape.field,
                      color: i < matched ? c.sage : c.surface,
                      border: Border.all(
                        color: i < matched ? c.forest : c.line,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedScale(
                      scale: i < matched ? 1.06 : 1,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : AppMotion.controlChange,
                      curve: AppMotion.ease,
                      child: AyreIcon(
                        i < matched ? AyreGlyph.check : AyreGlyph.history,
                        color: i < matched ? c.forest : c.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        AyreText(
          '$matched of your shares ${matched == 1 ? 'has' : 'have'} been matched, '
          'and ${3 - matched} ${matched == 2 ? 'is' : 'are'} still waiting. '
          'Only matched shares can reach your demat account.',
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
        AyreText(
          debt
              ? 'Total assets: ₹1,000'
              : 'Total revenue (the money from sales): ₹1,000',
          style: c.label,
        ),
        ClipRRect(
          borderRadius: AppShape.field,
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
                child: AyreText('$label: ${labMoney(value)}', style: c.label),
              ),
            ],
          ),
      ],
    );
  }
}
