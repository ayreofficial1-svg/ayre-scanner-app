part of 'math_labs.dart';

class _CompoundingLab extends StatefulWidget {
  const _CompoundingLab();

  @override
  State<_CompoundingLab> createState() => _CompoundingLabState();
}

class _CompoundingLabState extends State<_CompoundingLab> {
  late double _gain;
  late double _drawdown;
  late int _period;

  @override
  void initState() {
    super.initState();
    _gain = _read(context, 'gain', 5, 0, 20);
    _drawdown = _read(context, 'drop', 20, 0, 60);
    _period = LabMemory.read(context, 'period', 8).clamp(0, 8);
  }

  void _select(int period) {
    if (_period == period) return;
    setState(() => _period = period);
    LabMemory.save(context, 'period', period);
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final smooth = [100.0];
    final uneven = [100.0];
    for (var period = 1; period <= 8; period++) {
      smooth.add(smooth.last * (1 + _gain / 100));
      uneven.add(
        uneven.last * (period == 4 ? 1 - _drawdown / 100 : 1 + _gain / 100),
      );
    }
    final peak = uneven.take(_period + 1).reduce(math.max);
    final belowPeak = (peak - uneven[_period]) * 100 / peak;
    final recovery = _drawdown * 100 / (100 - _drawdown);
    final regain = '${recovery.toStringAsFixed(1)}%';
    return LabColumn(
      children: [
        RiskResult(
          'Gain needed after period 4',
          recovery > 0 ? '↑ +$regain' : regain,
        ),
        ChartDrawOn(
          builder: (_, progress) => RiskPlot(
            entrance: progress,
            series: [
              RiskSeries(
                smooth,
                colors.gain,
                'Steady · ${labMoney(smooth[_period])}',
              ),
              RiskSeries(
                uneven,
                colors.ink,
                'With a drop · ${labMoney(uneven[_period])}',
                dashed: true,
              ),
            ],
            drop: (period: 4, peak: uneven[3], trough: uneven[4]),
            description:
                'Both paths start at ₹100. The dashed path drops '
                '${_percent(_drawdown)} in period 4, and then needs a gain '
                'of $regain to get back.',
            axis: 'Balance at period $_period of 8',
            format: labMoney,
            cursor: _period / 8,
            pointLabel: (period) =>
                'Period $period. First the steady balance, then the balance '
                'with the drop.',
            onSelect: (fraction) => _select((fraction * 8).round()),
          ),
        ),
        AyreText(
          belowPeak < .005
              ? 'At period $_period the dashed line is at its highest balance so far.'
              : 'At period $_period the dashed line is ${belowPeak.toStringAsFixed(1)}% '
                    'below its high of ${labMoney(peak)}.',
          style: colors.meta,
        ),
        AyreSlider(
          title: 'Look at period',
          value: _period.toDouble(),
          min: 0,
          max: 8,
          format: (value) => value == 0 ? 'Start' : '${value.round()}',
          onChanged: (value) => _select(value.round()),
        ),
        AyreText(
          'Period 4 takes the balance from ${labMoney(uneven[3])} to '
          '${labMoney(uneven[4])}. With ${_percent(_gain)} growth each period '
          'after that, it ${uneven.last >= uneven[3] ? 'reaches' : 'stays below'} '
          'the earlier high by period 8.',
          style: colors.reading,
        ),
        AyreSlider(
          title: 'Drop in period 4',
          value: _drawdown,
          min: 0,
          max: 60,
          format: _percent,
          onChanged: (value) {
            setState(() => _drawdown = value);
            LabMemory.save(context, 'drop', value);
          },
        ),
        AyreSlider(
          title: 'Gain in each growth period',
          value: _gain,
          min: 0,
          max: 20,
          format: _percent,
          onChanged: (value) {
            setState(() => _gain = value);
            LabMemory.save(context, 'gain', value);
          },
        ),
      ],
    );
  }
}

class _DiversificationLab extends StatefulWidget {
  const _DiversificationLab();

  @override
  State<_DiversificationLab> createState() => _DiversificationLabState();
}

class _DiversificationLabState extends State<_DiversificationLab> {
  late double _holdings;
  late bool _allFall;

  @override
  void initState() {
    super.initState();
    _holdings = _read(context, 'holdings', 5, 1, 5);
    _allFall = LabMemory.read(context, 'sharedRisk', false);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final holdings = _holdings.round();
    final affected = _allFall ? holdings : 1;
    final lost = 50 * affected / holdings;
    return LabColumn(
      children: [
        RiskResult(
          'Loss on ₹500',
          '${signedLabMoney(-lost)} · ↓ −${(lost / 5).toStringAsFixed(1)}%',
        ),
        ExcludeSemantics(
          child: Row(
            spacing: 6,
            children: [
              for (var i = 0; i < holdings; i++)
                Expanded(
                  child: SizedBox(
                    height: 128,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SpringValue(
                        value: i < affected ? 1 : 0,
                        animateOnMount: true,
                        builder: (_, t, tile) => Transform.translate(
                          offset: Offset(0, 28 * t.clamp(0.0, 1.0)),
                          child: tile,
                        ),
                        child: Container(
                          height: 100,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i < affected
                                ? context.tokens.negativeSoft
                                : c.surface,
                            borderRadius: AppShape.field,
                            border: Border.all(
                              color: i < affected ? c.loss : c.muted,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                child: Text(
                                  String.fromCharCode(65 + i),
                                  style: c.sectionTitle,
                                ),
                              ),
                              DirectionGlyph(
                                up: false,
                                flat: i >= affected,
                                color: i < affected ? c.loss : c.muted,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        AyreText(
          '$affected of $holdings ${holdings == 1 ? 'holding' : 'holdings'} '
          'fell by 10%. Each holding started at ${labMoney(500 / holdings)}.',
          style: c.meta,
        ),
        MergeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Shared risk · everything falls together',
                  style: c.label,
                ),
              ),
              Switch.adaptive(
                value: _allFall,
                onChanged: (value) {
                  setState(() => _allFall = value);
                  LabMemory.save(context, 'sharedRisk', value);
                },
              ),
            ],
          ),
        ),
        AyreSlider(
          title: 'Equal holdings',
          value: _holdings,
          min: 1,
          max: 5,
          format: (value) => '${value.round()}',
          onChanged: (value) {
            setState(() => _holdings = value);
            LabMemory.save(context, 'holdings', value);
          },
        ),
        AyreText(
          _allFall
              ? 'If every holding falls by 10%, you lose ₹50, no matter '
                    'how many pieces you split your money into.'
              : 'If just one holding falls by 10%, you lose ₹50 if you have '
                    'one holding, or only ₹10 if you split the money equally '
                    'across five holdings.',
          style: c.reading,
        ),
      ],
    );
  }
}
