import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

// ─── Entrance ──────────────────────────────────────────────────────────────

/// A short rise and fade, staggered across the first few cards on a screen.
/// Plays once per screen visit.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.index = 0,
    this.animate = true,
    this.fade = true,
    this.offset = const Offset(0, AppMotion.entranceRise),
  });

  final Widget child;
  final int index;
  final bool animate;

  /// Keep time-sensitive content readable from its first frame.
  final bool fade;
  final Offset offset;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  late final Animation<double> _progress;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animate ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _finish();
    } else if (!_started) {
      _start();
    }
  }

  @override
  void didUpdateWidget(Entrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.animate && oldWidget.animate) _finish();
  }

  void _finish() {
    _started = true;
    if (_controller?.isAnimating == true) _controller!.value = 1;
  }

  void _start() {
    _started = true;
    // Keep the stagger inside the ticker so interruption and offstage
    // handling apply to the entire entrance, including its initial delay.
    final delay = AppMotion.entranceStagger * widget.index.clamp(0, 2);
    final total = AppMotion.cardEntrance + delay;
    final controller = AnimationController(vsync: this, duration: total);
    _progress = controller.drive(
      CurveTween(
        curve: Interval(
          delay.inMicroseconds / total.inMicroseconds,
          1,
          curve: AppMotion.ease,
        ),
      ),
    );
    _controller = controller..forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.child;
    final rise = AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (_, child) => Transform.translate(
        offset: widget.offset * (1 - _progress.value),
        child: child,
      ),
    );
    return widget.fade ? FadeTransition(opacity: _progress, child: rise) : rise;
  }
}
