part of 'reading_illustrations.dart';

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
          continuous
              ? 'Active in every year from FY22 to FY26'
              : 'Traders active in the selected year',
          style: c.label,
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
                painter: _StudyDots(
                  seriesColor(_selected),
                  c.muted,
                  count,
                  total,
                ),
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
  bool shouldRepaint(_Stacks old) => old.count != count || old.c != c;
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
          child: AppMotion.resize(
            context,
            duration: AppMotion.controlChange,
            curve: AppMotion.ease,
            alignment: Alignment.topCenter,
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
      final center =
          origin +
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
