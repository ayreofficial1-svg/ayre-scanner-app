part of 'mechanics_labs.dart';

typedef _Candle = ({int open, int high, int low, int close});

class _CandlesticksLab extends StatefulWidget {
  const _CandlesticksLab();

  @override
  State<_CandlesticksLab> createState() => _CandlesticksLabState();
}

class _CandlesticksLabState extends State<_CandlesticksLab>
    with _PriceHandleLayout<_CandlesticksLab> {
  static const _candles = <_Candle>[
    (open: 91, high: 102, low: 88, close: 99),
    (open: 100, high: 110, low: 96, close: 106),
    (open: 106, high: 110, low: 94, close: 101),
    (open: 102, high: 112, low: 98, close: 110),
  ];
  late int _selected = LabMemory.read(context, 'candle', 1).clamp(0, 3);
  late int _field = LabMemory.read(context, 'part', 3).clamp(0, 3);
  late bool _highFirst = LabMemory.read(context, 'highFirst', false);
  late final _examples = <_Candle>[
    for (final (i, c) in _candles.indexed)
      (
        open: LabMemory.read(context, '$i.open', c.open).clamp(86, 114),
        high: LabMemory.read(context, '$i.high', c.high).clamp(86, 114),
        low: LabMemory.read(context, '$i.low', c.low).clamp(86, 114),
        close: LabMemory.read(context, '$i.close', c.close).clamp(86, 114),
      ),
  ];

  static const _fields = ['Open', 'High', 'Low', 'Close'];

  @override
  Iterable<String> get _handleLabels => _fields;

  void _choose(int i) {
    setState(() => _selected = i);
    LabMemory.save(context, 'candle', i);
  }

  void _select(int i) {
    if (i == _field) return;
    setState(() => _field = i);
    LabMemory.save(context, 'part', i);
  }

  void _update(_Candle next) {
    setState(() => _examples[_selected] = next);
    LabMemory.save(context, '$_selected.open', next.open);
    LabMemory.save(context, '$_selected.high', next.high);
    LabMemory.save(context, '$_selected.low', next.low);
    LabMemory.save(context, '$_selected.close', next.close);
  }

  void _move(int field, int value) {
    final current = _examples[_selected];
    final open = field == 0 ? value : current.open;
    final close = field == 3 ? value : current.close;
    _select(field);
    _update((
      open: open,
      close: close,
      high: math.max(field == 1 ? value : current.high, math.max(open, close)),
      low: math.min(field == 2 ? value : current.low, math.min(open, close)),
    ));
  }

  // Both paths end at the same candle. Only the middle two prices swap.
  List<int> _path(_Candle candle) => [
    candle.open,
    _highFirst ? candle.high : candle.low,
    _highFirst ? candle.low : candle.high,
    candle.close,
  ];

  _Candle _formation(List<int> prices, double progress) {
    final step = (progress * 3).floor().clamp(0, 2);
    final previous = prices[step];
    final last =
        (previous + (prices[step + 1] - previous) * (progress * 3 - step))
            .round();
    var high = last;
    var low = last;
    for (var i = 0; i <= step; i++) {
      high = math.max(high, prices[i]);
      low = math.min(low, prices[i]);
    }
    return (open: prices.first, high: high, low: low, close: last);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final candle = _examples[_selected];
    // Build the fixed replay controls only when the disclosure opens.
    // The active candle changes every frame, the chosen price order does not.
    late final path = _path(candle);
    late final order = _Choices(
      labels: const ['Low first', 'High first'],
      selected: _highFirst ? 1 : 0,
      onSelect: (choice) {
        if ((choice == 1) == _highFirst) return;
        setState(() => _highFirst = choice == 1);
        LabMemory.save(context, 'highFirst', _highFirst);
      },
    );
    late final sequence = AyreText(
      path.map((n) => '₹$n').join(' → '),
      style: c.label,
    );
    final values = [candle.open, candle.high, candle.low, candle.close];
    final lower = [86, math.max(candle.open, candle.close), 86, 86];
    final upper = [114, 114, math.min(candle.open, candle.close), 114];
    final direction = candle.close == candle.open
        ? 'Flat '
        : candle.close > candle.open
        ? 'Up ↑ +'
        : 'Down ↓ −';
    final difference = (candle.close - candle.open).abs();
    final explanations = [
      'Body · The opening price is where the candle starts. The body runs '
          'from the open to the close.',
      candle.high == lower[1]
          ? 'High · The top of the body is the highest price. There is no '
                'upper wick.'
          : 'Upper wick · The top end of the wick marks the highest price '
                'reached.',
      candle.low == upper[2]
          ? 'Low · The bottom of the body is the lowest price. There is no '
                'lower wick.'
          : 'Lower wick · The bottom end of the wick marks the lowest price '
                'reached.',
      candle.close == candle.open
          ? 'Body · Trading finished at the same price where it started. '
                'The body is a flat line.'
          : 'Body · The closing price is where the candle ends. If you move '
                'it past the open, the direction of the candle changes.',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Semantics(
          liveRegion: true,
          child: AyreText(
            'Candle ${_selected + 1} · $direction₹$difference',
            style: c.sectionTitle,
          ),
        ),
        AyreText(
          'Open ₹${candle.open} · High ₹${candle.high} · '
          'Low ₹${candle.low} · Close ₹${candle.close}',
          style: c.label,
        ),
        Text(
          'Drag a price label or tap it and edit its value below. '
          'Tap a wick or the body to explore it.',
          style: c.meta,
        ),
        LayoutBuilder(
          builder: (_, constraints) {
            final width = constraints.maxWidth;
            final rail = math.min(118.0, width * .36);
            final (handle, grip) = _handleSize(rail);
            final spacing = handle + 8;
            final height = math.max(212 + spacing, 2 * spacing);
            final px = (height - spacing) / 28;
            final points = [
              for (final price in values) spacing / 2 + (114 - price) * px,
            ];
            final labels = [...points];
            // Keep handles apart even when the open, close and extremes coincide.
            void separate(int a, int b) {
              if (labels[a] > labels[b]) {
                separate(b, a);
                return;
              }
              if (labels[b] - labels[a] >= spacing) return;
              final middle = ((labels[a] + labels[b]) / 2).clamp(
                spacing,
                height - spacing,
              );
              labels[a] = middle - spacing / 2;
              labels[b] = middle + spacing / 2;
            }

            separate(1, 2);
            separate(0, 3);
            return SizedBox(
              height: height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      excludeFromSemantics: true,
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (event) {
                        final y = event.localPosition.dy;
                        final start = math.min(points.first, points.last);
                        final end = math.max(points.first, points.last);
                        _select(
                          y < start - 3
                              ? 1
                              : y > end + 3
                              ? 2
                              : (points.first - y).abs() <
                                    (points.last - y).abs()
                              ? 0
                              : 3,
                        );
                      },
                      child: LabDrawing(
                        painter: _Anatomy(c, rail, points, labels, _field),
                      ),
                    ),
                  ),
                  for (var i = 0; i < 4; i++)
                    Positioned(
                      key: ValueKey(i),
                      left: i == 1 || i == 2 ? 0 : width - rail,
                      top: labels[i] - handle / 2,
                      width: rail,
                      height: handle,
                      child: _PriceHandle(
                        showGrip: grip,
                        label: _fields[i],
                        value: values[i],
                        min: lower[i],
                        max: upper[i],
                        selected: i == _field,
                        pixelsPerRupee: px,
                        onSelected: () => _select(i),
                        onChanged: (value) => _move(i, value),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        Semantics(
          liveRegion: true,
          child: AyreText(explanations[_field], style: c.reading),
        ),
        _NumberControl(
          name: _fields[_field],
          value: values[_field],
          min: lower[_field],
          max: upper[_field],
          onChanged: (v) => _move(_field, v),
        ),
        _Choices(
          labels: [for (var i = 1; i <= _examples.length; i++) 'Candle $i'],
          selected: _selected,
          onSelect: _choose,
        ),
        LearnDisclosure(
          title: 'Replay the same candle two ways',
          subtitle: 'Choose which price comes first, then press play.',
          child: LearnPlayback(
            key: ValueKey((_selected, candle, _highFirst)),
            builder: (context, progress) {
              final frame = _formation(path, progress);
              final prices = [..._examples]..[_selected] = frame;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  order,
                  sequence,
                  AyreText(
                    'Open ₹${frame.open} · High ₹${frame.high} · '
                    'Low ₹${frame.low} · ${progress == 1 ? 'Close' : 'Latest'} ₹${frame.close}',
                    style: c.meta,
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTapUp: (event) {
                        final slot =
                            event.localPosition.dx / constraints.maxWidth;
                        _choose(
                          (slot * prices.length).floor().clamp(
                            0,
                            prices.length - 1,
                          ),
                        );
                      },
                      child: SizedBox(
                        height: 144,
                        width: double.infinity,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _CandlePainter(
                              prices,
                              _selected,
                              context.tokens,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        AyreButton(
          kind: AyreButtonKind.outline,
          onPressed: () => _update(_candles[_selected]),
          label: 'Reset this candle',
        ),
      ],
    );
  }
}

class _Anatomy extends CustomPainter {
  const _Anatomy(this.c, this.rail, this.points, this.labels, this.part);
  final LearnColors c;
  final double rail;
  final List<double> points;
  final List<double> labels;
  final int part;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final half = math.min(21.0, (x - rail) * .46);
    final fill = points[0] == points[3]
        ? c.ink
        : points[0] > points[3]
        ? c.gain
        : c.loss;
    final brush = Paint()
      ..color = fill
      ..strokeWidth = 3;
    canvas.drawLine(Offset(x, points[1]), Offset(x, points[2]), brush);
    canvas.drawRect(
      Rect.fromLTRB(
        x - half,
        math.min(points.first, points.last) - 1,
        x + half,
        math.max(points.first, points.last) + 1,
      ),
      brush,
    );
    for (var i = 0; i < 4; i++) {
      final wick = i == 1 || i == 2;
      final handle = Offset(wick ? rail : size.width - rail, labels[i]);
      final point = Offset(wick ? x : x + half, points[i]);
      brush
        ..color = i == part ? c.gold : c.muted
        ..strokeWidth = i == part ? 2 : 1;
      canvas.drawLine(handle, point, brush);
      canvas.drawCircle(point, i == part ? 6 : 3, brush);
      if (i == part) canvas.drawCircle(point, 2.5, brush..color = c.paper);
    }
  }

  @override
  bool shouldRepaint(_Anatomy old) =>
      old.points != points || old.part != part || old.c != c;
}

// Each chart has fixed label text. Changing a quote during a drag doesn't
// change the space needed by the labels or the widest three-digit price.
mixin _PriceHandleLayout<T extends StatefulWidget> on State<T> {
  Iterable<String> get _handleLabels;
  double? _measuredRail;
  late (double, bool) _measurement;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onFontsChanged);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onFontsChanged);
    super.dispose();
  }

  void _onFontsChanged() => setState(() => _measuredRail = null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The measurements depend on the theme, text settings and direction.
    _measuredRail = null;
  }

  (double, bool) _handleSize(double rail) {
    if (_measuredRail != rail) {
      _measurement = _priceHandleSize(context, rail, _handleLabels);
      _measuredRail = rail;
    }
    return _measurement;
  }
}

(double, bool) _priceHandleSize(
  BuildContext context,
  double rail,
  Iterable<String> fields,
) {
  final c = LearnColors.of(context);
  // Measure the entire price range once per layout so dragging a
  // value across ₹100 never moves the scale under the finger.
  final priceWidth = singleLineTextWidth(context, '₹888', c.label);
  final grip = rail >= priceWidth + 22;
  final labelHeight = fields
      .map(
        (field) =>
            measureText(context, field, c.meta, maxWidth: rail - 6).height,
      )
      .reduce(math.max);
  final valueHeight = measureText(
    context,
    '₹888',
    c.label,
    maxWidth: rail - (grip ? 20 : 6),
  ).height;
  final handle = math.max(
    48.0,
    (labelHeight + math.max(14.0, valueHeight) + 10).ceilToDouble(),
  );
  return (handle, grip);
}

/// The chart can still scroll vertically outside the individual handles.
/// Deltas in global pixels avoid jumps when a handle moves under the finger.
class _PriceHandle extends StatefulWidget {
  const _PriceHandle({
    required this.label,
    required this.showGrip,
    required this.value,
    required this.min,
    required this.max,
    required this.pixelsPerRupee,
    required this.selected,
    required this.onSelected,
    required this.onChanged,
  });
  final String label;
  final bool showGrip;
  final int value, min, max;
  final double pixelsPerRupee;
  final bool selected;
  final VoidCallback onSelected;
  final ValueChanged<int> onChanged;

  @override
  State<_PriceHandle> createState() => _PriceHandleState();
}

class _PriceHandleState extends State<_PriceHandle> {
  int _startValue = 0;
  int _last = 0;
  double? _startY;

  void _end() => setState(() => _startY = null);
  void _move(int next) {
    if (next < widget.min || next > widget.max) return;
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final raised = _startY != null;
    final ink = widget.selected ? c.onAccent : c.ink;
    final up = widget.value < widget.max;
    final down = widget.value > widget.min;
    return LabHandle(
      title: widget.label,
      price: widget.value,
      selected: widget.selected,
      onSelect: widget.onSelected,
      raise: up ? () => _move(widget.value + 1) : null,
      lower: down ? () => _move(widget.value - 1) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onSelected,
        onVerticalDragStart: (event) {
          widget.onSelected();
          _last = _startValue = widget.value;
          setState(() => _startY = event.globalPosition.dy);
        },
        onVerticalDragCancel: _end,
        onVerticalDragEnd: (_) => _end(),
        onVerticalDragUpdate: (event) {
          if (_startY == null) return;
          final delta =
              (_startY! - event.globalPosition.dy) / widget.pixelsPerRupee;
          final next = (_startValue + delta.round()).clamp(
            widget.min,
            widget.max,
          );
          if (_last != next) {
            _last = next;
            _move(next);
          }
        },
        child: SpringValue(
          spring: AppSpring.toggleKnob,
          value: raised ? 1.07 : 1.0,
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.selected ? c.accent : c.surface,
              borderRadius: AppShape.field,
              border: Border.all(
                color: widget.selected ? c.accent : c.fieldBorder,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AyreText(widget.label, style: c.meta.copyWith(color: ink)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.showGrip)
                        AyreIcon(AyreGlyph.handle, size: 14, color: ink),
                      Flexible(
                        child: AyreText(
                          '₹${widget.value}',
                          style: c.label.copyWith(color: ink),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CandlePainter extends CustomPainter {
  const _CandlePainter(this.candles, this.selected, this.tokens);

  final List<_Candle> candles;
  final int selected;
  final AppThemeTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / candles.length;
    double y(int quote) => 8 + (114 - quote) / 28 * (size.height - 16);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          slot * selected + 2,
          0,
          math.max(0, slot - 4),
          size.height,
        ),
        const Radius.circular(9),
      ),
      Paint()..color = tokens.accentSoft,
    );
    for (var i = 0; i < candles.length; i++) {
      final candle = candles[i];
      final center = slot * (i + 0.5);
      final halfWidth = math.min(12.0, slot * 0.28);
      final fill = Paint()
        ..color = candle.close == candle.open
            ? tokens.foregroundMuted
            : candle.close > candle.open
            ? tokens.positive
            : tokens.negative;
      canvas.drawLine(
        Offset(center, y(candle.high)),
        Offset(center, y(candle.low)),
        fill..strokeWidth = 2,
      );
      canvas.drawLine(
        Offset(center - halfWidth * 1.55, y(candle.open)),
        Offset(center, y(candle.open)),
        fill,
      );
      canvas.drawLine(
        Offset(center, y(candle.close)),
        Offset(center + halfWidth * 1.55, y(candle.close)),
        fill,
      );
      canvas.drawRect(
        Rect.fromLTRB(
          center - halfWidth,
          y(math.max(candle.open, candle.close)),
          center + halfWidth,
          y(math.min(candle.open, candle.close)),
        ),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_CandlePainter oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.tokens != tokens ||
      oldDelegate.candles[selected] != candles[selected];
}
