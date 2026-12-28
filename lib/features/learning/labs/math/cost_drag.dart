part of 'math_labs.dart';

enum _SampleCost {
  brokerage('Brokerage', 5),
  stt('STT', 2),
  gst('GST', 1),
  stampDuty('Stamp duty', 1),
  slippage('Slippage', 16);

  const _SampleCost(this.label, this.example);
  final String label;
  final double example;
}

class _CostDragLab extends StatefulWidget {
  const _CostDragLab();

  @override
  State<_CostDragLab> createState() => _CostDragLabState();
}

class _CostDragLabState extends State<_CostDragLab> {
  late final Map<_SampleCost, double> _charges;
  bool _editing = false;
  _SampleCost? _selectedCost;
  late double _expectedExit;

  @override
  void initState() {
    super.initState();
    _expectedExit = _read(context, 'expectedExit', 102, 100, 110);
    _charges = {
      for (final cost in _SampleCost.values)
        cost: _read(context, cost.name, cost.example, 0, 20),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final amounts = _charges.values.toList();
    final gross = 10 * (_expectedExit - 100);
    final selected = _selectedCost;
    return LabColumn(
      children: [
        AyreText(
          'You bought ten shares at ₹100 each. If you sell at your target of '
          '${labMoney(_expectedExit)}, you’d gain ${labMoney(gross)} before '
          'costs. Each slice below shows one cost.',
          style: c.reading,
        ),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.xxs,
          children: [
            AyreFilterChip(
              label: 'Target',
              selected: selected == null,
              onTap: () => setState(() => _selectedCost = null),
            ),
            for (final cost in _SampleCost.values)
              AyreFilterChip(
                label: cost.label,
                selected: selected == cost,
                onTap: () => setState(() => _selectedCost = cost),
              ),
          ],
        ),
        AyreSlider(
          key: ValueKey(selected),
          title: selected?.label ?? 'Target',
          min: selected == null ? 100 : 0,
          max: selected == null ? 110 : 20,
          value: selected == null ? _expectedExit : _charges[selected]!,
          onChanged: (value) {
            setState(() {
              _editing = true;
              if (selected == null) {
                _expectedExit = value;
              } else {
                _charges[selected] = value;
              }
            });
            LabMemory.save(context, selected?.name ?? 'expectedExit', value);
            // Edits show the full effect, even after pausing mid-breakdown.
            LabMemory.save(context, LabMemory.playback, 1.0);
          },
        ),
        LearnPlayback(
          key: ValueKey((_editing, gross, amounts.join(','))),
          steps: amounts.length,
          autoPlay: !_editing,
          duration: const Duration(milliseconds: 3200),
          builder: (context, t) => _CostWaterfall(
            gross: gross,
            amounts: amounts,
            count: (t * amounts.length).round(),
          ),
        ),
        AyreText(
          'Slippage means you sold at a price lower than the one you '
          'expected, in this example. Each amount covers all ten shares '
          'together. The tax amounts here are made up.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _CostWaterfall extends StatelessWidget {
  const _CostWaterfall({
    required this.amounts,
    required this.count,
    required this.gross,
  });

  final List<double> amounts;
  final int count;
  final double gross;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final deducted = amounts.take(count).fold<double>(0, (a, b) => a + b);
    final net = gross - deducted;
    final scale = math.max(
      1.0,
      math.max(gross, amounts.reduce((a, b) => a + b)),
    );
    final shades = [c.loss, c.gold, c.ink, c.muted, context.tokens.neutralText];
    return LabColumn(
      children: [
        RiskResult(
          count == amounts.length
              ? 'Final result after costs'
              : 'Result so far',
          signedLabMoney(net),
          roll: false,
        ),
        AyreText(
          '${labMoney(gross)} − ${labMoney(deducted)} = ${labMoney(net)}',
          style: c.label,
        ),
        Text('Profit before costs − costs applied = result', style: c.meta),
        LayoutBuilder(
          builder: (context, constraints) {
            final unit = constraints.maxWidth / scale;
            return SizedBox(
              height: 44,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    width: unit * gross,
                    top: 0,
                    bottom: 0,
                    child: ColoredBox(color: c.gain),
                  ),
                  for (final (i, cost) in amounts.take(count).indexed)
                    if (cost > 0)
                      Positioned(
                        left:
                            unit *
                            amounts.take(i).fold<double>(0, (a, b) => a + b),
                        width: unit * cost,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: shades[i],
                            border: Border(
                              right: BorderSide(color: c.paper, width: 1.5),
                            ),
                          ),
                        ),
                      ),
                  if (net < 0)
                    Positioned(
                      left: unit * gross,
                      width: 3,
                      top: 0,
                      bottom: 0,
                      child: ColoredBox(color: c.paper),
                    ),
                ],
              ),
            );
          },
        ),
        AyreText(
          net < 0
              ? 'The costs of ${labMoney(deducted)} are ${labMoney(-net)} '
                    'more than the gain, so you’d end up with a loss.'
              : '${labMoney(deducted)} in costs · ${labMoney(net)} left for you',
          style: c.label,
        ),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final (i, cost) in _SampleCost.values.indexed)
              AyreText(
                '${i < count ? '■' : '□'} ${cost.label} ${labMoney(amounts[i])}'
                '${i < count ? '' : ' · pending'}',
                style: c.meta.copyWith(color: i < count ? shades[i] : c.muted),
              ),
          ],
        ),
      ],
    );
  }
}
