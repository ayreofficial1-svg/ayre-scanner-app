part of 'levels_labs.dart';

enum _PathKind {
  stop('Stop loss', [100, 103, 98, 95, 90]),
  exit('Target', [100, 96, 104, 112, 120]),
  neither('Neither', [100, 106, 97, 110, 103]);

  const _PathKind(this.label, this.prices);
  final String label;
  final List<double> prices;
}

class _PricePathLab extends StatefulWidget {
  const _PricePathLab();

  @override
  State<_PricePathLab> createState() => _PricePathLabState();
}

class _PricePathLabState extends State<_PricePathLab> {
  late _PathKind _kind;

  @override
  void initState() {
    super.initState();
    _kind = _PathKind.values[LabMemory.read(context, 'path', 0).clamp(0, 2)];
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final prices = _kind.prices;
    return LabColumn(
      children: [
        AyreText(
          'You start at ₹100. Pick a path and watch it play.',
          style: c.label,
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final kind in _PathKind.values)
              AyreFilterChip(
                label: kind.label,
                selected: kind == _kind,
                onTap: () {
                  setState(() => _kind = kind);
                  LabMemory.save(context, 'path', kind.index);
                },
              ),
          ],
        ),
        LearnPlayback(
          key: ValueKey(_kind),
          autoPlay: true,
          duration: const Duration(seconds: 3),
          builder: (context, progress) {
            final step = (4 * progress).floor();
            final fraction = Curves.easeInOut.transform(progress * 4 - step);
            final price = step == 4
                ? prices.last
                : prices[step] + (prices[step + 1] - prices[step]) * fraction;
            final result = step < 4
                ? 'Moment ${step + 1} of 5'
                : switch (_kind) {
                    _PathKind.stop => 'Stop loss hit · ↓ −10%',
                    _PathKind.exit => 'Target hit · ↑ +20%',
                    _PathKind.neither =>
                      'Still open · Neither level was reached',
                  };
            return LabColumn(
              children: [
                RiskResult(result, labMoney(price, decimals: 2), roll: false),
                _PricePlot(
                  values: prices,
                  progress: (step + fraction) / 4,
                  hit: step == 4 && _kind != _PathKind.neither,
                  description:
                      '${_kind.label} path, moment ${step + 1}. The price is ${labMoney(price)}. '
                      'The stop loss is ₹90 and the target is ₹120.',
                ),
              ],
            );
          },
        ),
        AyreText(
          'Whichever level the price touches first ends this example. '
          'The third path never reaches either level, so there is no final result yet.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _PricePlot extends StatelessWidget {
  const _PricePlot({
    required this.values,
    required this.description,
    required this.progress,
    required this.hit,
    this.gap = false,
  });

  final List<double> values;
  final String description;
  final double progress;
  final bool hit;
  final bool gap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final motion = !MediaQuery.disableAnimationsOf(context);
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      label: description,
      image: true,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!gap)
              AyreText('Target ₹120', style: c.meta.copyWith(color: c.gain)),
            // Only the price trace and pulse move. Retain the dashed levels,
            // overnight hatching and laid-out label between animation ticks.
            SizedBox(
              height: gap ? 200 : 235,
              width: double.infinity,
              child: CustomPaint(
                painter: _PriceGrid(gap, c, scaler),
                child: RepaintBoundary(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(hit),
                    tween: Tween(begin: hit && motion ? 0 : 1, end: 1),
                    duration: motion
                        ? const Duration(milliseconds: 550)
                        : Duration.zero,
                    builder: (_, pulse, _) => CustomPaint(
                      painter: _PricePainter(
                        values,
                        progress,
                        gap,
                        c,
                        hit,
                        pulse,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AyreText(
              gap
                  ? 'Stop loss ₹90, drawn as a dashed line.'
                  : 'Stop loss ₹90 · dashed line',
              style: c.meta.copyWith(color: c.loss),
            ),
            if (gap)
              Text(
                'The shaded band marked “Closed” is the time overnight when '
                'the market is shut, so no price line joins the two days.',
                style: c.meta,
              ),
          ],
        ),
      ),
    );
  }
}

const _plotInset = 17.0;

double _priceY(double price, double height, bool gap) {
  final low = gap ? 70.0 : 90.0;
  final high = gap ? 105.0 : 120.0;
  return _plotInset + (high - price) / (high - low) * height;
}

class _PriceGrid extends CustomPainter {
  const _PriceGrid(this.gap, this.c, this.scaler);
  final bool gap;
  final LearnColors c;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = _plotInset;
    final width = math.max(0.0, size.width - 2 * inset);
    final height = math.max(0.0, size.height - 2 * inset);

    if (gap) {
      // The market is shut. No line joins prices across the overnight band.
      final closed = Rect.fromLTRB(
        inset + .52 * width,
        inset,
        inset + .82 * width,
        inset + height,
      );
      canvas.drawRect(closed, Paint()..color = c.line.withValues(alpha: .48));
      canvas.save();
      canvas.clipRect(closed);
      final hatch = Paint()..color = c.line;
      for (var i = closed.left; i < closed.right + height; i += 9) {
        canvas.drawLine(
          Offset(i, closed.top),
          Offset(i - height, closed.bottom),
          hatch,
        );
      }
      canvas.restore();
      final label = TextPainter(
        text: TextSpan(text: 'Closed', style: c.meta),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      if (label.width + 4 <= closed.width &&
          label.height + 6 <= closed.height) {
        label.paint(
          canvas,
          Offset(closed.center.dx - label.width / 2, closed.top + 6),
        );
      }
      label.dispose();
    }

    final threshold = Paint()
      ..strokeWidth = 2
      ..color = c.loss;
    final stop = _priceY(90, height, gap);
    for (var x = inset; x < inset + width; x += 8) {
      canvas.drawLine(
        Offset(x, stop),
        Offset(math.min(x + 4, inset + width), stop),
        threshold,
      );
    }
    if (!gap) {
      final target = _priceY(120, height, gap);
      canvas.drawLine(
        Offset(inset, target),
        Offset(inset + width, target),
        threshold..color = c.gain,
      );
    }
  }

  @override
  bool shouldRepaint(_PriceGrid old) =>
      old.gap != gap || old.c != c || old.scaler != scaler;
}

class _PricePainter extends CustomPainter {
  const _PricePainter(
    this.values,
    this.progress,
    this.gap,
    this.c,
    this.hit,
    this.pulse,
  );

  final List<double> values;
  final double progress;
  final bool gap;
  final LearnColors c;
  final bool hit;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = _plotInset;
    final width = math.max(0.0, size.width - 2 * inset);
    final height = math.max(0.0, size.height - 2 * inset);
    Offset point(int i) {
      final fraction = gap ? (i == 3 ? .92 : i * .23) : i / (values.length - 1);
      return Offset(inset + fraction * width, _priceY(values[i], height, gap));
    }

    final brush = Paint()
      ..color = c.ink
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    final end = gap ? 2 : values.length - 1;
    final cursor = progress * 4;
    var dot = point(0);
    canvas.drawCircle(dot, 3, brush);
    for (var i = 1; i <= end && cursor > i - 1; i++) {
      dot = Offset.lerp(
        point(i - 1),
        point(i),
        (cursor - i + 1).clamp(0.0, 1.0),
      )!;
      canvas.drawLine(point(i - 1), dot, brush);
      canvas.drawCircle(dot, 3, brush);
    }
    if (gap && progress >= 1) dot = point(3);
    final tint = !hit
        ? c.ink
        : values.last <= 90
        ? c.loss
        : c.gain;
    if (hit) {
      canvas.drawCircle(
        dot,
        9 + 9 * pulse,
        brush..color = tint.withValues(alpha: .36 * (1 - pulse)),
      );
    }
    canvas.drawCircle(dot, 8, brush..color = c.paper);
    canvas.drawCircle(dot, 5.5, brush..color = tint);
    if (hit) {
      canvas.drawCircle(dot, 10, brush..style = PaintingStyle.stroke);
    }
  }

  @override
  bool shouldRepaint(_PricePainter old) =>
      old.values != values ||
      old.progress != progress ||
      old.gap != gap ||
      old.c != c ||
      old.pulse != pulse ||
      old.hit != hit;
}

/// A labelled figure stays on the same baseline as its caption when it fits.
class _LabelValue extends StatelessWidget {
  const _LabelValue(this.label, this.value, {this.ink}) : group = const [];

  _LabelValue.at(this.group, int index, {required this.ink})
    : label = group[index].$1,
      value = group[index].$2;

  final String label;
  final String value;
  final Color? ink;
  // Matching rows in the two examples must change layout together.
  final List<(String, String)> group;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final style = AppTypo.value(context.tokens, fontSize: 17, color: ink);
    final caption = AyreText(label, style: c.label);
    final amount = AyreText(
      value,
      style: style,
      textDirection: TextDirection.ltr,
    );
    return LayoutBuilder(
      builder: (context, size) {
        double requiredWidth(String a, String b) =>
            singleLineTextWidth(context, a, c.label) +
            12 +
            singleLineTextWidth(context, b, style);
        if (requiredWidth(label, value) > size.maxWidth ||
            group.any((row) => requiredWidth(row.$1, row.$2) > size.maxWidth)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [caption, amount],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [caption, amount],
        );
      },
    );
  }
}
