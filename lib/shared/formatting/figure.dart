import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// The single component every numeric market value renders through, so no screen
/// can fall back to the UI face for a price. It always uses the ticker face with
/// tabular figures.
///
/// Rolling digits are off by default (the redesign counts up once via
/// [CountUpFigure] and otherwise changes calmly); pass `roll: true` to opt in.
/// When enabled and the value changes, **only the digits that actually
/// changed** roll to their new character — an unchanged rupee-lakh digit doesn't twitch because
/// the paise moved. Skipped on first build and under reduced motion.
class Figure extends StatefulWidget {
  const Figure(
    this.text, {
    super.key,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w500,
    this.color,
    this.roll = false,
    this.semanticsLabel,
    this.textAlign = TextAlign.left,
  });

  /// A figure that isn't live market data but still belongs in the readout face
  /// (an app version, a static count).
  const Figure.static(
    this.text, {
    super.key,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w500,
    this.color,
    this.semanticsLabel,
    this.textAlign = TextAlign.left,
  }) : roll = false;

  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;
  final bool roll;
  final String? semanticsLabel;
  final TextAlign textAlign;

  @override
  State<Figure> createState() => _FigureState();
}

class _FigureState extends State<Figure> with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Duration? _lastChange;
  late String _from;
  late String _to;

  @override
  void initState() {
    super.initState();
    _from = widget.text;
    _to = widget.text;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.roll &&
        (MediaQuery.disableAnimationsOf(context) ||
            !TickerMode.valuesOf(context).enabled)) {
      _from = _to;
      _controller?.stop();
    }
  }

  @override
  void didUpdateWidget(Figure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text == widget.text && oldWidget.roll == widget.roll) return;
    // A scrubber can change several digits on every frame. Never replay an
    // obsolete value or make a rapid sequence wait for the digits to settle.
    final now = WidgetsBinding.instance.currentFrameTimeStamp;
    final previous = _lastChange;
    _lastChange = now;
    if (!widget.roll ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled ||
        (previous != null && now - previous < AppMotion.digitRoll) ||
        _to.length != widget.text.length) {
      _from = widget.text;
      _to = widget.text;
      _controller?.stop();
      return;
    }
    if (_to == widget.text) return;
    // Static figures and changes with no matching digits need no ticker.
    final controller = _controller ??= (AnimationController(
      vsync: this,
      duration: AppMotion.digitRoll,
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() => _from = _to);
    }));
    _from = _to;
    _to = widget.text;
    controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scaler = AppTextScaler.figuresOf(context);
    final style = AppTypo.ticker(
      fontSize: widget.fontSize,
      fontWeight: widget.fontWeight,
      color: widget.color ?? tokens.textPrimary,
      height: 1.15,
    );

    // Not rolling, or the string changed shape entirely: render plainly. A
    // shape change (12.5 → 112.50) has no per-digit correspondence to animate.
    final controller = _controller;
    if (controller == null || !widget.roll || _from == _to) {
      return Text(
        widget.text,
        textScaler: scaler,
        style: style,
        textAlign: widget.textAlign,
        semanticsLabel: widget.semanticsLabel,
      );
    }

    final lineHeight =
        scaler.scale(widget.fontSize) *
        (MediaQuery.maybeLineHeightScaleFactorOverrideOf(context) ??
            style.height!);
    final progress = controller.drive(CurveTween(curve: AppMotion.ease));
    return Semantics(
      label: widget.semanticsLabel ?? _to,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          for (var i = 0; i < _to.length; i++)
            _from[i] == _to[i]
                ? Text(_to[i], style: style, textScaler: scaler, maxLines: 1)
                : _RollingChar(
                    from: _from[i],
                    to: _to[i],
                    progress: progress,
                    style: style,
                    height: lineHeight,
                  ),
        ],
      ),
    );
  }
}

/// One character sliding from its old value to its new one, clipped to a single
/// line so it reads as a mechanical roll rather than a fade.
class _RollingChar extends StatelessWidget {
  const _RollingChar({
    required this.from,
    required this.to,
    required this.progress,
    required this.style,
    required this.height,
  });

  final String from;
  final String to;
  final Animation<double> progress;
  final TextStyle style;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            SlideTransition(
              position: Tween(
                begin: Offset.zero,
                end: const Offset(0, -1),
              ).animate(progress),
              child: Text(
                from,
                textScaler: AppTextScaler.figuresOf(context),
                style: style,
                maxLines: 1,
              ),
            ),
            SlideTransition(
              position: Tween(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(progress),
              child: Text(
                to,
                textScaler: AppTextScaler.figuresOf(context),
                style: style,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Count once on initial disclosure. Subsequent updates, including a refresh
/// or changing the report week, always show the real value immediately.
class CountUpFigure extends StatefulWidget {
  const CountUpFigure({
    super.key,
    required this.value,
    required this.format,
    this.from = 0,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w600,
    this.color,
    this.semanticsLabel,
    this.textAlign = TextAlign.left,
    this.duration = AppMotion.countUp,
  });

  final double value;

  /// Applied to the interpolated value every frame. Keep it cheap — this runs
  /// at frame rate — and keep the digit count stable across the range, or the
  /// text will change width as it counts (the reason [AppTypo.num] is tabular
  /// in the first place).
  final String Function(double value) format;

  /// Where the first appearance counts from. Zero for a percentage or a score;
  /// a caller showing a large absolute level may want to pass something nearer
  /// the target so the count reads as a settle rather than a slot machine.
  final double from;

  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;
  final String? semanticsLabel;
  final TextAlign textAlign;
  final Duration duration;

  @override
  State<CountUpFigure> createState() => _CountUpFigureState();
}

class _CountUpFigureState extends State<CountUpFigure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late double _from;
  late double _to;
  late final ValueNotifier<String> _label;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _from = widget.from;
    _to = widget.value;
    _label = ValueNotifier(widget.format(_from));
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addListener(_updateLabel);
  }

  // Counts often stay at the same integer across many display frames.
  void _updateLabel() => _label.value = widget.format(_current);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled ||
        _from == _to) {
      _controller.value = 1;
    } else if (!_started) {
      _controller.forward();
    }
    _started = true;
  }

  @override
  void didUpdateWidget(CountUpFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value && oldWidget.from == widget.from) {
      _updateLabel();
      return;
    }
    // D-5: later updates swap instantly (no re-count).
    _controller.stop();
    _from = widget.value;
    _to = widget.value;
    _controller.value = 1;
  }

  double get _current {
    final t = AppMotion.ease.transform(_controller.value.clamp(0.0, 1.0));
    return _from + (_to - _from) * t;
  }

  @override
  void dispose() {
    _controller.dispose();
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = AppTypo.num(
      fontSize: widget.fontSize,
      fontWeight: widget.fontWeight,
      color: widget.color ?? tokens.textPrimary,
      height: 1.0,
    );
    return Semantics(
      label: widget.semanticsLabel ?? widget.format(widget.value),
      excludeSemantics: true,
      child: ValueListenableBuilder(
        valueListenable: _label,
        builder: (context, label, _) => Text(
          label,
          textScaler: AppTextScaler.figuresOf(context),
          style: style,
          textAlign: widget.textAlign,
        ),
      ),
    );
  }
}

/// A label above a value — the terminal convention applied in one place so every
/// data point in the app is captioned the same way.
class LabelledFigure extends StatelessWidget {
  const LabelledFigure({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.fontSize = 14,
    this.alignment = CrossAxisAlignment.start,
  });

  final String label;
  final String value;
  final Color? color;
  final double fontSize;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypo.label(t, color: t.foregroundMuted),
        ),
        const SizedBox(height: AppSpace.xxs),
        Figure(value, fontSize: fontSize, color: color),
      ],
    );
  }
}

// ─── Formatters ────────────────────────────────────────────────────────────

/// Signed, fixed-decimal delta. The sign is part of the string so direction
/// survives where color and glyph are stripped. Uses a true minus, not a hyphen.
String formatDelta(num value, {bool percent = true, int decimals = 2}) {
  final sign = value > 0 ? '↑ +' : value < 0 ? '↓ −' : '';
  return '$sign${_group(value.abs().toStringAsFixed(decimals))}${percent ? '%' : ''}';
}

/// A price or index level, grouped in the Indian convention (12,34,567.80) since
/// this is an Indian-market product.
String formatPrice(num? value, {int decimals = 2}) {
  if (value == null) return '—';
  final body = _group(value.abs().toStringAsFixed(decimals));
  return value < 0 ? '−$body' : body;
}

/// Compact traded volume or value: 1.24Cr, 4.5L, 82.1K.
String formatVolume(num? value) {
  if (value == null) return '—';
  final v = value.abs();
  final (scaled, suffix) = switch (v) {
    >= 10000000 => (v / 10000000, 'Cr'),
    >= 100000 => (v / 100000, 'L'),
    >= 1000 => (v / 1000, 'K'),
    _ => (v, ''),
  };
  if (suffix.isEmpty) return scaled.toStringAsFixed(0);
  return '${scaled.toStringAsFixed(scaled >= 100 ? 0 : 2)}$suffix';
}

String formatDisplayDate(DateTime date, {bool includeYear = true}) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final day = '${date.day} ${months[date.month - 1]}';
  return includeYear ? '$day ${date.year}' : day;
}

String formatClock(DateTime at) {
  final local = at.toLocal();
  final h = local.hour.toString().padLeft(2, '0');
  final m = local.minute.toString().padLeft(2, '0');
  final s = local.second.toString().padLeft(2, '0');
  return '$h:$m:$s';
}

String formatClockShort(DateTime at) {
  final local = at.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

/// Indian digit grouping: the last three digits, then pairs.
String _group(String fixed) {
  if (fixed.contains('e')) return fixed;
  final parts = fixed.split('.');
  var digits = parts.first;
  if (digits.length <= 3) return fixed;

  final tail = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final chunks = <String>[];
  while (head.length > 2) {
    chunks.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) chunks.insert(0, head);

  final grouped = '${chunks.join(',')},$tail';
  return parts.length > 1 ? '$grouped.${parts[1]}' : grouped;
}
