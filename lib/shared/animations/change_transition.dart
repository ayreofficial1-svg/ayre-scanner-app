import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Give newly selected content a short settling motion. The incoming child
/// is readable and interactive immediately. Never retain a departing view.
class ChangeTransition extends StatefulWidget {
  const ChangeTransition({
    super.key,
    required this.change,
    required this.child,
    this.offset = const Offset(0, AppMotion.entranceRise),
  }) : _blink = false;

  /// Momentarily narrow the eye glyph without changing field layout or focus.
  const ChangeTransition.blink({
    super.key,
    required this.change,
    required this.child,
  }) : offset = Offset.zero,
       _blink = true;

  final bool _blink;

  final Object change;
  final Offset offset;
  final Widget child;

  @override
  State<ChangeTransition> createState() => _ChangeTransitionState();
}

class _ChangeTransitionState extends State<ChangeTransition>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _motion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (!_motion && _controller?.isAnimating == true) _controller!.value = 1;
  }

  @override
  void didUpdateWidget(ChangeTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_motion || oldWidget.change == widget.change) return;
    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: widget._blink ? AppMotion.buttonPress : AppMotion.controlChange,
    );
    controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller ?? kAlwaysCompleteAnimation,
    child: widget.child,
    builder: (_, child) {
      final progress = AppMotion.ease.transform(_controller?.value ?? 1);
      if (widget._blink) {
        return Transform.scale(scaleY: 0.55 + 0.45 * progress, child: child);
      }
      return Transform.translate(
        offset: widget.offset * (1 - progress),
        child: child,
      );
    },
  );
}
