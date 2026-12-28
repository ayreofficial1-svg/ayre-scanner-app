import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

// ─── Skeletons ─────────────────────────────────────────────────────────────

/// Show the layout immediately. Fast responses skip motion entirely, and a
/// slow connection gets two quiet pulses before settling back to static.
class SkeletonGroup extends StatefulWidget {
  const SkeletonGroup({super.key, required this.child});
  final Widget child;

  @override
  State<SkeletonGroup> createState() => _SkeletonGroupState();
}

class _SkeletonGroupState extends State<SkeletonGroup>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );
  Timer? _delay;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _delay?.cancel();
      _started = true;
      if (_motion.isAnimating) _motion.value = 0;
    } else if (!_started) {
      _started = true;
      _delay = Timer(const Duration(milliseconds: 320), () {
        _motion.repeat(reverse: true, count: 4);
      });
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: _SkeletonMotion(
      motion: _motion,
      child: widget.child,
    ),
  );
}

class _SkeletonMotion extends InheritedWidget {
  const _SkeletonMotion({required this.motion, required super.child});
  final Animation<double>? motion;

  @override
  bool updateShouldNotify(_SkeletonMotion oldWidget) => motion != oldWidget.motion;
}

/// Standalone placeholders stay still. Grouped bars share one timeline.
class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({
    super.key,
    this.width,
    this.height = 12,
    this.radius = AppRadius.chip,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return CustomPaint(
      painter: _SkeletonPainter(
        motion: context.dependOnInheritedWidgetOfExactType<_SkeletonMotion>()?.motion,
        base: t.skeleton,
        highlight: Color.lerp(t.skeleton, t.surfaceOverlay, 0.58)!,
        radius: radius,
      ),
      child: SizedBox(width: width ?? double.infinity, height: height),
    );
  }
}

/// A solid fill avoids allocating a gradient shader per bar on each frame.
class _SkeletonPainter extends CustomPainter {
  _SkeletonPainter({
    required this.motion,
    required this.base,
    required this.highlight,
    required this.radius,
  }) : super(repaint: motion);

  final Animation<double>? motion;
  final Color base;
  final Color highlight;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final progress = motion?.value ?? 0;
    final paint = Paint()
      ..color = progress == 0
          ? base
          : Color.lerp(base, highlight, AppMotion.easeInOut.transform(progress))!;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);
  }

  @override
  bool shouldRepaint(_SkeletonPainter old) =>
      old.motion != motion ||
      old.base != base ||
      old.highlight != highlight ||
      old.radius != radius;
}

/// A skeleton list row. [tile] adds the leading
/// instrument-tile block for lists whose rows lead with an
/// `AyreInstrumentTile`, so the loaded list doesn't shift sideways.
class SkeletonTickerRow extends StatelessWidget {
  const SkeletonTickerRow({super.key, this.dense = false, this.tile = false});

  final bool dense;
  final bool tile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpace.s21,
        vertical: dense ? AppSpace.sm : AppSpace.row,
      ),
      child: Row(
        children: [
          if (tile) ...const [
            SkeletonBlock(width: 44, height: 44, radius: AppRadius.iconTile),
            SizedBox(width: AppSpace.s13),
          ],
          const Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBlock(width: 74, height: 11),
                SizedBox(height: 5),
                SkeletonBlock(width: 118, height: 9),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              SkeletonBlock(width: 66, height: 11),
              SizedBox(height: 5),
              SkeletonBlock(width: 44, height: 9),
            ],
          ),
        ],
      ),
    );
  }
}
