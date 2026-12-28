part of 'reading_illustrations.dart';

/// Each series has a mean daily return of zero. Keeping A fixed isolates
/// what changes when the same dates are paired with a different share.
class _PairedReturns extends StatefulWidget {
  const _PairedReturns();

  @override
  State<_PairedReturns> createState() => _PairedReturnsState();
}

class _PairedReturnsState extends State<_PairedReturns> {
  static const _a = [4, -2, 2, -4];
  static const _others = {
    'B': (
      [2, -1, 1, -2],
      'B moves with A each day, by half as much. Their returns have positive '
          'correlation in this sample.',
    ),
    'C': (
      [-2, 1, -1, 2],
      'C falls when A rises and rises when A falls. Their returns have '
          'negative correlation in this sample.',
    ),
    'D': (
      [2, 4, -4, -2],
      'A and D rise together on day 1, then move in opposite directions on '
          'day 2. Across all four days there’s no linear relationship.',
    ),
  };
  late String _share = LabMemory.read(context, 'comparisonShare', 'B');

  String _percent(int value) => '${value > 0 ? '+' : '−'}${value.abs()}%';

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final (returns, explanation) = _others[_share] ?? _others['B']!;
    Widget amount(int value) => Expanded(
      child: AyreText(
        _percent(value),
        textAlign: TextAlign.end,
        style: c.label.copyWith(color: value > 0 ? c.gain : c.loss),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final share in _others.keys)
              StoryChoice(
                label: 'Share $share',
                selected: _share == share,
                onTap: () {
                  setState(() => _share = share);
                  LabMemory.save(context, 'comparisonShare', share);
                },
              ),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text('Day', style: c.meta)),
            Expanded(
              child: Text('A', textAlign: TextAlign.end, style: c.meta),
            ),
            Expanded(
              child: Text(_share, textAlign: TextAlign.end, style: c.meta),
            ),
          ],
        ),
        for (final (i, change) in _a.indexed)
          Semantics(
            excludeSemantics: true,
            label:
                'Day ${i + 1}, A ${_percent(change)}, '
                '$_share ${_percent(returns[i])}',
            child: Row(
              children: [
                Expanded(child: AyreText('${i + 1}', style: c.label)),
                amount(change),
                amount(returns[i]),
              ],
            ),
          ),
        Divider(height: 1, color: c.line),
        Semantics(liveRegion: true, child: Text(explanation, style: c.reading)),
      ],
    );
  }
}

class _Timeline extends StatefulWidget {
  const _Timeline({
    required this.heading,
    required this.steps,
    this.independentLast = false,
  });

  final bool independentLast;

  final String heading;
  final List<(AyreGlyph, String, String)> steps;

  @override
  State<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends State<_Timeline> {
  late int _selected = LabMemory.read(
    context,
    'event',
    0,
  ).clamp(0, widget.steps.length - 1);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final steps = widget.steps;
    final independent = widget.independentLast;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AyreText(widget.heading, style: c.sectionTitle),
        const SizedBox(height: 12),
        for (final (index, step) in steps.indexed) ...[
          if (independent && index == steps.length - 1)
            Divider(height: 20, color: c.line),
          Stack(
            children: [
              if (index < steps.length - (independent ? 2 : 1))
                PositionedDirectional(
                  start: 15,
                  top: 32,
                  bottom: 0,
                  width: 2,
                  child: ColoredBox(color: c.fieldBorder),
                ),
              Semantics(
                button: true,
                selected: index == _selected,
                hint: 'Highlight this event',
                child: InkWell(
                  borderRadius: AppShape.field,
                  onTap: () {
                    setState(() => _selected = index);
                    LabMemory.save(context, 'event', index);
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: index == _selected ? c.accent : c.sage,
                        ),
                        child: AyreIcon(
                          step.$1,
                          size: 18,
                          color: index == _selected ? c.onAccent : c.forest,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: 4,
                            bottom: index == steps.length - 1 ? 0 : 16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 4,
                            children: [
                              AyreText(step.$2, style: c.label),
                              AyreText(
                                step.$3,
                                style: c.reading.copyWith(
                                  fontWeight: index == _selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _AnnotatedText extends StatefulWidget {
  const _AnnotatedText({
    required this.title,
    required this.instruction,
    required this.lines,
  });
  final String title;
  final String instruction;
  final List<(String, String, String)> lines;
  @override
  State<_AnnotatedText> createState() => _AnnotatedTextState();
}

class _AnnotatedTextState extends State<_AnnotatedText> {
  // Keep earlier annotations visible for side-by-side reading. Existing
  // saved lines become the first open note on the first visit after upgrade.
  late final int _previous = LabMemory.read(context, 'line', -1);
  late final Set<int> _open = {
    for (var i = 0; i < widget.lines.length; i++)
      if (LabMemory.read(context, 'line/$i', i == _previous)) i,
  };

  void _toggle(int i) {
    setState(() {
      if (!_open.add(i)) _open.remove(i);
    });
    LabMemory.save(context, 'line/$i', _open.contains(i));
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        AyreText(widget.instruction, style: c.reading),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.paper,
            border: Border.all(color: c.line),
            borderRadius: AppShape.field,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  children: [
                    AyreIcon(AyreGlyph.mail, color: c.muted),
                    const SizedBox(width: 10),
                    Expanded(child: AyreText(widget.title, style: c.label)),
                  ],
                ),
                Divider(color: c.line, height: 12),
                for (final (i, item) in widget.lines.indexed) ...[
                  Semantics(
                    button: true,
                    expanded: _open.contains(i),
                    child: Material(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      color: _open.contains(i) ? c.tint('risk') : c.surface,
                      child: InkWell(
                        onTap: () {
                          _toggle(i);
                        },
                        child: Container(
                          alignment: AlignmentDirectional.centerStart,
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Expanded(
                                child: AyreText(item.$1, style: c.label),
                              ),
                              const SizedBox(width: 8),
                              AyreIcon(
                                _open.contains(i)
                                    ? AyreGlyph.up
                                    : AyreGlyph.down,
                                size: 18,
                                color: _open.contains(i) ? c.gold : c.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  AppMotion.resize(
                    context,
                    duration: AppMotion.controlChange,
                    curve: AppMotion.ease,
                    alignment: Alignment.topCenter,
                    child: !_open.contains(i)
                        ? const SizedBox.shrink()
                        : Semantics(
                            liveRegion: true,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(8, 2, 8, 10),
                              child: Column(
                                spacing: 4,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AyreText(item.$2, style: c.sectionTitle),
                                  AyreText(item.$3, style: c.reading),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DistanceAndChance extends StatefulWidget {
  const _DistanceAndChance();

  @override
  State<_DistanceAndChance> createState() => _DistanceAndChanceState();
}

class _DistanceAndChanceState extends State<_DistanceAndChance> {
  late double _exit = LabMemory.read(
    context,
    'exitPrice',
    120.0,
  ).clamp(100.0, 150.0);

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final distance = (_exit - 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: AyreText(
            distance == 0
                ? '0% potential return'
                : '↑ +$distance% potential return',
            style: c.sectionTitle,
          ),
        ),
        const SizedBox(height: 12),
        LearnBars(
          scale: 150,
          items: [
            (
              label: 'Entry price',
              value: 100.0,
              display: '₹100',
              color: c.muted,
            ),
            (
              label: 'Target',
              value: _exit,
              display: labMoney(_exit),
              color: c.forest,
            ),
          ],
        ),
        const SizedBox(height: 8),
        AyreText('₹$distance ÷ ₹100 = $distance%', style: c.label),
        const SizedBox(height: 14),
        AyreSlider(
          title: 'Move the target',
          min: 100,
          max: 150,
          value: _exit,
          onChanged: (value) {
            setState(() => _exit = value);
            LabMemory.save(context, 'exitPrice', value);
          },
        ),
        Text('How likely?', style: c.sectionTitle),
        const SizedBox(height: 8),
        AyreText(
          "The gap between the two prices changes as you move the target. But these two prices alone can’t tell you how likely it is that the price will actually get there.",
          style: c.reading,
        ),
      ],
    );
  }
}
