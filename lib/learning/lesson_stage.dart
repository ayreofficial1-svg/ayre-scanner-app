import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/ayre_charts.dart' show ChartDrawOn;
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

/// All interactive illustrations share the same canvas and one disclosure.
class LessonStage extends StatelessWidget {
  const LessonStage({super.key, required this.child, this.caveat});

  final Widget child;
  final String? caveat;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Material(
      color: Color.alphaBlend(c.sage.withValues(alpha: .25), c.paper),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _Grid(c.line)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RepaintBoundary(child: child),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: c.surface,
                      foregroundColor: c.forest,
                      textStyle: c.meta,
                      minimumSize: const Size(48, 36),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    icon: AyreIcon(AyreGlyph.about, size: 16, color: c.forest),
                    label: const Text('Simplified example'),
                    onPressed: () => showAyreSheet<void>(
                      context: context,
                      builder: (context) => AyreSheet(
                        title: 'Good to know',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 12,
                          children: [
                            if (caveat?.trim().isNotEmpty == true)
                              Text(caveat!, style: c.reading),
                            Text(
                              'These illustrations leave out real-world details. They provide general education only. Check the listed sources for dated study results.',
                              style: c.meta,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Grid extends CustomPainter {
  const _Grid(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color.withValues(alpha: .27)
      ..strokeWidth = .7;
    for (var y = 0.0; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
    for (var x = 0.0; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), pen);
    }
  }

  @override
  bool shouldRepaint(_Grid old) => color != old.color;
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
  Widget build(BuildContext context) => ChartDrawOn(
    builder: (_, progress) =>
        CustomPaint(painter: _RevealedDrawing(painter, progress), child: child),
  );
}

class _RevealedDrawing extends CustomPainter {
  const _RevealedDrawing(this.drawing, this.progress);

  final CustomPainter drawing;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (progress < 1) {
      canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    }
    drawing.paint(canvas, size);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RevealedDrawing old) =>
      old.progress != progress ||
      old.drawing.runtimeType != drawing.runtimeType ||
      drawing.shouldRepaint(old.drawing);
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

  @override
  State<AyreSlider> createState() => _AyreSliderState();
}

class _AyreSliderState extends State<AyreSlider> {
  bool _dragging = false;
  bool _focused = false;
  double? _lastTick;

  void _release() {
    _lastTick = null;
    setState(() => _dragging = false);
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
      if (!MediaQuery.disableAnimationsOf(context)) {
        HapticFeedback.selectionClick();
      }
      widget.onChanged(next);
    }

    final up = snap(value + widget.step);
    final down = snap(value - widget.step);
    void increase() => setValue(up);
    void decrease() => setValue(down);
    final bubble = DecoratedBox(
      decoration: BoxDecoration(
        color: _dragging ? c.forest : c.sage,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        child: Figure(
          display,
          fontWeight: FontWeight.w800,
          fontSize: 16,
          color: _dragging ? c.paper : c.forest,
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
                    Text(widget.title, style: c.label),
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
  const _SliderTrack(
    this.fraction,
    this.divisions,
    this.rtl,
    this.scale,
    this.focused,
    this.colors,
  );

  final double fraction;
  final int divisions;
  final bool rtl;
  final double scale;
  final bool focused;
  final LearnColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 36) return;
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final left = Offset(18, size.height / 2);
    final right = Offset(size.width - 18, left.dy);
    final thumb = Offset.lerp(left, right, fraction)!;
    final pen = Paint()
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final tint = divisions == 0 ? colors.muted : colors.forest;
    canvas.drawLine(left, right, pen..color = colors.line);
    canvas.drawLine(left, thumb, pen..color = tint);
    if (divisions > 0 && right.dx - left.dx >= divisions * 10) {
      for (var tick = 0; tick <= divisions; tick++) {
        final part = tick / divisions;
        canvas.drawCircle(
          Offset.lerp(left, right, part)!,
          1.4,
          pen..color = part <= fraction ? colors.paper : colors.muted,
        );
      }
    }
    if (focused || scale > 1) {
      canvas.drawCircle(thumb, 18, pen..color = tint.withValues(alpha: .17));
    }
    canvas.drawCircle(thumb, 12 * scale, pen..color = colors.paper);
    canvas.drawCircle(thumb, 10 * scale, pen..color = tint);
    canvas.drawCircle(thumb, 3 * scale, pen..color = colors.paper);
  }

  @override
  bool shouldRepaint(_SliderTrack old) =>
      old.fraction != fraction ||
      old.divisions != divisions ||
      old.rtl != rtl ||
      old.scale != scale ||
      old.focused != focused ||
      old.colors.dark != colors.dark ||
      old.colors.forest != colors.forest;
}
