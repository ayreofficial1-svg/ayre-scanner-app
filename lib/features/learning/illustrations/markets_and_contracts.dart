part of 'reading_illustrations.dart';

class _MarketCap extends StatefulWidget {
  const _MarketCap();
  @override
  State<_MarketCap> createState() => _MarketCapState();
}

class _MarketCapState extends State<_MarketCap> {
  late double _count = LabMemory.read(
    context,
    'count',
    20.0,
  ).clamp(10.0, 500.0);
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        RiskResult(
          "B’s market cap at ₹50 a share",
          labMoney(_count * 50),
          roll: false,
        ),
        LearnBars(
          items: [
            (
              label: 'A · 100 shares at ₹20',
              value: 2000.0,
              display: '₹2,000',
              color: c.muted,
            ),
            (
              label: 'B · ${_count.round()} shares at ₹50',
              value: _count * 50,
              display: labMoney(_count * 50),
              color: c.forest,
            ),
          ],
        ),
        AyreSlider(
          title: 'Shares in B',
          value: _count,
          min: 10,
          max: 500,
          step: 10,
          format: (v) => v.round().toString(),
          onChanged: (v) {
            setState(() => _count = v);
            LabMemory.save(context, 'count', v);
          },
        ),
        Semantics(
          liveRegion: true,
          child: AyreText(
            _count == 40 ? 'The market caps match because 40 × ₹50 = ₹2,000.' : "Market cap is the share price times the number of shares. Change how many shares B has. How many does it need to match A’s market cap?",
            style: c.reading,
          ),
        ),
      ],
    );
  }
}

class _MarketMap extends StatefulWidget {
  const _MarketMap();
  @override
  State<_MarketMap> createState() => _MarketMapState();
}

class _MarketMapState extends State<_MarketMap> {
  late double _rise = LabMemory.read(context, 'rise', 2.0).clamp(0.0, 10.0);
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LabColumn(
      children: [
        Text('Two airlines · one fuel price', style: c.sectionTitle),
        LearnBars(
          scale: 1000,
          items: [
            (
              label: 'Airline A · 100 litres',
              value: 100 * _rise,
              display: labMoney(100 * _rise),
              color: c.forest,
            ),
            (
              label: 'Airline B · 50 litres',
              value: 50 * _rise,
              display: labMoney(50 * _rise),
              color: c.gold,
            ),
          ],
        ),
        AyreSlider(
          title: 'Extra cost per litre',
          value: _rise,
          min: 0,
          max: 10,
          onChanged: (v) {
            setState(() => _rise = v);
            LabMemory.save(context, 'rise', v);
          },
        ),
        AyreText(
          _rise == 0 ? 'At zero neither bill rises.' : 'Both companies are in the same sector, so the same fuel price rise hits both. Airline A uses twice as much fuel, so the same rise costs it twice as much.',
          style: c.reading,
        ),
      ],
    );
  }
}

class _Contract extends StatefulWidget {
  const _Contract({this.option = false});
  final bool option;
  @override
  State<_Contract> createState() => _ContractState();
}

class _ContractState extends State<_Contract> {
  late bool _put = LabMemory.read(context, 'put', false);
  late double _price = LabMemory.read(
    context,
    'price',
    widget.option ? 110.0 : 94.0,
  ).clamp(80.0, 120.0);
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final change = _price - 100;
    final value = widget.option
        ? math.max(0.0, _put ? -change : change)
        : change;
    final buyer = widget.option ? value - 4 : value;
    String outcome(double amount) => amount == 0
        ? 'even'
        : amount > 0
        ? 'gain'
        : 'loss';

    Color outcomeColor(double amount) => amount == 0
        ? c.muted
        : amount > 0
        ? c.gain
        : c.loss;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        AyreText(
          widget.option
              ? 'The right to ${_put ? 'sell' : 'buy'} at ₹100'
              : 'Both sides agree on ₹100',
          style: c.sectionTitle,
        ),
        if (widget.option)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final put in [false, true])
                StoryChoice(
                  label: put ? 'Put · PE' : 'Call · CE',
                  selected: _put == put,
                  onTap: () {
                    setState(() => _put = put);
                    LabMemory.save(context, 'put', put);
                  },
                ),
            ],
          ),
        AyreText(
          'Expiry price ${labMoney(_price)} · Results per unit',
          style: c.label,
        ),
        LearnBars(
          scale: 20,
          signed: true,
          items: [
            (
              label: 'Buyer · ${outcome(buyer)}',
              value: buyer,
              display: signedLabMoney(buyer),
              color: outcomeColor(buyer),
            ),
            (
              label: 'Seller · ${outcome(-buyer)}',
              value: -buyer,
              display: signedLabMoney(-buyer),
              color: outcomeColor(-buyer),
            ),
          ],
        ),
        AyreSlider(
          title: 'Price at expiry',
          min: 80,
          max: 120,
          value: _price,
          onChanged: (value) {
            setState(() => _price = value);
            LabMemory.save(context, 'price', value);
          },
        ),
        if (widget.option)
          AyreText(
            'Buyer’s result per unit\n${labMoney(value)} payoff − ₹4 premium = ${labMoney(buyer)}',
            style: c.reading,
          )
        else
          AyreText(
            'Across 20 units, the buyer’s result is ${labMoney(buyer * 20)} and the seller’s is ${labMoney(-buyer * 20)}.',
            style: c.reading,
          ),
        AyreText(
          'The bars show one unit before fees. Settlement timing is left out.',
          style: c.meta,
        ),
      ],
    );
  }
}

class _DailyChange extends StatefulWidget {
  const _DailyChange();
  @override
  State<_DailyChange> createState() => _DailyChangeState();
}

class _DailyChangeState extends State<_DailyChange> {
  late double _second = LabMemory.read(
    context,
    'second',
    99.0,
  ).clamp(90.0, 110.0);
  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final dayTwo = (_second - 97) * 10;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        RiskResult(
          'You bought at ₹100 · your change for ten units',
          signedLabMoney((_second - 100) * 10),
          roll: false,
        ),
        RiskPlot(
          series: [
            RiskSeries(
              [100, 97, _second],
              c.forest,
              '₹100 → ₹97 → ${labMoney(_second)}',
            ),
          ],
          description:
              'Day one costs you ₹30. Day two changes your balance by ${signedLabMoney(dayTwo)}.',
          axis: 'Start → Day 1 → Day 2',
          format: labMoney,
        ),
        AyreSlider(
          title: 'Day 2 settlement price',
          min: 90,
          max: 110,
          value: _second,
          onChanged: (v) {
            setState(() => _second = v);
            LabMemory.save(context, 'second', v);
          },
        ),
        AyreText(
          'Day 1 · ₹100 to ₹97 gives −₹30.\nDay 2 · ₹97 to ${labMoney(_second)} gives ${labMoney(dayTwo)} for ten units.',
          style: c.reading,
        ),
      ],
    );
  }
}
