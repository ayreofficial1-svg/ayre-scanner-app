part of 'math_labs.dart';

class _SmallSampleLab extends StatefulWidget {
  const _SmallSampleLab();

  @override
  State<_SmallSampleLab> createState() => _SmallSampleLabState();
}

class _SmallSampleLabState extends State<_SmallSampleLab> {
  late List<List<bool>> _batches;
  late int _count;

  @override
  void initState() {
    super.initState();
    _count = LabMemory.read(context, 'count', 10) == 100 ? 100 : 10;
    _batches = _sample(LabMemory.read(context, 'seed', 46));
  }

  List<List<bool>> _sample(int seed) {
    final random = math.Random(seed);
    return List.generate(
      3,
      (_) => List.generate(100, (_) => random.nextBool()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final equity = [100.0];
    for (final head in _batches.first.take(_count)) {
      equity.add(equity.last + (head ? 1 : -1));
    }
    return LabColumn(
      children: [
        LearnPlayback(
          key: ValueKey((_batches, _count)),
          steps: _count,
          autoPlay: true,
          duration: Duration(seconds: _count == 10 ? 3 : 6),
          builder: (context, t) {
            final flips = (_count * t).round();
            final fraction = flips / _count;
            return LabColumn(
              children: [
                RiskResult(
                  'Batch 1 · starts with ₹100',
                  labMoney(equity[flips]),
                  roll: false,
                ),
                AyreText(
                  'Heads (●) adds ₹1 and tails (□) takes ₹1 away. A ring '
                  'marks the longest streak of the same side in a row.',
                  style: colors.meta,
                ),
                _CoinBatch(
                  outcomes: _batches.first.take(_count).toList(),
                  count: flips,
                  name: 'Batch 1',
                ),
                RiskPlot(
                  series: [
                    RiskSeries(
                      equity,
                      colors.ink,
                      'Batch 1 · ${labMoney(equity[flips])}',
                    ),
                    RiskSeries(
                      List.filled(_count + 1, 100.0),
                      colors.gold,
                      'Starting balance · ₹100',
                      dashed: true,
                    ),
                  ],
                  description:
                      'Your balance after $flips flips, compared with the '
                      '₹100 you started with.',
                  axis: 'Balance after $flips of $_count flips',
                  format: labMoney,
                  reveal: fraction,
                  cursor: fraction,
                ),
                for (final (i, batch) in _batches.indexed.skip(1))
                  _CoinBatch(
                    outcomes: batch.take(_count).toList(),
                    count: flips,
                    name: 'Batch ${i + 1}',
                  ),
              ],
            );
          },
        ),
        Wrap(
          spacing: AppSpace.xs,
          children: [
            for (final count in [10, 100])
              AyreFilterChip(
                selected: _count == count,
                label: '$count flips',
                onTap: () {
                  setState(() => _count = count);
                  LabMemory.save(context, 'count', count);
                },
              ),
          ],
        ),
        AyreText(
          'Compare just the first ten flips with all 100. The batches can '
          'look very different from each other, even though every single '
          'flip has a 50% chance of heads.',
          style: colors.reading,
        ),
        _ResampleButton(
          label: 'Compare new batches',
          onPressed: () {
            final seed = math.Random().nextInt(1 << 30);
            setState(() => _batches = _sample(seed));
            LabMemory.save(context, 'seed', seed);
          },
        ),
      ],
    );
  }
}

class _CoinBatch extends StatelessWidget {
  const _CoinBatch({
    required this.name,
    required this.outcomes,
    required this.count,
  });

  final String name;
  final List<bool> outcomes;
  final int count;

  @override
  Widget build(BuildContext context) {
    final visible = outcomes.take(count).toList();
    final heads = visible.where((head) => head).length;
    final share = count == 0 ? '—' : _percent(100 * heads / count);
    final run = _streak(visible);
    final side = count == 0
        ? ''
        : visible[run.first]
        ? 'heads'
        : 'tails';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.xs,
      children: [
        AyreText(
          count == 0
              ? '$name · Ready to flip'
              : '$name · $heads of $count flips were heads ($share)',
          style: AppTypo.rowLabel(context.tokens),
        ),
        _SampleGrid(outcomes: outcomes, count: count),
        AyreText(
          count == 0
              ? 'Longest streak · —'
              : 'Longest streak · ${run.length} $side in a row',
          style: AppTypo.meta(context.tokens),
        ),
      ],
    );
  }
}

class _SampleGrid extends StatelessWidget {
  const _SampleGrid({
    required this.outcomes,
    required this.count,
    this.lossesOnly = false,
  });

  final List<bool> outcomes;
  final int count;
  final bool lossesOnly;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final rows = (outcomes.length / 20).ceil();
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: rows * 18.0,
          child: CustomPaint(painter: _Samples(outcomes, count, lossesOnly, c)),
        ),
      ),
    );
  }
}

class _Samples extends CustomPainter {
  const _Samples(this.outcomes, this.count, this.lossesOnly, this.c);

  final List<bool> outcomes;
  final int count;
  final bool lossesOnly;
  final LearnColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = math.min(20, outcomes.length);
    final cellWidth = size.width / columns;
    final unit = math.min(18.0, cellWidth);
    final paint = Paint()..strokeWidth = 1.3;
    final streak = _streak(outcomes.take(count), lossesOnly: lossesOnly);
    for (var i = 0; i < outcomes.length; i++) {
      final point = Offset(
        (i % columns + .5) * cellWidth,
        (i ~/ columns + .5) * 18,
      );
      final radius = unit * .24;
      if (i >= count) {
        paint
          ..style = PaintingStyle.fill
          ..color = c.line;
        canvas.drawCircle(point, radius / 2, paint);
      } else {
        if (outcomes[i]) {
          paint
            ..style = PaintingStyle.fill
            ..color = c.gain;
          canvas.drawCircle(point, radius, paint);
        } else {
          paint
            ..style = PaintingStyle.stroke
            ..color = lossesOnly ? c.loss : c.ink;
          canvas.drawRect(
            Rect.fromCircle(center: point, radius: radius),
            paint,
          );
        }
        if (i >= streak.first && i < streak.first + streak.length) {
          paint
            ..style = PaintingStyle.stroke
            ..color = c.gold;
          canvas.drawCircle(point, unit * .435, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Samples old) =>
      old.outcomes != outcomes ||
      old.count != count ||
      old.lossesOnly != lossesOnly ||
      old.c != c;
}

class _ResampleButton extends StatelessWidget {
  const _ResampleButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AyreButton(
    label: label,
    onPressed: onPressed,
    kind: AyreButtonKind.outline,
  );
}
