part of 'reading_illustrations.dart';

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
        Semantics(
          liveRegion: true,
          child: AyreText(caption, style: c.sectionTitle),
        ),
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
      old.t != t || old.event != event || old.c != c;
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
          child: AyreText(
            'Basket · ${labMoney(100 + change)}',
            style: c.sectionTitle,
          ),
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
