part of 'levels_labs.dart';

class _RecommendationLab extends StatefulWidget {
  const _RecommendationLab();

  @override
  State<_RecommendationLab> createState() => _RecommendationLabState();
}

class _RecommendationLabState extends State<_RecommendationLab> {
  static const _plan = OnboardingSamples.recommendation;
  late bool _higher = LabMemory.read(context, 'higherFill', false);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final entry = _plan.entry!;
    final target = _plan.exitPrice!;
    final stop = _plan.stop!;
    final paid = _higher ? entry + 5 : entry;
    final date = formatDisplayDate(
      DateTime.parse(_plan.addedOn!),
      includeYear: false,
    );
    final note = c.reading.copyWith(fontSize: 14, height: 1.4, color: c.muted);

    Widget level(String label, num price, String meaning, Color color) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            _LabelValue(label, labMoney(price), ink: color),
            AyreText(meaning, style: note),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LearnCanvas(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AyreInstrumentTile(symbol: _plan.symbol, name: _plan.name),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          children: [
                            Text(_plan.symbol, style: c.sectionTitle),
                            Text('Published $date', style: c.meta),
                          ],
                        ),
                        Text('${_plan.name} · Fictional stock', style: c.meta),
                      ],
                    ),
                  ),
                ],
              ),
              Divider(height: 22, color: c.line),
              level(
                'Entry price',
                entry,
                'The analyst’s starting price.',
                c.ink,
              ),
              const SizedBox(height: 12),
              level(
                'Target',
                target,
                'A possible exit, 20% above entry.',
                c.gain,
              ),
              const SizedBox(height: 12),
              level(
                'Stop loss',
                stop,
                'A planned exit, 10% below entry.',
                c.loss,
              ),
              Divider(height: 22, color: c.line),
              Text('Rationale · Why this stock?', style: c.label),
              const SizedBox(height: 4),
              Text(
                'Repeat orders grew. The analyst expects customers to keep coming back.',
                style: note,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('What if you pay more?', style: c.sectionTitle),
        const SizedBox(height: 6),
        Text('Keep the same target and stop.', style: note),
        const SizedBox(height: 10),
        AyreSegmented<bool>(
          segments: [
            AyreSegment(value: false, label: 'Pay ${labMoney(entry)}'),
            AyreSegment(value: true, label: 'Pay ${labMoney(entry + 5)}'),
          ],
          value: _higher,
          onChanged: (value) {
            setState(() => _higher = value);
            LabMemory.save(context, 'higherFill', value);
          },
        ),
        const SizedBox(height: 12),
        LearnCanvas(
          child: LabColumn(
            children: [
              LearnBars(
                items: [
                  (
                    label: 'Planned loss',
                    value: (paid - stop).toDouble(),
                    display: labMoney(paid - stop),
                    color: c.loss,
                  ),
                  (
                    label: 'Potential gain',
                    value: (target - paid).toDouble(),
                    display: labMoney(target - paid),
                    color: c.gain,
                  ),
                ],
                scale: (target - entry).toDouble(),
              ),
              Semantics(
                liveRegion: true,
                child: AyreText(
                  _higher
                      ? 'At ₹105, both exits are ₹15 away. You could gain ₹1 per ₹1 at risk.'
                      : 'At ₹100, the target is twice as far away as the stop. You could gain ₹2 per ₹1 at risk.',
                  style: c.reading.copyWith(fontSize: 15, height: 1.42),
                ),
              ),
              Text('Per share before costs', style: c.meta),
            ],
          ),
        ),
      ],
    );
  }
}

/// Both outcomes stay visible. Only the position size changes.
class _ReportLab extends StatefulWidget {
  const _ReportLab();

  @override
  State<_ReportLab> createState() => _ReportLabState();
}

class _ReportLabState extends State<_ReportLab> {
  late int _shares = LabMemory.read(context, 'shareCount', 1) == 5 ? 5 : 1;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final stocks = OnboardingSamples.report.stocks;
    final note = c.reading.copyWith(fontSize: 14, height: 1.4, color: c.muted);
    String change(num value) =>
        '${value < 0 ? '−' : '+'}${labMoney(value.abs())}';

    final outcomes = [
      for (final stock in stocks)
        (
          '${stock.symbol} · ${stock.targetHit ? 'Target hit' : 'Stop loss hit'}',
          '${stock.profitPct! > 0 ? '+' : '−'}${stock.profitPct!.abs().toInt()}%',
        ),
    ];
    final differences = [
      for (final stock in stocks)
        (
          '${labMoney(stock.exitPrice!)} − ${labMoney(stock.entryPrice!)}',
          '${change(stock.pnlAmount!)} per share',
        ),
    ];
    final totals = [
      for (final stock in stocks)
        (
          '${stock.symbol} ${stock.targetHit ? 'gain' : 'loss'}',
          '$_shares × ${labMoney(stock.pnlAmount!.abs())} = ${labMoney(stock.pnlAmount!.abs() * _shares)}',
        ),
    ];

    Widget result(int index) {
      final stock = stocks[index];
      final date = stock.exitDate!;
      final start = stock.dateOfRecommendation!;
      final days = DateTime.utc(
        date.year,
        date.month,
        date.day,
      ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
      final tone = stock.targetHit ? c.gain : c.loss;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          _LabelValue.at(outcomes, index, ink: tone),
          AyreText(
            'Exit ${formatDisplayDate(date, includeYear: false)} · $days calendar days',
            style: note,
          ),
          _LabelValue.at(differences, index, ink: tone),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LearnCanvas(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Two fictional stocks · ₹100 entry on 9 Jun',
                style: c.kicker,
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < stocks.length; i++) ...[
                if (i > 0) Divider(height: 26, color: c.line),
                result(i),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        AyreText(
          'SAMPLE closed a day earlier. Divide its ₹10 loss by the ₹100 entry to get a 10% loss.',
          style: c.reading.copyWith(fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 18),
        Text('One share or five?', style: c.sectionTitle),
        const SizedBox(height: 10),
        AyreSegmented<int>(
          segments: const [
            AyreSegment(value: 1, label: '1 share'),
            AyreSegment(value: 5, label: '5 shares'),
          ],
          value: _shares,
          onChanged: (value) {
            setState(() => _shares = value);
            LabMemory.save(context, 'shareCount', value);
          },
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: LearnCanvas(
            child: LabColumn(
              children: [
                Text('Total change before costs', style: c.kicker),
                for (final (index, stock) in stocks.indexed)
                  _LabelValue.at(
                    totals,
                    index,
                    ink: stock.targetHit ? c.gain : c.loss,
                  ),
                AyreText(
                  _shares == 1
                      ? 'Switch to five shares to see which numbers change.'
                      : 'Five shares cost ₹500. The rupee amounts are five times larger. Returns stay at +20% and −10%.',
                  style: note,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
