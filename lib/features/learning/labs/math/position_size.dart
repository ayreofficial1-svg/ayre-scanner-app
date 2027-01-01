part of 'math_labs.dart';

class _PositionSizeLab extends StatefulWidget {
  const _PositionSizeLab();

  @override
  State<_PositionSizeLab> createState() => _PositionSizeLabState();
}

class _PositionSizeLabState extends State<_PositionSizeLab> {
  late double _capital;
  late double _riskPercent;
  late double _entry;
  late double _stop;
  late double _exit;

  @override
  void initState() {
    super.initState();
    _capital = _read(context, 'capital', 10000, 1000, 50000);
    _riskPercent = _read(context, 'riskPercent', 1, 0, 10);
    _entry = _read(context, 'entry', 100, 10, 500);
    _stop = _read(context, 'stop', 95, 1, _entry - 1);
    _exit = _read(context, 'exit', 110, _entry + 1, 600);
  }

  void _moveEntry(double value) {
    setState(() {
      _entry = value;
      _stop = math.min(_entry - 1, _stop);
      _exit = math.max(_entry + 1, _exit);
    });
    LabMemory.save(context, 'entry', value);
    LabMemory.save(context, 'stop', _stop);
    LabMemory.save(context, 'exit', _exit);
  }

  @override
  Widget build(BuildContext context) {
    // Divide in paise and round down. A fractional share does not fit.
    final capitalPaise = (_capital * 100).round();
    final budgetPaise = capitalPaise * (_riskPercent * 100).round() ~/ 10000;
    final costPaise = (_entry * 100).round();
    final riskPaise = costPaise - (_stop * 100).round();
    final cashLimit = capitalPaise ~/ costPaise;
    final budgetLimit = budgetPaise ~/ riskPaise;
    final shares = math.min(budgetLimit, cashLimit);
    final used = _entry * shares;
    final atRisk = shares * riskPaise / 100;
    final potential = shares * (_exit - _entry);
    final colors = LearnColors.of(context);

    return LabColumn(
      children: [
        Semantics(
          liveRegion: true,
          label: '$shares whole shares that fit within both limits',
          excludeSemantics: true,
          child: OverflowBar(
            spacing: 12,
            overflowSpacing: 4,
            children: [
              AyreText(
                '$shares',
                style: colors.pageTitle.copyWith(fontSize: 38, color: colors.forest),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 216),
                child: AyreText(
                  'Whole shares that fit within both limits',
                  style: colors.label,
                ),
              ),
            ],
          ),
        ),
        AyreText(
          '${labMoney(budgetPaise / 100)} risk budget ÷ '
          '${labMoney(riskPaise / 100)} planned loss per share',
          style: colors.label,
        ),
        AyreText(
          'Capital ${labMoney(_capital)} · Entry price ${labMoney(_entry)}',
          style: colors.meta,
        ),
        if (shares > 0)
          AyreText(
            'Possible loss at the stop · ${labMoney(atRisk)}',
            style: colors.label.copyWith(color: colors.loss),
          ),
        Divider(height: 1, color: colors.line),
        AyreSlider(
          title: 'Risk budget',
          min: 0,
          max: 10,
          step: .1,
          value: _riskPercent,
          format: (v) => '${v.toStringAsFixed(1)}%',
          onChanged: (value) {
            setState(() => _riskPercent = value);
            LabMemory.save(context, 'riskPercent', value);
          },
        ),
        AyreSlider(
          title: 'Stop loss',
          min: 1,
          max: _entry - 1,
          value: _stop,
          onChanged: (value) {
            setState(() => _stop = value);
            LabMemory.save(context, 'stop', value);
          },
        ),
        RiskControls(
          label: 'Change capital, entry price and target',
          children: [
            AyreSlider(
              title: 'Capital',
              min: 1000,
              max: 50000,
              step: 500,
              value: _capital,
              onChanged: (value) {
                setState(() => _capital = value);
                LabMemory.save(context, 'capital', value);
              },
            ),
            AyreSlider(
              title: 'Entry price',
              min: 10,
              max: 500,
              value: _entry,
              onChanged: _moveEntry,
            ),
            AyreSlider(
              title: 'Target',
              min: _entry + 1,
              max: 600,
              value: _exit,
              onChanged: (value) {
                setState(() => _exit = value);
                LabMemory.save(context, 'exit', value);
              },
            ),
          ],
        ),
        _BudgetBar(
          fraction: budgetPaise == 0 ? 0 : shares * riskPaise / budgetPaise,
          shares: shares,
        ),
        AyreText(
          shares == 0
              ? 'Your risk budget is smaller than the planned loss on even '
                    'one share.'
              : 'Each slice of the bar stands for '
                    '${shares > 40 ? 'up to ${(shares / 40).ceil()} shares' : 'one share'}. '
                    '${labMoney(budgetPaise / 100 - atRisk)} of your risk '
                    'budget is left over.',
          style: colors.meta,
        ),
        AyreText(
          shares == 0
              ? 'No whole shares fit. Compare the planned loss on one share '
                    'with the amount in the budget.'
              : cashLimit < budgetLimit
              ? 'Your cash only lets you buy $cashLimit shares, even though '
                    'your risk budget would allow $budgetLimit.'
              : 'Buying $shares ${shares == 1 ? 'share' : 'shares'} costs '
                    '${labMoney(used)}. If you sold at your target of '
                    '${labMoney(_exit)}, you’d gain ${labMoney(potential)}, '
                    'before costs.',
          style: colors.reading,
        ),
      ],
    );
  }
}

class _BudgetBar extends StatelessWidget {
  const _BudgetBar({required this.fraction, required this.shares});

  final double fraction;
  final int shares;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size(double.infinity, 28),
          painter: _Slices(fraction.clamp(0.0, 1.0).toDouble(), shares, c),
        ),
      ),
    );
  }
}

class _Slices extends CustomPainter {
  const _Slices(this.fraction, this.shares, this.colors);

  final double fraction;
  final int shares;
  final LearnColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..color = colors.line;
    canvas.drawRect(Offset.zero & size, pen);
    if (shares < 1) return;
    final end = size.width * fraction;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, end, size.height),
      pen..color = colors.forest,
    );
    final group = (shares / 40).ceil();
    for (var i = group; i < shares; i += group) {
      final x = i * end / shares;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        pen..color = colors.paper,
      );
    }
  }

  @override
  bool shouldRepaint(_Slices old) =>
      old.shares != shares || old.fraction != fraction || old.colors != colors;
}
