import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/catalog/learning_catalog.dart';
import 'package:ayre_scanner/features/learning/labs/lab_memory.dart';
import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/labs/lesson_stage.dart';
import 'package:ayre_scanner/features/learning/practice/question_panel.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'worked_example.dart';

/// Keep a quick check available across reading modes in this lesson visit.
/// A fresh visit starts unanswered, even after the reader revealed it before.
class LessonQuickCheck extends StatefulWidget {
  const LessonQuickCheck({super.key, required this.lesson});
  final Lesson lesson;

  static QuestionResponse? responseOf(BuildContext context, Lesson lesson) =>
      PageStorage.maybeOf(context)
              ?.readState(context, identifier: (LessonQuickCheck, lesson))
          as QuestionResponse?;

  @override
  State<LessonQuickCheck> createState() => _LessonQuickCheckState();
}

class _LessonQuickCheckState extends State<LessonQuickCheck> {
  late QuestionResponse? _response = LessonQuickCheck.responseOf(
    context,
    widget.lesson,
  );

  void _respond(QuestionResponse? answer) {
    setState(() => _response = answer);
    PageStorage.maybeOf(context)?.writeState(
      context,
      answer,
      identifier: (LessonQuickCheck, widget.lesson),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.lesson.questions.firstOrNull;
    if (question == null) return const SizedBox.shrink();
    return QuestionPanel(
      question: question,
      response: _response,
      onAnswer: _respond,
      onRetry: () => _respond(null),
    );
  }
}

/// Small numerical experiments complement the full simulators. Each one
/// varies just one quantity while the reference amount stays fixed.
class InteractiveExample extends StatefulWidget {
  const InteractiveExample({super.key, required this.guide});
  final Guide guide;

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
      'volume' => ("Monday’s volume", 100, 1000, 100, false),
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
              ? "Your bid is ₹${101 - n} short of the seller’s price, so your order waits."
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
          'Monday · ₹99 to ₹101',
          n,
          'Tuesday · ₹94 to ₹106',
          200,
        ),
        'results' => (
          'Profit is ₹${1200 - n} on ₹1,200 of sales.',
          'Last year · same quarter',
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
          'P/E · ₹200 ÷ ₹$n = ${(200 / n).toStringAsFixed(1)}×',
          'Share price',
          200,
          'Annual profit per share',
          n,
        ),
        'roe' => (
          'ROE · ₹60 ÷ ₹$n × 100 = ${(6000 / n).toStringAsFixed(1)}%',
          'Profit for the year',
          60,
          'Average equity for the year',
          n,
        ),
        'debt' => (
          n < 10
              ? 'Interest coverage is ${(n / 10).toStringAsFixed(1)}×. Earnings fall ₹${10 - n} short of interest.'
              : 'Interest coverage is ${(n / 10).toStringAsFixed(1)}× (₹$n ÷ ₹10).',
          'Profit before interest and tax this year',
          n,
          'Interest this year',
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
          'Open at ₹100 · Close at ₹$n',
          'Long · Buy first',
          n - 100,
          'Short · Sell first',
          100 - n,
        ),
      };
      String display(num v) => money
          ? labMoney(v)
          : g.key == 'volume'
          ? '${v.toInt()} shares'
          : '${v.toInt()}';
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
          else if (g.key == 'long_short')
            LearnBars(
              scale: 20,
              signed: true,
              items: [
                for (final (label, change) in [(first, a), (second, b)])
                  (
                    label: label,
                    value: change.toDouble(),
                    display: signedLabMoney(change),
                    color: change < 0 ? c.loss : c.gain,
                  ),
              ],
            )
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
                  display: g.key == 'absolute_return'
                      ? signedLabMoney(b)
                      : display(b),
                  color: g.key == 'absolute_return' ? c.gain : c.gold,
                ),
              ],
            ),
          if (g.key == 'results')
            AyreText(
              "A year ago, ₹1,000 of sales left ₹100 after ₹900 of costs. Move this year’s costs to see when profit catches up.",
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

    final (situation, action) = g.scene ?? (g.hook, 'Show result');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        AyreText(situation, style: c.reading),
        AyreText(g.prediction, style: c.label),
        Semantics(
          expanded: _open,
          child: FilledButton.tonal(
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: c.forest,
              backgroundColor: c.sage,
              textStyle: c.label,
            ),
            onPressed: () {
              setState(() => _open = !_open);
              LabMemory.save(context, 'open', _open);
            },
            child: Text(
              _open ? 'Hide result' : action,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        if (_open)
          Semantics(
            container: true,
            liveRegion: true,
            child: WorkedExample(study: g.study, topic: g.key, embedded: true),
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
    return LayoutBuilder(
      builder: (context, bounds) {
        // Keep every share represented, grouping dots on smaller screens.
        final group = bounds.maxWidth < 220
            ? 10
            : bounds.maxWidth < 360
            ? 5
            : 2;
        final columns = math.max(1, (bounds.maxWidth / 16).floor());
        final dots = (count / group).ceil();
        final rows = (dots / columns).ceil();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            AyreText('You own 2 of $count shares.', style: c.label),
            SizedBox(
              height: rows * 16.0,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _OwnershipDots(
                    dots,
                    columns,
                    group,
                    c.forest,
                    c.muted,
                  ),
                ),
              ),
            ),
            AyreText(
              'Each dot represents $group shares. The filled part of the first '
              'dot shows your two shares.',
              style: c.meta,
            ),
          ],
        );
      },
    );
  }
}

class _OwnershipDots extends CustomPainter {
  const _OwnershipDots(
    this.count,
    this.columns,
    this.group,
    this.owned,
    this.other,
  );
  final int count;
  final int columns;
  final int group;
  final Color owned;
  final Color other;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = (count / columns).ceil();
    final side = math.min(size.width / columns, size.height / rows);
    if (side <= 0) return;
    final inset = (size.width - columns * side) / 2;
    final top = (size.height - rows * side) / 2;
    final ours = Paint()..color = owned;
    final rest = Paint()
      ..color = other
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < count; i++) {
      final point = Offset(
        inset + (i % columns + .5) * side,
        top + (i ~/ columns + .5) * side,
      );
      canvas.drawCircle(point, side * .36, rest);
      if (i == 0) {
        canvas.drawArc(
          Rect.fromCircle(center: point, radius: side * .36),
          -math.pi / 2,
          2 * math.pi * (2 / group),
          true,
          ours,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_OwnershipDots old) =>
      count != old.count ||
      columns != old.columns ||
      group != old.group ||
      owned != old.owned ||
      other != old.other;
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
          'Your limit is ₹$bid. The seller is asking ₹101.',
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
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: amount / 1000,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.gold,
                  border: amount > 0 && amount < 1000
                      ? BorderDirectional(
                          end: BorderSide(color: c.surface, width: 2),
                        )
                      : null,
                ),
                child: const SizedBox(height: 32),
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
