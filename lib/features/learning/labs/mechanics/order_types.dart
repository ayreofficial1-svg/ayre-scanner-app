part of 'mechanics_labs.dart';

class _OrderTypesLab extends StatefulWidget {
  const _OrderTypesLab();

  @override
  State<_OrderTypesLab> createState() => _OrderTypesLabState();
}

class _OrderTypesLabState extends State<_OrderTypesLab> {
  static const _orders = [
    'Market buy',
    'Limit buy at ₹40',
    'SL sell',
    'SL-M sell',
    'GTT sell',
  ];
  late int _order = LabMemory.read(context, 'type', 0).clamp(0, 4);
  late int _ask = LabMemory.read(context, 'ask', 42).clamp(36, 46);
  late int _bid = LabMemory.read(context, 'bid', 92).clamp(88, 102);
  late bool _sent = LabMemory.read(context, 'sent', false);
  int _round = 0;

  bool get _buy => _order < 2;
  void _adjust(String key, int value) {
    setState(() {
      switch (key) {
        case 'type':
          _order = value;
        case 'ask':
          _ask = value;
        case 'bid':
          _bid = value;
      }
      _sent = false;
    });
    LabMemory.save(context, key, value);
    LabMemory.save(context, 'sent', false);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final bid = _buy ? _ask - 1 : _bid;
    final ask = bid + 1;
    final trigger = !_buy && bid <= 95;
    final fills = switch (_order) {
      0 => true,
      1 => ask <= 40,
      3 => trigger,
      _ => trigger && bid >= 94,
    };
    final reason = switch (_order) {
      0 => 'A market buy takes the lowest price any seller is asking.',
      1 =>
        fills
            ? 'A seller accepts ₹40 or less.'
            : 'The lowest ask is above your ₹40 limit.',
      _ when !trigger => 'The latest trade is above the ₹95 trigger.',
      3 => 'At ₹95 or below, the market sell takes the best bid.',
      _ =>
        fills
            ? 'The trigger fired, and the bid meets your ₹94 minimum.'
            : 'The order triggered, but the bid is below ₹94.',
    };
    final result = fills
        ? 'Filled at ₹${_buy ? ask : bid}'
        : !trigger && !_buy
        ? 'Waiting for ₹95'
        : _buy
        ? 'Waiting for ₹40 or less'
        : 'Waiting for ₹94 or more';
    final price = _buy ? ask : bid;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Choices(
          labels: const ['Buy one share', 'Sell triggers'],
          selected: _buy ? 0 : 1,
          onSelect: (side) {
            if ((side == 0) != _buy) _adjust('type', side == 0 ? 0 : 2);
          },
        ),
        Divider(height: 1, color: c.line),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = _buy ? 0 : 2; i < (_buy ? 2 : _orders.length); i++)
              StoryChoice(
                label: _buy ? _orders[i] : const ['SL', 'SL-M', 'GTT'][i - 2],
                selected: _order == i,
                onTap: () => _adjust('type', i),
              ),
          ],
        ),
        if (!_buy)
          AyreText(switch (_order) {
            2 =>
              'Stop loss (SL) · At ₹95 or below, a limit order offers '
                  'one share for at least ₹94.',
            3 =>
              'Stop loss market (SL-M) · At ₹95 or below, a market '
                  'order seeks the best available bid for one share.',
            _ =>
              'Good till triggered (GTT) · At ₹95 or below, the broker '
                  'in this example sends a limit sell for at least ₹94.',
          }, style: c.reading),
        TweenAnimationBuilder<double>(
          key: ValueKey((_round, _sent)),
          duration: !_sent || _round == 0 || reduced
              ? Duration.zero
              : AppMotion.chartDraw,
          tween: Tween(begin: 0, end: _sent ? 1 : 0),
          curve: Curves.easeInOutCubic,
          builder: (context, t, _) {
            final done = _sent && t >= 1;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Semantics(
                  liveRegion: true,
                  child: AyreText(
                    done
                        ? result
                        : _sent
                        ? 'Sending…'
                        : _orders[_order],
                    style: c.sectionTitle,
                  ),
                ),
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Expanded(
                      child: Text(
                        'Bids',
                        style: c.label,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Asks',
                        style: c.label,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                LabDrawing(
                  painter: _BookDepth(c, _buy, t, fills),
                  child: Column(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Row(
                          textDirection: TextDirection.ltr,
                          children: [
                            for (final buySide in [true, false])
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: AyreText(
                                    '₹${buySide ? bid - i : ask + i}',
                                    textAlign: TextAlign.center,
                                    style: i == 0 ? c.label : c.meta,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      const SizedBox(height: 44),
                    ],
                  ),
                ),
                if (done)
                  AyreText(reason, style: c.reading)
                else
                  AyreText(
                    'Best ${_buy ? 'ask' : 'bid'} · ₹$price',
                    style: c.meta,
                  ),
              ],
            );
          },
        ),
        AyreSlider(
          title: _buy ? 'Lowest ask' : 'Opening bid',
          min: _buy ? 36 : 88,
          max: _buy ? 46 : 102,
          value: price.toDouble(),
          onChanged: (v) => _adjust(_buy ? 'ask' : 'bid', v.round()),
        ),
        AyreButton(
          label: 'Try this order',
          onPressed: () {
            setState(() {
              _sent = true;
              _round++;
            });
            LabMemory.save(context, 'sent', true);
          },
        ),
        if (!_buy)
          Text(
            'Here the latest trade equals the opening bid. Compare ₹92 '
            'with ₹95. Trigger rules can vary.',
            style: c.meta,
          ),
      ],
    );
  }
}

class _BookDepth extends CustomPainter {
  const _BookDepth(this.c, this.buy, this.progress, this.fills);
  final LearnColors c;
  final bool buy;
  final double progress;
  final bool fills;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 2;
    final row = (size.height - 44) / 3;
    final pen = Paint();
    for (var i = 0; i < 3; i++) {
      for (final bid in [true, false]) {
        final width = (w - 5) * (bid ? [.56, .82, .69] : [.8, .57, 1.0])[i];
        final rect = Rect.fromLTWH(
          bid ? w - width - 2 : w + 2,
          i * row + 2,
          width,
          row - 4,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          pen..color = bid ? c.sage : c.raised,
        );
      }
    }
    final start = Offset(w, size.height - 22);
    final end = Offset(w * (buy ? 1.85 : .15), row / 2);
    final at = Offset.lerp(start, end, fills ? progress : progress * .17)!;
    canvas.drawLine(
      start,
      at,
      pen
        ..color = c.gold
        ..strokeWidth = 2,
    );
    canvas.drawCircle(at, 10, pen..color = c.paper);
    canvas.drawCircle(
      at,
      7,
      pen..color = fills && progress == 1 ? c.forest : c.gold,
    );
  }

  @override
  bool shouldRepaint(_BookDepth old) =>
      c != old.c ||
      progress != old.progress ||
      buy != old.buy ||
      fills != old.fills;
}

class _NumberControl extends StatelessWidget {
  const _NumberControl({
    required this.name,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String name;
  final int min;
  final int max;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => AyreSlider(
    title: name,
    min: min.toDouble(),
    max: max.toDouble(),
    value: value.toDouble(),
    onChanged: (next) => onChanged(next.round()),
  );
}
