import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../widgets/app_haptics.dart';
import '../widgets/ayre_charts.dart' show ChartDrawOn, ChartReveal;
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_sheet.dart';
import '../widgets/figure.dart';
import '../widgets/spring.dart';
import 'learn_design.dart';

String labMoney(num value, {int? decimals}) {
  final rounded = (value * 100).roundToDouble() / 100;
  final precision = decimals ?? (rounded % 1 == 0 ? 0 : 2);
  final number = formatPrice(rounded.abs(), decimals: precision);
  return '${rounded < 0 ? '−' : ''}₹$number';
}

/// Only changes in value have a direction. Prices and balances stay unsigned.
String signedLabMoney(num value) {
  final rounded = (value * 100).round() / 100;
  if (rounded == 0) return labMoney(0);
  return '${rounded > 0 ? '↑ +' : '↓ −'}${labMoney(rounded.abs())}';
}

/// Keep the controls and figure together. Readers can open the worked
/// explanation without losing their inputs or scrolling past the exercise.
class LessonStage extends StatelessWidget {
  const LessonStage({
    super.key,
    required this.child,
    this.question,
    this.historical = false,
    this.walkthrough,
  });

  final Widget child;
  final String? question;
  final bool historical;
  final String? walkthrough;

  void _showSteps(BuildContext context, String explanation) {
    final paragraphs = explanation.split('\n\n');
    showAyreSheet<void>(
      context: context,
      builder: (sheet) {
        final c = LearnColors.of(sheet);
        return AyreSheet(
          title: 'See how it works',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              for (final (i, paragraph) in paragraphs.indexed)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (paragraphs.length > 1)
                      Container(
                        margin: const EdgeInsetsDirectional.only(top: 2, end: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: c.sage,
                          borderRadius: AppShape.field,
                        ),
                        child: AyreText(
                          (i + 1).toString(),
                          style: c.meta.copyWith(color: c.forest),
                        ),
                      ),
                    Expanded(child: AyreText(paragraph, style: c.reading)),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final notes = walkthrough;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppShape.card,
        side: BorderSide(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: LabColumn(
              children: [
                Text(
                  historical ? 'Historical research' : 'Learning example',
                  style: c.kicker,
                ),
                if (question case final prompt?)
                  AyreText(
                    prompt,
                    style: c.reading.copyWith(fontWeight: FontWeight.w600),
                  ),
                RepaintBoundary(child: child),
              ],
            ),
          ),
          if (notes != null) ...[
            Divider(height: 1, color: c.line),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: c.link,
                  alignment: AlignmentDirectional.centerStart,
                  minimumSize: const Size(48, 48),
                ),
                icon: AyreIcon(AyreGlyph.learn, color: c.link, size: 18),
                label: Text('See how it works', style: c.linkLabel),
                onPressed: () => _showSteps(context, notes),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class LabColumn extends StatelessWidget {
  const LabColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: children,
  );
}

/// Reveal only the illustration. Text, hit areas and semantics are available
/// immediately, even while the app's chart entrance is in progress.
class LabDrawing extends StatelessWidget {
  const LabDrawing({super.key, required this.painter, this.child});

  final CustomPainter painter;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    // Retain the drawing while the reveal advances. Only its clip moves,
    // and the controls above it stay outside the animated subtree.
    final drawing = CustomPaint(painter: painter);
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: ChartDrawOn(
            builder: (_, progress) => ChartReveal(
              animation: progress,
              child: drawing,
            ),
          ),
        ),
        child ?? const SizedBox.shrink(),
      ],
    );
  }
}

/// The chart remains scrollable outside its handles. Keyboard and screen
/// reader actions operate on the same bounded steps as a one-tick drag.
class LabHandle extends StatelessWidget {
  const LabHandle({
    super.key,
    required this.title,
    required this.price,
    required this.selected,
    required this.child,
    this.onSelect,
    this.raise,
    this.lower,
  });

  final String title;
  final num price;
  final bool selected;
  final Widget child;
  final VoidCallback? onSelect;
  final VoidCallback? raise;
  final VoidCallback? lower;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    slider: onSelect != null,
    enabled: onSelect != null,
    selected: selected,
    label: title,
    value: labMoney(price),
    onTap: onSelect,
    onIncrease: raise,
    onDecrease: lower,
    increasedValue: raise == null ? null : labMoney(price + 1),
    decreasedValue: lower == null ? null : labMoney(price - 1),
    excludeSemantics: true,
    child: CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): ?onSelect,
        const SingleActivator(LogicalKeyboardKey.space): ?onSelect,
        const SingleActivator(LogicalKeyboardKey.arrowUp): ?raise,
        const SingleActivator(LogicalKeyboardKey.arrowDown): ?lower,
      },
      child: Focus(
        canRequestFocus: onSelect != null,
        onFocusChange: (focused) {
          if (focused && !selected) onSelect?.call();
        },
        child: child,
      ),
    ),
  );
}

/// A discrete control with a 52dp gesture area. The parent owns the numeric
/// value so pointer, keyboard and assistive actions update the same diagram.
class AyreSlider extends StatefulWidget {
  const AyreSlider({
    super.key,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.format = labMoney,
    this.step = 1,
    this.compact = false,
    this.playback,
  }) : assert(min <= max),
       assert(step > 0);

  final String title;
  final double value;
  final double min;
  final double max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  final double step;
  final bool compact;
  /// A normalized animation can move the thumb between discrete percentages
  /// without rebuilding the gesture, keyboard, and semantics widgets.
  final Animation<double>? playback;

  @override
  State<AyreSlider> createState() => _AyreSliderState();
}

class _AyreSliderState extends State<AyreSlider> {
  bool _dragging = false;
  bool _focused = false;
  double? _lastTick;

  void _release() {
    _lastTick = null;
    if (_dragging) setState(() => _dragging = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final min = widget.min;
    final max = widget.max;
    final value = widget.value.clamp(min, max);
    final active = max > min;
    final fraction = active ? (value - min) / (max - min) : 0.0;
    final divisions = ((max - min) / widget.step).ceil();
    final display = widget.format(value);

    // Anchor at the minimum to avoid accumulated drift in repeated 0.1 steps.
    double snap(double v) {
      if (v >= max) return max;
      final ticks = ((v - min) / widget.step).round();
      return (min + ticks * widget.step).clamp(min, max);
    }

    void setValue(double next) {
      if (!active || (_lastTick ?? value) == next) return;
      if (_dragging) _lastTick = next;
      // Only coarse, user-selected steps have tactile detents. Price
      // scrubbing and illustration playback stay quiet at any speed.
      if (widget.playback == null && divisions <= 8) {
        AppHaptics.selection(context);
      }
      widget.onChanged(next);
    }

    final up = snap(value + widget.step);
    final down = snap(value - widget.step);
    void increase() => setValue(up);
    void decrease() => setValue(down);
    Future<void> enterValue() async {
      final form = GlobalKey<FormState>();
      final decimals = widget.step >= 1
          ? 0
          : widget.step >= .1
          ? 1
          : 2;
      String number(double n) => n.toStringAsFixed(decimals);
      var typed = value;
      final chosen = await showAyreSheet<double>(
        context: context,
        builder: (sheet) {
          void apply() {
            if (form.currentState?.validate() == true) {
              Navigator.of(sheet).pop(snap(typed));
            }
          }

          return AyreSheet(
            title: widget.title,
            child: Form(
              key: form,
              child: LabColumn(
                children: [
                  TextFormField(
                    initialValue: number(value),
                    autofocus: true,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: widget.step < 1,
                      signed: min < 0,
                    ),
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => apply(),
                    decoration: InputDecoration(
                      labelText: 'Value',
                      helperText:
                          '${widget.format(min)} – ${widget.format(max)} · Step ${number(widget.step)}',
                      helperMaxLines: 3,
                      errorMaxLines: 3,
                    ),
                    validator: (text) {
                      final input = double.tryParse((text ?? '').trim());
                      if (input == null ||
                          !input.isFinite ||
                          input < min ||
                          input > max) {
                        return 'Enter a number from ${number(min)} to ${number(max)}.';
                      }
                      if ((snap(input) - input).abs() > 1e-7) {
                        return 'Use steps of ${number(widget.step)} starting at ${number(min)}.';
                      }
                      typed = input;
                      return null;
                    },
                  ),
                  FilledButton(onPressed: apply, child: const Text('Apply')),
                ],
              ),
            ),
          );
        },
      );
      if (mounted && chosen != null) setValue(chosen);
    }

    final bubble = DecoratedBox(
      decoration: BoxDecoration(
        color: _dragging ? c.accent : c.sage,
        borderRadius: AppShape.field,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        child: Figure(
          display,
          fontWeight: FontWeight.w800,
          fontSize: 16,
          color: _dragging ? c.onAccent : c.forest,
        ),
      ),
    );

    return Semantics(
      container: true,
      slider: true,
      label: widget.title,
      value: display,
      enabled: active,
      focusable: active,
      onTap: active && !widget.compact ? enterValue : null,
      hint: active && !widget.compact ? 'Enter an exact value' : null,
      focused: _focused,
      increasedValue: up > value ? widget.format(up) : null,
      decreasedValue: down < value ? widget.format(down) : null,
      onIncrease: up > value ? increase : null,
      onDecrease: down < value ? decrease : null,
      excludeSemantics: true,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowUp): increase,
          const SingleActivator(LogicalKeyboardKey.arrowDown): decrease,
          const SingleActivator(LogicalKeyboardKey.arrowRight): rtl
              ? decrease
              : increase,
          const SingleActivator(LogicalKeyboardKey.arrowLeft): rtl
              ? increase
              : decrease,
          const SingleActivator(LogicalKeyboardKey.home): () => setValue(min),
          if (!widget.compact && active)
            const SingleActivator(LogicalKeyboardKey.enter): enterValue,
          const SingleActivator(LogicalKeyboardKey.end): () => setValue(max),
        },
        child: Focus(
          canRequestFocus: active,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.compact)
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    AyreText(widget.title, style: c.label),
                    if (active)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          minimumSize: const Size.square(48),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        onPressed: enterValue,
                        icon: AyreIcon(
                          AyreGlyph.edit,
                          color: c.forest,
                          size: 16,
                        ),
                        label: bubble,
                      )
                    else
                      bubble,
                  ],
                ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final length = math.max(1.0, constraints.maxWidth - 36);
                  void slide(Offset point) {
                    final part = ((point.dx - 18) / length).clamp(0.0, 1.0);
                    setValue(snap(min + (rtl ? 1 - part : part) * (max - min)));
                  }

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: active ? (e) => slide(e.localPosition) : null,
                    onHorizontalDragStart: !active
                        ? null
                        : (e) {
                            setState(() => _dragging = true);
                            slide(e.localPosition);
                          },
                    onHorizontalDragUpdate: !active
                        ? null
                        : (e) => slide(e.localPosition),
                    onHorizontalDragEnd: active ? (_) => _release() : null,
                    onHorizontalDragCancel: active ? _release : null,
                    child: SizedBox(
                      height: 52,
                      child: Stack(
                        fit: StackFit.expand,
                        clipBehavior: Clip.none,
                        children: [
                          RepaintBoundary(
                            child: SpringValue(
                              spring: AppSpring.toggleKnob,
                              value: _dragging ? 1.28 : 1,
                              builder: (_, scale, _) => CustomPaint(
                                painter: _SliderTrack(
                                  fraction,
                                  divisions,
                                  rtl,
                                  scale,
                                  _focused,
                                  c,
                                  widget.playback,
                                ),
                              ),
                            ),
                          ),
                          if (widget.compact && (_dragging || _focused))
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 42,
                              child: IgnorePointer(
                                child: Align(
                                  alignment: AlignmentDirectional(
                                    2 * fraction - 1,
                                    0,
                                  ),
                                  child: bubble,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliderTrack extends CustomPainter {
  _SliderTrack(
    this.fraction,
    this.divisions,
    this.rtl,
    this.scale,
    this.focused,
    this.colors,
    this.playback,
  ) : super(repaint: playback);

  final double fraction;
  final int divisions;
  final bool rtl;
  final double scale;
  final bool focused;
  final LearnColors colors;
  final Animation<double>? playback;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 36) return;
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final left = Offset(18, size.height / 2);
    final right = Offset(size.width - 18, left.dy);
    final progress = playback?.value ?? fraction;
    final thumb = Offset.lerp(left, right, progress)!;
    final pen = Paint()
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final tint = divisions == 0 ? colors.muted : colors.progress;
    canvas.drawLine(left, right, pen..color = colors.fieldBorder);
    if (colors.dark) {
      // The neutral rail separates the progress fill from its outline.
      canvas.drawLine(
        left,
        right,
        pen
          ..strokeWidth = 4
          ..color = colors.raised,
      );
      pen.strokeWidth = 6;
    }
    canvas.drawLine(left, thumb, pen..color = tint);
    if (divisions > 0 && right.dx - left.dx >= divisions * 10) {
      final inactiveTick = colors.dark ? colors.muted : colors.sunken;
      for (var tick = 0; tick <= divisions; tick++) {
        final part = tick / divisions;
        canvas.drawCircle(
          Offset.lerp(left, right, part)!,
          1.4,
          pen..color = part <= progress ? colors.onAccent : inactiveTick,
        );
      }
    }
    if (focused) {
      canvas.drawCircle(
        thumb,
        17,
        Paint()
          ..color = colors.focusRing
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    } else if (scale > 1) {
      canvas.drawCircle(thumb, 18, pen..color = tint.withValues(alpha: .17));
    }
    canvas.drawCircle(thumb, 12 * scale, pen..color = colors.paper);
    canvas.drawCircle(
      thumb,
      10 * scale,
      pen..color = colors.dark && divisions > 0 ? colors.accent : tint,
    );
    canvas.drawCircle(thumb, 3 * scale, pen..color = colors.onAccent);
  }

  @override
  bool shouldRepaint(_SliderTrack old) =>
      old.playback != playback ||
      (playback == null && old.fraction != fraction) ||
      old.divisions != divisions ||
      old.rtl != rtl ||
      old.scale != scale ||
      old.focused != focused ||
      old.colors != colors;
}
