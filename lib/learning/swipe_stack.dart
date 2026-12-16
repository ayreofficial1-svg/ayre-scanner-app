import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../widgets/spring.dart';
import 'learn_design.dart';

/// A content-sized deck. The parent owns the current card and exposes
/// equivalent previous / next controls for people who prefer taps.
class SwipeStack extends StatefulWidget {
  const SwipeStack({
    super.key,
    required this.child,
    this.onPrevious,
    this.onNext,
  });

  final Widget child;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  State<SwipeStack> createState() => _SwipeStackState();
}

class _SwipeStackState extends State<SwipeStack>
    with SingleTickerProviderStateMixin {
  late final _offset = AnimationController.unbounded(vsync: this);
  bool _leaving = false;
  double _delta = 0;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _reset() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _offset.value = 0;
      return;
    }
    _offset.animateWith(
      SpringSimulation(AppSpring.toggleKnob, _offset.value, 0, 0),
    );
  }

  Future<void> _release(double velocity, double width) async {
    if (_leaving) return;
    final displacement = velocity.abs() > 620 ? velocity : _delta;
    final forward =
        (displacement < 0) == (Directionality.of(context) == TextDirection.ltr);
    final turn = forward ? widget.onNext : widget.onPrevious;
    if (turn == null || (_delta.abs() < width * .18 && velocity.abs() < 620)) {
      _reset();
      return;
    }
    if (!MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.selectionClick();
      setState(() => _leaving = true);
      try {
        await _offset
            .animateTo(
              displacement.sign * 1.32,
              duration: const Duration(milliseconds: 205),
              curve: Curves.easeInCubic,
            )
            .orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      _offset.value = 0;
      setState(() => _leaving = false);
    }
    turn();
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (_, constraints) {
        final width = constraints.maxWidth;
        return IgnorePointer(
          ignoring: _leaving,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onHorizontalDragStart: (_) {
              _offset.stop();
              _delta = _offset.value * width;
            },
            onHorizontalDragUpdate: (details) {
              _delta += details.delta.dx;
              if (!reduced && width > 0) {
                _offset.value = (_delta / width).clamp(-1.15, 1.15);
              }
            },
            onHorizontalDragCancel: _reset,
            onHorizontalDragEnd: (details) =>
                _release(details.primaryVelocity ?? 0, width),
            child: ClipRect(
              child: Stack(
                children: [
                  if (widget.onNext != null || widget.onPrevious != null)
                    for (final i in [2, 1])
                      Positioned(
                        left: i * 9.0,
                        right: i * 9.0,
                        top: 9.0 * i,
                        bottom: 10.0 - i * 5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: i == 1 ? c.sage : c.line,
                            border: Border.all(color: c.line),
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AnimatedBuilder(
                      animation: _offset,
                      builder: (_, child) => Transform.translate(
                        offset: reduced
                            ? Offset.zero
                            : Offset(width * _offset.value, 0),
                        child: Transform.rotate(
                          angle: reduced ? 0 : .08 * _offset.value,
                          child: child,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.paper,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: c.line),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: widget.child,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
