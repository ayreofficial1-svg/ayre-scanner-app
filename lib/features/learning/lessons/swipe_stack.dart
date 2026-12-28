import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/animations/spring.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context)) return;
    // Finish a committed turn if motion is disabled during the exit.
    if (_offset.isAnimating) _offset.stop(canceled: false);
    if (_offset.value != 0) _offset.value = 0;
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _reset([double velocity = 0]) {
    if (_offset.value == 0 && !_offset.isAnimating) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _offset.value = 0;
      return;
    }
    _offset.animateWith(
      SpringSimulation(
        AppSpring.snappy,
        _offset.value,
        0,
        velocity.clamp(-1.5, 1.5),
        snapToEnd: true,
        tolerance: const Tolerance(distance: .001, velocity: .025),
      ),
    );
  }

  VoidCallback? _turnFor(double direction) {
    final forward =
        (direction < 0) == (Directionality.of(context) == TextDirection.ltr);
    return forward ? widget.onNext : widget.onPrevious;
  }

  Future<void> _release(double velocity, double width) async {
    if (_leaving || width <= 0) return;
    final fling = velocity.abs() >= 620;
    final direction = (fling ? velocity : _delta).sign;
    final turn = _turnFor(direction);
    // Flicking a partially dragged card back toward the start cancels.
    if (turn == null ||
        (fling && _delta * velocity < 0) ||
        (!fling && _delta.abs() < width * .18)) {
      _reset(velocity / width);
      return;
    }
    const exit = 1.15;
    final remaining = exit - _offset.value.abs();
    if (!MediaQuery.disableAnimationsOf(context) && remaining > .02) {
      // A quick flick keeps its momentum. Only animate the part of the
      // journey left after the drag, measured in card widths.
      final speed = velocity.abs() / width;
      final ms = (remaining * (180 - speed * 14)).round().clamp(65, 200);
      setState(() => _leaving = true);
      try {
        await _offset
            .animateTo(
              direction * exit,
              duration: Duration(milliseconds: ms),
              curve: fling ? Curves.linear : Curves.easeInQuad,
            )
            .orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() => _leaving = false);
    }
    _offset.value = 0;
    turn();
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    // A paged lesson owns horizontal swipes. Its nested cards already have
    // their own labelled arrows, so leave the page gesture uninterrupted.
    final paged = Scrollable.maybeOf(context, axis: Axis.horizontal) != null;
    return LayoutBuilder(
      builder: (_, constraints) {
        final width = constraints.maxWidth;
        return IgnorePointer(
          ignoring: _leaving,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onHorizontalDragStart: paged ? null : (_) {
              _offset.stop();
              _delta = _offset.value * width;
            },
            onHorizontalDragUpdate: paged ? null : (details) {
              _delta += details.delta.dx;
              if (!reduced && width > 0) {
                final drag = _delta / width;
                // Resist at the end of the deck so an unavailable card
                // can't be dragged fully into view.
                final next = _turnFor(drag) == null
                    ? drag / (1 + 10 * drag.abs())
                    : drag.clamp(-1.15, 1.15);
                if (_offset.value != next) _offset.value = next;
              }
            },
            onHorizontalDragCancel: paged ? null : _reset,
            onHorizontalDragEnd: paged
                ? null
                : (details) => _release(details.primaryVelocity ?? 0, width),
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
                            color: i == 1 ? c.raised : c.sunken,
                            border: Border.all(color: c.line),
                            borderRadius: AppShape.card,
                          ),
                        ),
                      ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AnimatedBuilder(
                      animation: _offset,
                      builder: (_, child) {
                        final position = reduced ? 0.0 : _offset.value;
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationZ(.08 * position)
                            ..setTranslationRaw(width * position, 0, 0),
                          child: child,
                        );
                      },
                      // Dragging moves the card's layer without repainting
                      // its contents at every pointer and spring update.
                      child: RepaintBoundary(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: AppShape.card,
                            border: Border.all(color: c.line),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: widget.child,
                          ),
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
