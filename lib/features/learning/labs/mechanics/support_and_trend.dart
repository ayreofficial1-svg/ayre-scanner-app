part of 'mechanics_labs.dart';

enum _Guide {
  support('Support'),
  resistance('Resistance'),
  trend('Trend end');

  const _Guide(this.label);

  final String label;
}

class _SupportTrendLab extends StatefulWidget {
  const _SupportTrendLab();

  @override
  State<_SupportTrendLab> createState() => _SupportTrendLabState();
}

class _SupportTrendLabState extends State<_SupportTrendLab>
    with _PriceHandleLayout<_SupportTrendLab> {
  @override
  Iterable<String> get _handleLabels =>
      _Guide.values.map((guide) => guide.label);

  late bool _reveal = LabMemory.read(context, 'reveal', false);
  late _Guide _guide =
      _Guide.values[LabMemory.read(context, 'guide', 0).clamp(0, 2)];
  late double _support = LabMemory.read(
    context,
    'support',
    92.0,
  ).clamp(80.0, 118.0);
  late double _resistance = LabMemory.read(
    context,
    'resistance',
    111.0,
  ).clamp(_support + 2, 120.0);
  late double _trendEnd = LabMemory.read(
    context,
    'trend',
    106.0,
  ).clamp(80.0, 120.0);

  void _choose(_Guide guide) {
    if (guide == _guide) return;
    setState(() => _guide = guide);
    LabMemory.save(context, 'guide', guide.index);
  }

  double get _minimum => _guide == _Guide.resistance ? _support + 2 : 80;
  double get _maximum => _guide == _Guide.support ? _resistance - 2 : 120;
  double get _chosenValue => switch (_guide) {
    _Guide.support => _support,
    _Guide.resistance => _resistance,
    _Guide.trend => _trendEnd,
  };

  void _move(double value, [_Guide? guide]) {
    if (guide != null) _choose(guide);
    final bounded = value.roundToDouble().clamp(_minimum, _maximum);
    setState(() {
      switch (_guide) {
        case _Guide.support:
          _support = bounded;
        case _Guide.resistance:
          _resistance = bounded;
        case _Guide.trend:
          _trendEnd = bounded;
      }
    });
    LabMemory.save(context, _guide.name, bounded);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = LearnColors.of(context);
    final description = switch (_guide) {
      _Guide.support => 'Support is an area where prices have tended to stop falling in the past.',
      _Guide.resistance => 'Resistance is an area where prices have tended to stop rising in the past.',
      _Guide.trend =>
        'A trend line shows the direction you see in a stretch of prices. '
            'Move its far end up or down to change how steep it is.',
    };
    final support = 'Support ₹${_support.round()}';
    final resistance = 'Resistance ₹${_resistance.round()}';
    final trend = 'Trend ₹87 to ₹${_trendEnd.round()}';
    final outcome = [
      if (_resistance < 113) '₹113 rises above your resistance.',
      if (_support > 88) '₹88 falls below your support.',
      if (_resistance >= 113 && _support <= 88)
        'Both new prices stay within your guides.',
    ].join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (name, lower, upper, end) in [
              ('Recent turns', 98.0, 110.0, 114.0),
              ('Wider range', 92.0, 111.0, 106.0),
            ])
              AyreFilterChip(
                label: name,
                selected:
                    _support == lower &&
                    _resistance == upper &&
                    _trendEnd == end,
                onTap: () => setState(() {
                  _support = lower;
                  _resistance = upper;
                  _trendEnd = end;
                  LabMemory.save(context, 'support', lower);
                  LabMemory.save(context, 'resistance', upper);
                  LabMemory.save(context, 'trend', end);
                }),
              ),
          ],
        ),
        Text(
          'Choose a range above or drag a label to try your own line.',
          style: c.meta,
        ),
        Semantics(
          container: true,
          explicitChildNodes: true,
          label:
              'Prices from ₹80 to ₹120. The line rises from ₹94 to ₹105. '
              '${_reveal ? outcome : 'The last two points are hidden.'}',
          child: LayoutBuilder(
            builder: (context, box) {
              // Keep the right side clear for the two future price points.
              final w = math.min(
                box.maxWidth / 3,
                (box.maxWidth * .24).clamp(48.0, 78.0),
              );
              final span = math.max(3 * w, box.maxWidth * .72);
              final (handle, grip) = _handleSize(w);
              final inset = handle / 2 + 4;
              final height = 220 + 2 * inset;
              const pixels = 220 / 40;
              return SizedBox(
                height: height,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: _reveal ? 1 : 0),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : AppMotion.chartDraw,
                          builder: (_, fraction, _) => CustomPaint(
                            painter: _GuidePainter(
                              support: _support,
                              resistance: _resistance,
                              trendEnd: _trendEnd,
                              selected: _guide,
                              tokens: t,
                              reveal: fraction,
                              trendHandleEnd: span,
                              inset: inset,
                            ),
                          ),
                        ),
                      ),
                    ),
                    for (final (guide, x, v) in [
                      (_Guide.support, 0.0, _support),
                      (_Guide.resistance, (span - w) / 2, _resistance),
                      (_Guide.trend, span - w, _trendEnd),
                    ])
                      Positioned(
                        left: x,
                        top: inset + (120 - v) * pixels - handle / 2,
                        height: handle,
                        width: w,
                        child: _PriceHandle(
                          label: guide.label,
                          showGrip: grip,
                          min: guide == _Guide.resistance
                              ? _support.round() + 2
                              : 80,
                          max: guide == _Guide.support
                              ? _resistance.round() - 2
                              : 120,
                          selected: guide == _guide,
                          value: v.round(),
                          pixelsPerRupee: pixels,
                          onSelected: () => _choose(guide),
                          onChanged: (n) => _move(n.toDouble(), guide),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        AyreText('$support · $resistance · $trend', style: c.meta),
        if (_reveal)
          Semantics(liveRegion: true, child: AyreText(outcome, style: c.label)),
        Align(
          alignment: Alignment.centerLeft,
          child: AyreButton(
            kind: AyreButtonKind.outline,
            expand: false,
            onPressed: () {
              setState(() => _reveal = !_reveal);
              LabMemory.save(context, 'reveal', _reveal);
            },
            label: _reveal
                ? 'Hide the next two prices'
                : 'Reveal the next two prices',
          ),
        ),
        _Choices(
          labels: [for (final guide in _Guide.values) guide.label],
          selected: _guide.index,
          onSelect: (index) => _choose(_Guide.values[index]),
        ),
        _NumberControl(
          name: _guide.label,
          value: _chosenValue.round(),
          min: _minimum.round(),
          max: _maximum.round(),
          onChanged: (value) => _move(value.toDouble()),
        ),
        AyreText(description, style: c.reading),
      ],
    );
  }
}

class _GuidePainter extends CustomPainter {
  const _GuidePainter({
    required this.support,
    required this.resistance,
    required this.trendEnd,
    required this.selected,
    required this.tokens,
    required this.reveal,
    required this.trendHandleEnd,
    required this.inset,
  });

  final double reveal;
  final double trendHandleEnd;
  final double inset;

  final double support;
  final double resistance;
  final double trendEnd;
  final _Guide selected;
  final AppThemeTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    const sample = [94, 96, 92, 103, 98, 108, 101, 110, 105, 113, 88];
    final left = math.min(size.width / 3, 26.0);
    final width = size.width - left * 2;
    double y(num price) =>
        inset + (120 - price) / 40 * (size.height - inset * 2);
    final path = Path()..moveTo(left, y(sample.first));
    if (reveal > 0) {
      final split = left + (sample.length - 2.5) / (sample.length - 1) * width;
      canvas.drawRect(
        Rect.fromLTRB(split, 0, size.width, size.height),
        Paint()..color = tokens.accentSoft,
      );
    }
    for (var i = 1; i < sample.length; i++) {
      path.lineTo(left + i / (sample.length - 1) * width, y(sample[i]));
    }
    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(0, 0, left + width * (.8 + .2 * reveal) + 1, size.height),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = tokens.textPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.restore();

    void guide(_Guide id, Color color, num from, num to) {
      final end = Offset(left + width, y(to));
      final active = id == selected;
      final paint = Paint()
        ..color = active ? color : color.withValues(alpha: 0.55)
        ..strokeWidth = active ? 2.4 : 1.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(left, y(from)), end, paint);
      if (id == _Guide.trend) {
        final link = Paint()
          ..color = color
          ..strokeWidth = 1.2;
        for (double x = trendHandleEnd; x < end.dx; x += 6) {
          canvas.drawLine(
            Offset(x, end.dy),
            Offset(math.min(end.dx, x + 3), end.dy),
            link,
          );
        }
      }
      if (active) canvas.drawCircle(end, 5, paint);
    }

    guide(_Guide.support, tokens.neutralText, support, support);
    guide(_Guide.resistance, tokens.highlightText, resistance, resistance);
    guide(_Guide.trend, tokens.accentInk, 87, trendEnd);

    // A crossing must stay visible even when a guide coincides with the price.
    for (final index in [9, 10]) {
      if (reveal < (index - 8) / 2) continue;
      final point = Offset(
        left + index * width / (sample.length - 1),
        y(sample[index]),
      );
      canvas.drawCircle(point, 6, Paint()..color = tokens.surface);
      canvas.drawCircle(point, 4, Paint()..color = tokens.textPrimary);
    }
  }

  @override
  bool shouldRepaint(_GuidePainter oldDelegate) =>
      oldDelegate.reveal != reveal ||
      oldDelegate.inset != inset ||
      oldDelegate.trendHandleEnd != trendHandleEnd ||
      oldDelegate.support != support ||
      oldDelegate.resistance != resistance ||
      oldDelegate.trendEnd != trendEnd ||
      oldDelegate.selected != selected ||
      oldDelegate.tokens != tokens;
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.xs,
      children: [
        for (var i = 0; i < labels.length; i++)
          AyreFilterChip(
            label: labels[i],
            selected: selected == i,
            onTap: () => onSelect(i),
          ),
      ],
    );
  }
}
