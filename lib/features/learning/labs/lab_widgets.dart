import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'lab_memory.dart';
import 'lesson_stage.dart' show AyreSlider, LessonStage;

class LearnCanvas extends StatelessWidget {
  const LearnCanvas({super.key, required this.child, this.caption});

  final Widget child;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final contents = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(child: child),
        if (caption != null) ...[
          const SizedBox(height: 8),
          AyreText(caption!, style: c.meta),
        ],
      ],
    );
    // The activity already groups its prompt, diagram and controls.
    if (context.findAncestorWidgetOfExactType<LessonStage>() != null) {
      return contents;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: AppShape.card,
      ),
      child: Padding(padding: const EdgeInsets.all(14), child: contents),
    );
  }
}

typedef LearnBar = ({String label, double value, String display, Color color});

class LearnBars extends StatelessWidget {
  const LearnBars({
    super.key,
    required this.items,
    this.scale,
    this.signed = false,
  });

  final List<LearnBar> items;
  final double? scale;
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final maximum = items.fold<double>(
      scale ?? 0,
      (high, item) => math.max(high, item.value.abs()),
    );
    final centred = signed || items.any((item) => item.value < 0);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    Widget bar(LearnBar item) {
      final fill = FractionallySizedBox(
        widthFactor: maximum > 0 ? item.value.abs() / maximum : 0,
        alignment: item.value < 0
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: ColoredBox(color: item.color),
      );
      if (!centred) return fill;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: item.value < 0 ? fill : const SizedBox.shrink()),
          ColoredBox(color: c.muted, child: const SizedBox(width: 2)),
          Expanded(child: item.value > 0 ? fill : const SizedBox.shrink()),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (centred)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              rtl ? 'Gain  ←  0  →  Loss' : 'Loss  ←  0  →  Gain',
              style: c.meta,
              textAlign: TextAlign.center,
            ),
          ),
        for (final (index, item) in items.indexed) ...[
          if (index > 0) const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              AyreText(
                item.label,
                style: c.meta.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              AyreText(
                item.display,
                style: c.label.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: ColoredBox(
              color: c.sunken,
              child: SizedBox(height: 14, child: bar(item)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Automatically draw a new example when requested. Reduced motion always
/// starts with the completed diagram and leaves manual scrubbing available.
class LearnPlayback extends StatefulWidget {
  const LearnPlayback({
    super.key,
    required this.builder,
    this.duration = const Duration(seconds: 4),
    this.autoPlay = false,
    this.steps,
    this.onComplete,
  }) : assert(steps == null || steps > 0);

  final Widget Function(BuildContext, double) builder;
  final Duration duration;
  final bool autoPlay;

  /// For charts that advance in whole trades, days, or flips. Continuous
  /// illustrations leave this unset and still draw every frame.
  final int? steps;
  final VoidCallback? onComplete;

  @override
  State<LearnPlayback> createState() => _LearnPlaybackState();
}

class _LearnPlaybackState extends State<LearnPlayback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  final _frame = ValueNotifier(1.0);
  final _controls = ValueNotifier((playing: false, complete: true));
  final _percent = ValueNotifier(100);
  bool _playWhenVisible = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    final saved = LabMemory.read(context, LabMemory.playback, -1.0);
    _playWhenVisible = saved < 0 && widget.autoPlay;
    _clock =
        AnimationController(
            vsync: this,
            value: saved < 0 ? 1 : saved.clamp(0.0, 1.0),
            duration: widget.duration,
          )
          ..addListener(_syncProgress)
          ..addStatusListener(_onStatus);
    _syncProgress();
  }

  void _syncProgress() {
    final t = _clock.value;
    final steps = widget.steps;
    // Redraw a discrete diagram only when its visible data changes. The
    // scrubber paints from the clock directly, independent of these steps.
    _frame.value = steps == null ? t : (t * steps).round() / steps;
    _controls.value = (
      playing: _playing && !_clock.isCompleted,
      complete: _clock.isCompleted,
    );
    _percent.value = (100 * t).round();
  }

  void _remember() => LabMemory.save(context, LabMemory.playback, _clock.value);

  void _onStatus(AnimationStatus status) {
    if (!_playing || status != AnimationStatus.completed) return;
    _playing = false;
    _remember();
    if (widget.onComplete == null ||
        !TickerMode.valuesOf(context).enabled ||
        ModalRoute.isCurrentOf(context) == false ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final box = context.findRenderObject();
    if (box is RenderBox && box.attached && box.hasSize) {
      final bounds = box.localToGlobal(Offset.zero) & box.size;
      if (bounds.overlaps(Offset.zero & MediaQuery.sizeOf(context))) {
        widget.onComplete?.call();
      }
    }
  }

  void _seek(double position) {
    _playing = _playWhenVisible = false;
    _clock.value = position.clamp(0.0, 1.0).toDouble();
    _remember();
  }

  void _play() {
    _playWhenVisible = false;
    _playing = true;
    _clock.forward(from: _clock.isCompleted ? 0 : _clock.value);
    _syncProgress();
  }

  void _pause({bool resume = false}) {
    _playing = false;
    _playWhenVisible = resume;
    _clock.stop();
    _syncProgress();
    _remember();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible =
        LabFields.isActive(context) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_playing || _playWhenVisible) {
        _playing = _playWhenVisible = false;
        _clock.value = 1;
      }
    } else if (!visible && _playing) {
      _pause(resume: true);
    } else if (visible && _playWhenVisible) {
      _play();
    }
  }

  @override
  void didUpdateWidget(LearnPlayback oldWidget) {
    super.didUpdateWidget(oldWidget);
    _clock.duration = widget.duration;
    if (oldWidget.steps != widget.steps) _syncProgress();
  }

  @override
  void dispose() {
    _clock.dispose();
    _frame.dispose();
    _controls.dispose();
    _percent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder(
          valueListenable: _controls,
          builder: (context, controls, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!reduceMotion)
                    TextButton.icon(
                      onPressed: controls.complete
                          ? null
                          : () => _playing ? _pause() : _play(),
                      icon: AyreIcon(
                        controls.playing ? AyreGlyph.pause : AyreGlyph.play,
                      ),
                      label: Text(controls.playing ? 'Pause' : 'Play'),
                    )
                  else
                    TextButton(
                      onPressed: controls.complete
                          ? null
                          : () =>
                                _seek(_clock.value + 1 / (widget.steps ?? 10)),
                      child: const Text('Next frame'),
                    ),
                  TextButton.icon(
                    onPressed: () {
                      _seek(0);
                      if (!reduceMotion) _play();
                    },
                    icon: const AyreIcon(AyreGlyph.refresh),
                    label: const Text('Replay'),
                  ),
                  ValueListenableBuilder(
                    valueListenable: _percent,
                    builder: (context, percent, _) => AyreText(
                      '$percent%',
                      style: LearnColors.of(context).meta,
                    ),
                  ),
                ],
              ),
              ValueListenableBuilder(
                valueListenable: _percent,
                builder: (context, percent, _) => AyreSlider(
                  title: 'Illustration playback',
                  compact: true,
                  min: 0,
                  max: 1,
                  step: .01,
                  value: percent / 100,
                  playback: _clock.view,
                  format: (v) => '${(v * 100).round()}%',
                  onChanged: _seek,
                ),
              ),
            ],
          ),
        ),
        ValueListenableBuilder(
          valueListenable: _frame,
          builder: (context, t, _) => widget.builder(context, t),
        ),
      ],
    );
  }
}
