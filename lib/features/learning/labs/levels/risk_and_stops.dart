part of 'levels_labs.dart';

class _RiskWinRateLab extends StatefulWidget {
  const _RiskWinRateLab();

  @override
  State<_RiskWinRateLab> createState() => _RiskWinRateLabState();
}

class _RiskWinRateLabState extends State<_RiskWinRateLab> {
  late double _multiple;
  late double _wins;

  @override
  void initState() {
    super.initState();
    _multiple = LabMemory.read(context, 'multiple', 2.0).clamp(.5, 5.0);
    _wins = LabMemory.read(context, 'wins', 40.0).clamp(0.0, 100.0);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = LearnColors.of(context);
    final breakEven = 100 / (1 + _multiple);
    final losses = 100 - _wins;
    final grossWins = (_multiple * 10 * _wins).round();
    final grossLosses = (losses * 10).round();
    final average = (grossWins - grossLosses) / 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        LearnCanvas(
          caption: 'Each block stands for one trade out of 100. A bar means a win, and a dot means a loss.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AyreText(
                'Break-even win rate · ${breakEven.toStringAsFixed(1)}%',
                style: AppTypo.cardTitle(t),
              ),
              Semantics(
                image: true,
                label:
                    '${_wins.round()} wins and ${losses.round()} losses out of 100.',
                child: SizedBox(
                  height: 92,
                  child: LabDrawing(
                    painter: _OutcomeGrid(_wins.round(), c.gain, c.loss),
                  ),
                ),
              ),
              LearnBars(
                signed: true,
                items: [
                  (
                    label: '${_wins.round()} wins',
                    value: grossWins.toDouble(),
                    display: signedLabMoney(grossWins),
                    color: c.gain,
                  ),
                  (
                    label: '${losses.round()} losses',
                    value: -grossLosses.toDouble(),
                    display: signedLabMoney(-grossLosses),
                    color: c.loss,
                  ),
                ],
              ),
              Semantics(
                liveRegion: true,
                child: AyreText(
                  'Total before fees · ${signedLabMoney(grossWins - grossLosses)}\n'
                  'Average per trade · ${signedLabMoney(average)}',
                  style: AppTypo.rowLabel(t).copyWith(height: 1.55),
                ),
              ),
            ],
          ),
        ),
        AyreSlider(
          title: 'Wins out of 100',
          value: _wins,
          min: 0,
          max: 100,
          format: (value) => '${value.round()}',
          onChanged: (value) {
            setState(() => _wins = value);
            LabMemory.save(context, 'wins', value);
          },
        ),
        AyreSlider(
          title: 'Gain for each ₹1 of risk',
          value: _multiple,
          min: .5,
          max: 5,
          step: .1,
          format: (value) => '₹${value.toStringAsFixed(1)}',
          onChanged: (value) {
            setState(() => _multiple = value);
            LabMemory.save(context, 'multiple', value);
          },
        ),
        AyreText(
          'Each win gains ${labMoney((_multiple * 10).round())} and each loss costs ₹10. '
          'At break-even the two totals cancel, before fees.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _OutcomeGrid extends CustomPainter {
  const _OutcomeGrid(this.wins, this.gain, this.loss);
  final int wins;
  final Color gain;
  final Color loss;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final column = size.width / 20;
    final row = size.height / 5;
    for (var i = 0; i < 100; i++) {
      final center = Offset((i % 20 + .5) * column, (i ~/ 20 + .5) * row);
      if (i < wins) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center,
              width: column * .72,
              height: row * .8,
            ),
            const Radius.circular(2),
          ),
          paint..color = gain,
        );
      } else {
        canvas.drawCircle(
          center,
          math.min(column, row) * .3,
          paint..color = loss,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_OutcomeGrid old) =>
      old.wins != wins || old.gain != gain || old.loss != loss;
}

class _GapStopLab extends StatefulWidget {
  const _GapStopLab();

  @override
  State<_GapStopLab> createState() => _GapStopLabState();
}

class _GapStopLabState extends State<_GapStopLab> {
  late double _opening;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _opening = LabMemory.read(context, 'opening', 84.0).clamp(70.0, 105.0);
  }

  void _setOpening(double value) {
    setState(() {
      _editing = true;
      _opening = value;
    });
    LabMemory.save(context, 'opening', value);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final hit = _opening <= 90;
    final prices = <double>[100, 98, 96, _opening];
    final priceChange = AyreText(
      '₹96 close → ${labMoney(_opening)} open',
      style: c.meta,
    );
    return LabColumn(
      children: [
        LearnPlayback(
          key: ValueKey((_opening, _editing)),
          autoPlay: !_editing,
          duration: const Duration(milliseconds: 2400),
          builder: (context, progress) {
            final opened = progress >= 1;
            final filled = opened && hit;
            return LabColumn(
              children: [
                AyreText(
                  progress < .5
                      ? 'Day 1 · Entry ₹100'
                      : !opened
                      ? 'The market closed at ₹96'
                      : filled
                      ? 'Stop loss hit · Filled at ${labMoney(_opening)}'
                      : 'Opened above the stop loss',
                  style: c.label,
                ),
                _PricePlot(
                  values: prices,
                  // The trace is stationary between the close and reopening.
                  // The scrubber still follows the full playback clock.
                  progress: opened ? 1 : math.min(progress, .5),
                  gap: true,
                  hit: filled,
                  description:
                      'Entry ₹100. Stop loss ₹90. The market closes at ₹96. '
                      '${opened ? 'It reopens at ${labMoney(_opening)}.' : 'Waiting for the next session.'}',
                ),
                priceChange,
                LearnBars(
                  scale: 30,
                  items: [
                    (
                      label: 'Planned loss',
                      value: 10.0,
                      display: '↓ −₹10',
                      color: c.muted,
                    ),
                    (
                      label: 'Actual loss in this example',
                      value: filled ? 100 - _opening : 0.0,
                      display: !opened
                          ? 'Waiting'
                          : filled
                          ? signedLabMoney(_opening - 100)
                          : 'No fill',
                      color: c.loss,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        AyreSlider(
          title: 'Next opening price',
          value: _opening,
          min: 70,
          max: 105,
          onChanged: _setOpening,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (label, price) in const [
              ('Gap down', 84.0),
              ('At the stop loss', 90.0),
              ('Flat open', 96.0),
            ])
              AyreFilterChip(
                label: label,
                selected: _opening == price,
                onTap: () => _setOpening(price),
              ),
          ],
        ),
        AyreText(
          hit
              ? _opening == 90
                    ? 'In this example, the market order sells at ₹90. You lose the ₹10 you planned for.'
                    : 'The stop loss triggers a market order, and that order sells at the opening price. '
                          'So you lose ${labMoney(90 - _opening)} more per share than you planned.'
              : 'The first price on day 2 is above ₹90, so the stop loss does not trigger.',
          style: c.reading,
        ),
      ],
    );
  }
}
