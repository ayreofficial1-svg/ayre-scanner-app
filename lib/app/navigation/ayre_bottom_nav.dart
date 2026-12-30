import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_nav_metrics.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

export 'package:ayre_scanner/shared/layout/ayre_nav_metrics.dart'
    show NavDestination, kNavDestinations;

/// A stable handle shared by dock and rail destinations.
Key navDestinationKey(String label) => ValueKey('nav-destination-$label');

/// A floating bar with one lifted icon. All four labels stay visible and
/// their hit targets stay fixed when the selection moves.
class AyreBottomNav extends StatelessWidget {
  const AyreBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.onReselected,
    this.layout,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ValueChanged<int>? onReselected;
  final AyreDockLayout? layout;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final safe = MediaQuery.viewPaddingOf(context);
    final dock = layout ?? AyreNavMetrics.dockLayoutOf(context);
    final height = AyreNavMetrics.barHeightFor(
      labelHeight: dock.labelHeight,
      bottomInset: safe.bottom,
    );

    // The device gesture area now meets the page, below the floating bar.
    // Keep this override local to the dock so full-screen routes are unaffected.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle(Theme.of(context).brightness)
          .copyWith(systemNavigationBarColor: t.background),
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [t.background.withValues(alpha: 0), t.background],
              stops: [0, AyreNavMetrics.surfaceTop / height],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(left: safe.left, right: safe.right),
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: AyreNavMetrics.dockWidthOf(context),
                height: AyreNavMetrics.dockItemHeightFor(dock.labelHeight),
                child: _DockItems(
                  layout: dock,
                  selectedIndex: selectedIndex,
                  onSelected: onSelected,
                  onReselected: onReselected,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItems extends StatefulWidget {
  const _DockItems({
    required this.layout,
    required this.selectedIndex,
    required this.onSelected,
    required this.onReselected,
  });

  final AyreDockLayout layout;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ValueChanged<int>? onReselected;

  @override
  State<_DockItems> createState() => _DockItemsState();
}

/// Only the incoming and outgoing destinations need to move. The painter
/// and each glyph listen to the same values, even when a tap interrupts one.
class _DockItemsState extends State<_DockItems> with TickerProviderStateMixin {
  late final _lifts = List.generate(
    kNavDestinations.length,
    (i) => AnimationController(
      vsync: this,
      value: i == widget.selectedIndex ? 1 : 0,
      duration: AppMotion.navMarker,
    ),
  );
  late final _repaint = Listenable.merge(_lifts);
  bool _motion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (!_motion) _settle();
  }

  void _settle() {
    for (var i = 0; i < _lifts.length; i++) {
      _lifts[i].value = i == widget.selectedIndex ? 1 : 0;
    }
  }

  @override
  void didUpdateWidget(_DockItems oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex == widget.selectedIndex) return;
    if (!_motion) {
      _settle();
      return;
    }
    _lifts[oldWidget.selectedIndex].animateTo(0, curve: AppMotion.ease);
    _lifts[widget.selectedIndex].animateTo(1, curve: AppMotion.ease);
  }

  @override
  void dispose() {
    for (final lift in _lifts) {
      lift.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layout = widget.layout;
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _DockPainter(
                  tokens: context.tokens,
                  widths: layout.widths,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                  highContrast: MediaQuery.highContrastOf(context),
                  lifts: _lifts,
                  repaint: _repaint,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AyreNavMetrics.horizontalPadding,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < kNavDestinations.length; i++)
                  SizedBox(
                    width: layout.widths[i],
                    child: _NavItem(
                      key: navDestinationKey(kNavDestinations[i].label),
                      index: i,
                      destination: kNavDestinations[i],
                      selected: i == widget.selectedIndex,
                      onTap: () => _handleTap(
                        context,
                        i,
                        widget.selectedIndex,
                        widget.onSelected,
                        widget.onReselected,
                      ),
                      labelHeight: layout.labelHeight,
                      lift: _lifts[i],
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

/// A single continuous edge curves below the lifted icon. Paint the recess
/// over the actual slot centre, including any space borrowed by longer labels.
class _DockPainter extends CustomPainter {
  const _DockPainter({
    required this.tokens,
    required this.widths,
    required this.rtl,
    required this.highContrast,
    required this.lifts,
    required super.repaint,
  });

  final AppThemeTokens tokens;
  final List<double> widths;
  final bool rtl;
  final bool highContrast;
  final List<Animation<double>> lifts;

  @override
  void paint(Canvas canvas, Size size) {
    const top = AyreNavMetrics.surfaceTop;
    const pad = AyreNavMetrics.horizontalPadding;
    const depth = AyreNavMetrics.activeCenter + AyreNavMetrics.wellRadius - top;
    final w = size.width;
    final h = size.height;
    if (w <= 2 * pad) return;
    final corner = math.min(AppRadius.card, math.min(w / 2, (h - top) / 2));
    final first = rtl ? widths.length - 1 : 0;
    final last = rtl ? 0 : widths.length - 1;
    // At either end the shoulder shares space with the outer corner.
    final left = corner + (pad - corner) * lifts[first].value;
    final right = corner + (pad - corner) * lifts[last].value;
    final path = Path()
      ..moveTo(0, top + left)
      ..arcToPoint(Offset(left, top), radius: Radius.circular(left));
    var start = pad;
    for (var j = 0; j < widths.length; j++) {
      final i = rtl ? widths.length - 1 - j : j;
      final width = widths[i];
      final x = start + width / 2;
      start += width;
      final d = depth * lifts[i].value;
      if (d <= 0) continue;
      const shoulder = 34.0;
      final half = math.min(shoulder, width / 2);
      final startGap = math.min(half, x - left);
      final endGap = math.min(half, w - right - x);
      // In tight slots keep the sides steep enough to clear the circle.
      // The outermost control point (.8) must stay inside its own shoulder.
      final a = math.min(shoulder, startGap / .8);
      final b = math.min(shoulder, endGap / .8);
      path
        ..lineTo(x - startGap, top)
        ..cubicTo(
          x - .72 * a,
          top,
          x - .8 * a,
          top + .34 * d,
          x - .62 * a,
          top + .65 * d,
        )
        ..cubicTo(x - .48 * a, top + .9 * d, x - .25 * a, top + d, x, top + d)
        ..cubicTo(
          x + .25 * b,
          top + d,
          x + .48 * b,
          top + .9 * d,
          x + .62 * b,
          top + .65 * d,
        )
        ..cubicTo(x + .8 * b, top + .34 * d, x + .72 * b, top, x + endGap, top);
    }
    final bottom = Radius.circular(corner);
    path
      ..lineTo(w - right, top)
      ..arcToPoint(Offset(w, top + right), radius: Radius.circular(right))
      ..lineTo(w, h - corner)
      ..arcToPoint(Offset(w - corner, h), radius: bottom)
      ..lineTo(corner, h)
      ..arcToPoint(Offset(0, h - corner), radius: bottom)
      ..close();
    if (!tokens.isDark && !highContrast) {
      canvas.drawShadow(
        path,
        tokens.shadowColor.withValues(alpha: .20),
        5,
        false,
      );
    }
    canvas.drawPath(path, Paint()..color = tokens.navBg);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = highContrast ? tokens.foregroundMuted : tokens.navHairline
        ..strokeWidth = highContrast ? 1.5 : 1,
    );
  }

  @override
  bool shouldRepaint(_DockPainter old) =>
      old.widths != widths ||
      old.tokens != tokens ||
      old.lifts != lifts ||
      old.rtl != rtl ||
      old.highContrast != highContrast;
}

void _handleTap(
  BuildContext context,
  int index,
  int selectedIndex,
  ValueChanged<int> onSelected,
  ValueChanged<int>? onReselected,
) {
  if (index == selectedIndex) {
    onReselected?.call(index);
    return;
  }
  AppHaptics.selection(context);
  onSelected(index);
}

/// Large-window (at/above the two-column pivot) counterpart to
/// [AyreBottomNav]: the same items, colours, states and semantics, stacked
/// vertically in a scrollable column on a card surface with a hairline
/// divider and a small vertical saffron marker.
class AyreNavRail extends StatelessWidget {
  const AyreNavRail({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.onReselected,
    this.layout,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ValueChanged<int>? onReselected;

  final AyreRailLayout? layout;

  static const double width = AyreNavMetrics.railWidth;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final rail = layout ?? AyreNavMetrics.railLayoutOf(context);
    final width = rail.width;
    final labelHeight = rail.labelHeight;

    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.navMarker;
    const gap = AppSpace.xxs;
    const railTop = AppSpace.s13;
    final itemHeight = math.max(
      AyreNavMetrics.railItemMinHeight,
      16 + AyreNavMetrics.slotHeight + AyreNavMetrics.labelGap + labelHeight,
    );
    final leftToRight = Directionality.of(context) == TextDirection.ltr;
    final padding = MediaQuery.paddingOf(context);
    final leadingInset = leftToRight ? padding.left : padding.right;

    return Container(
      width: width + leadingInset,
      height: double.infinity,
      decoration: BoxDecoration(
        color: t.navBg,
        border: BorderDirectional(end: BorderSide(color: t.navHairline)),
      ),
      child: SafeArea(
        left: leftToRight,
        right: !leftToRight,
        child: Center(
          child: SingleChildScrollView(
            child: FocusTraversalGroup(
              policy: ReadingOrderTraversalPolicy(),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: railTop),
                    child: Column(
                      children: [
                        for (var i = 0; i < kNavDestinations.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: gap),
                            child: SizedBox(
                              height: itemHeight,
                              child: _NavItem(
                                key: navDestinationKey(
                                  kNavDestinations[i].label,
                                ),
                                index: i,
                                destination: kNavDestinations[i],
                                selected: i == selectedIndex,
                                onTap: () => _handleTap(
                                  context,
                                  i,
                                  selectedIndex,
                                  onSelected,
                                  onReselected,
                                ),
                                labelHeight: labelHeight,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  PositionedDirectional(
                    start: 0,
                    top: railTop + gap + 8,
                    width: AyreNavMetrics.markerHeight,
                    height: AyreNavMetrics.slotHeight,
                    child: AnimatedSlide(
                      key: ValueKey((itemHeight, duration)),
                      duration: duration,
                      curve: AppMotion.ease,
                      offset: Offset(
                        0,
                        selectedIndex *
                            (itemHeight + 2 * gap) /
                            AyreNavMetrics.slotHeight,
                      ),
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.notch,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One destination, shared by the dock and the rail so states, semantics and
/// focus cannot drift. The whole slot is the hit target.
class _NavItem extends StatefulWidget {
  const _NavItem({
    super.key,
    required this.index,
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.labelHeight,
    this.lift,
  });

  final int index;
  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final double labelHeight;

  /// Only the bottom bar lifts its active icon. A rail item stays centred.
  final Animation<double>? lift;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final selected = widget.selected;
    final color = selected ? t.accentInk : t.foregroundMuted;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    final label = widget.destination.label;
    final lift = widget.lift;
    final rail = lift == null;
    final pressScale = rail ? 0.93 : 0.95;
    final icon = AnimatedScale(
      scale: reduceMotion
          ? 1
          : (_pressed ? pressScale : (selected ? 1.045 : 1)),
      duration: reduceMotion
          ? Duration.zero
          : (_pressed ? AppMotion.pressIn : AppMotion.controlChange),
      curve: AppMotion.ease,
      child: AyreIcon(
        widget.destination.glyph,
        size: rail ? AyreNavMetrics.glyphSize : AyreNavMetrics.dockGlyphSize,
        strokeWidth: selected ? (rail ? 2.5 : 2.1) : AyreIcon.navStroke,
        color: selected && !rail ? t.mast.ink : color,
      ),
    );

    // The entire target remains interactive even as its icon rises.
    final feedback = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: _pressed ? 1 : (_hovered ? 0.6 : 0)),
      duration: reduceMotion
          ? Duration.zero
          : (_pressed ? AppMotion.pressIn : AppMotion.buttonPress),
      curve: AppMotion.ease,
      builder: (_, strength, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: t.accentInk.withValues(alpha: 0.10 * strength),
          borderRadius: rail
              ? BorderRadius.circular(AyreNavMetrics.slotRadius)
              : AppShape.field,
          border: _focused ? Border.all(color: t.focusRing, width: 2) : null,
        ),
      ),
    );

    final caption = SizedBox(
      height: widget.labelHeight,
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: rail
              ? AyreNavMetrics.labelPadding
              : AyreNavMetrics.dockLabelPadding,
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: Text(
            label,
            style: AyreNavMetrics.labelStyleOf(context, color: color),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );

    final Widget content;
    if (rail) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: AyreNavMetrics.slotWidth,
              height: AyreNavMetrics.slotHeight,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: selected ? 1 : 0),
                      duration: reduceMotion
                          ? Duration.zero
                          : AppMotion.controlChange,
                      curve: AppMotion.ease,
                      builder: (_, amount, _) {
                        if (amount == 0) return const SizedBox.shrink();
                        final tint = DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.navSelection.withValues(
                              alpha: t.navSelection.a * amount,
                            ),
                            borderRadius: BorderRadius.circular(
                              AyreNavMetrics.slotRadius,
                            ),
                          ),
                        );
                        if (amount == 1) return tint;
                        return Transform.scale(
                          scale: 0.86 + 0.14 * amount,
                          child: tint,
                        );
                      },
                    ),
                  ),
                  Positioned.fill(child: feedback),
                  icon,
                ],
              ),
            ),
            const SizedBox(height: AyreNavMetrics.labelGap),
            caption,
          ],
        ),
      );
    } else {
      final highContrast = MediaQuery.highContrastOf(context);
      content = Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 2,
            right: 2,
            top: selected ? 0 : AyreNavMetrics.surfaceTop,
            bottom: 3,
            child: feedback,
          ),
          Positioned(
            top: AyreNavMetrics.activeCenter - AyreNavMetrics.activeRadius,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedBuilder(
                animation: lift,
                child: SizedBox.square(
                  dimension: 2 * AyreNavMetrics.activeRadius,
                  child: CustomPaint(
                    painter: selected
                        ? _ActiveCircle(t, highContrast: highContrast)
                        : null,
                    child: Center(child: icon),
                  ),
                ),
                builder: (_, child) {
                  const distance =
                      AyreNavMetrics.restingCenter -
                      AyreNavMetrics.activeCenter;
                  return Transform.translate(
                    offset: Offset(0, distance * (1 - lift.value)),
                    child: Transform.scale(
                      scale: selected ? .82 + .18 * lift.value : 1,
                      child: child,
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            top: AyreNavMetrics.labelTop,
            left: 0,
            right: 0,
            child: caption,
          ),
        ],
      );
    }

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      hint: 'Tab ${widget.index + 1} of ${kNavDestinations.length}',
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        preferBelow: false,
        excludeFromSemantics: true,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          onShowHoverHighlight: (v) => setState(() => _hovered = v),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onTap();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// The Forest circle and saffron arc move with the icon. The arc sits inside
/// the lower rim, away from both the glyph and its text.
class _ActiveCircle extends CustomPainter {
  const _ActiveCircle(this.tokens, {required this.highContrast});

  final AppThemeTokens tokens;
  final bool highContrast;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    if (radius <= 4) return;
    canvas.drawCircle(center, radius, Paint()..color = tokens.mast.fill);
    if (tokens.isDark || highContrast) {
      canvas.drawCircle(
        center,
        radius - .75,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = highContrast ? 1.5 : 1
          ..color = highContrast ? tokens.focusRing : tokens.sectionInk,
      );
    }
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 3.5),
      math.pi / 3,
      math.pi / 3,
      false,
      Paint()
        ..color = tokens.notch
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ActiveCircle old) =>
      tokens != old.tokens || highContrast != old.highContrast;
}
