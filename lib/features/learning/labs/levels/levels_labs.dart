import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/illustrations/risk_graphics.dart';
import 'package:ayre_scanner/features/learning/labs/lab_memory.dart';
import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_sample_data.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/components/ayre_instrument_tile.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

part 'risk_and_stops.dart';
part 'price_path.dart';
part 'research_cards.dart';

Widget? buildLevelsLab(String key) => switch (key) {
  'levels' => const _LevelsLab(),
  'risk_win_rate' => const _RiskWinRateLab(),
  'gap_stop' => const _GapStopLab(),
  'price_path' => const _PricePathLab(),
  'recommendation_card' => const _RecommendationLab(),
  'weekly_report_card' => const _ReportLab(),
  _ => null,
};

class _LevelsLab extends StatefulWidget {
  const _LevelsLab();

  @override
  State<_LevelsLab> createState() => _LevelsLabState();
}

enum _Level {
  stop('Stop loss'),
  entry('Entry'),
  exit('Target');

  const _Level(this.title);
  final String title;
}

class _LevelsLabState extends State<_LevelsLab> {
  final _prices = [90.0, 100.0, 120.0];
  late _Level _selected;

  @override
  void initState() {
    super.initState();
    // Keep old price drafts even when the prediction step is no longer used.
    _prices[1] = LabMemory.read(context, 'entry', 100.0).clamp(21.0, 219.0);
    _prices[0] = LabMemory.read(
      context,
      'stop',
      90.0,
    ).clamp(20.0, _prices[1] - 1);
    _prices[2] = LabMemory.read(
      context,
      'exit',
      120.0,
    ).clamp(_prices[1] + 1, 220.0);
    _selected =
        _Level.values[LabMemory.read(context, 'activeLevel', 0).clamp(0, 2)];
  }

  double _min(_Level level) =>
      level == _Level.stop ? 20 : _prices[level.index - 1] + 1;
  double _max(_Level level) =>
      level == _Level.exit ? 220 : _prices[level.index + 1] - 1;

  void _select(_Level level) {
    setState(() => _selected = level);
    LabMemory.save(context, 'activeLevel', level.index);
  }

  void _adjust(_Level level, double value) {
    final next = value.roundToDouble().clamp(_min(level), _max(level));
    if (next == _prices[level.index]) return;
    setState(() => _prices[level.index] = next);
    LabMemory.save(context, level.name, next);
  }

  void _preset(double stop) {
    setState(() {
      _selected = _Level.stop;
      _prices.setAll(0, [stop, 100.0, 120.0]);
    });
    LabMemory.save(context, 'activeLevel', _selected.index);
    for (final level in _Level.values) {
      LabMemory.save(context, level.name, _prices[level.index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final [stop, entry, target] = _prices;
    final loss = entry - stop;
    final gain = target - entry;
    final ratio = gain / loss;
    final rounded = gain * 100 % loss != 0;
    final division = '${labMoney(gain)} ÷ ${labMoney(loss)}';
    final roundedRatio = (ratio * 100).round() / 100;
    final units = roundedRatio.toStringAsFixed(roundedRatio % 1 == 0 ? 0 : 2);
    final result = ratio < .01
        ? '$division < 0.01'
        : '$division ${rounded ? '≈' : '='} $units';
    final original = entry == 100 && target == 120 && stop == 90;
    final wider = entry == 100 && target == 120 && stop == 85;
    final number = AppTypo.value(context.tokens, fontSize: 17);
    final label = c.meta.copyWith(fontWeight: FontWeight.w700);

    Widget price(_Level level, bool stacked) {
      final active = level == _selected;
      final ink = active ? c.onAccent : c.ink;
      final value = labMoney(_prices[level.index]);
      final title = Text(level.title, style: label.copyWith(color: ink));
      final figure = AyreText(value, style: number.copyWith(color: ink));
      return Semantics(
        selected: active,
        inMutuallyExclusiveGroup: true,
        child: FilledButton(
          onPressed: () => _select(level),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: AppShape.field),
            foregroundColor: ink,
            backgroundColor: active ? c.accent : c.track,
          ).copyWith(side: c.optionFocus(selected: active)),
          child: stacked
              ? Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [title, figure],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [title, figure],
                ),
        ),
      );
    }

    return LearnCanvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Select a price to change', style: c.label),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, bounds) {
              final width = (bounds.maxWidth - 12) / 3;
              final stack =
                  singleLineTextWidth(context, '₹220', number) + 14 > width ||
                  _Level.values.any(
                    (level) =>
                        singleLineTextWidth(context, level.title, label) + 14 >
                        width,
                  );
              return stack
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        for (final level in _Level.values) price(level, true),
                      ],
                    )
                  : Row(
                      spacing: 6,
                      children: [
                        for (final level in _Level.values)
                          Expanded(child: price(level, false)),
                      ],
                    );
            },
          ),
          const SizedBox(height: 6),
          AyreSlider(
            key: ValueKey(_selected),
            title: 'Adjust ${_selected.title.toLowerCase()}',
            min: _min(_selected),
            max: _max(_selected),
            value: _prices[_selected.index],
            onChanged: (value) => _adjust(_selected, value),
          ),
          Divider(height: 20, color: c.line),
          LearnBars(
            items: [
              (
                label: 'Planned loss',
                display:
                    '${labMoney(entry)} − ${labMoney(stop)} = ${labMoney(loss)}',
                value: loss,
                color: c.loss,
              ),
              (
                label: 'Potential gain',
                display:
                    '${labMoney(target)} − ${labMoney(entry)} = ${labMoney(gain)}',
                value: gain,
                color: c.gain,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.sage,
                borderRadius: AppShape.field,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 5,
                children: [
                  Text('Potential gain per ₹1 at risk', style: c.label),
                  AyreText(
                    ratio < .01
                        ? 'Less than ₹0.01'
                        : '${rounded ? 'About ' : ''}₹$units',
                    style: AppTypo.value(
                      context.tokens,
                      fontSize: 24,
                      color: c.forest,
                    ),
                  ),
                  AyreText(result, style: AppTypo.value(context.tokens)),
                  Text(
                    ratio < .01
                        ? 'Before costs'
                        : 'Risk to reward · 1:$units before costs',
                    style: c.meta,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          AyreText(
            original
                ? 'What if you lower the stop to ₹85?'
                : wider
                ? 'The planned loss rose to ₹15. With a ₹20 potential gain, that leaves about ₹1.33 per ₹1 at risk.'
                : gain == loss
                ? 'Both exits are equally far from entry.'
                : gain > loss
                ? 'The target is farther from entry than the stop.'
                : 'The stop is farther from entry than the target.',
            style: c.reading.copyWith(fontSize: 15, height: 1.4),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _preset(original ? 85 : 90),
              icon: AyreIcon(
                original ? AyreGlyph.down : AyreGlyph.refresh,
                size: 17,
                color: c.link,
              ),
              label: Text(original ? 'Set stop to ₹85' : 'Reset prices'),
            ),
          ),
        ],
      ),
    );
  }
}
