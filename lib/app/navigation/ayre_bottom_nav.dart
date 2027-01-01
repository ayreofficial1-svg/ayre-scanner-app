import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_nav_metrics.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

export 'package:ayre_scanner/shared/layout/ayre_nav_metrics.dart'
    show NavDestination, kNavDestinations;

part 'ayre_dock_painter.dart';

/// A stable handle shared by dock and rail destinations.
Key navDestinationKey(String label) => ValueKey('nav-destination-$label');

/// The destinations switch immediately. One timeline moves the crest, traces
/// the icon and reveals its name without moving the controls or the page.
class AyreBottomNav extends StatefulWidget {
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
  State<AyreBottomNav> createState() => _AyreBottomNavState();
}

class _AyreBottomNavState extends State<AyreBottomNav>
    with SingleTickerProviderStateMixin {
  late final _timeline = AnimationController(
    vsync: this,
    duration: AppMotion.dockSelection,
    value: 1,
  );
  late _DockFrame _start = _DockFrame.rest(widget.selectedIndex);
  // Retain the painted outline across rebuilds that don't require a repaint.
  final _wave = Path();

  bool get _animate =>
      !MediaQuery.disableAnimationsOf(context) &&
      TickerMode.valuesOf(context).enabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_animate) _timeline.value = 1;
  }

  @override
  void didUpdateWidget(AyreBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex == widget.selectedIndex) return;
    if (!_animate) {
      _timeline.value = 1;
      return;
    }
    // Interrupt a running transition at its actual painted pose.
    _start = _start.at(oldWidget.selectedIndex, _timeline.value);
    _timeline.forward(from: 0);
  }

  @override
  void dispose() {
    _timeline.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final safe = MediaQuery.viewPaddingOf(context);
    final dock = widget.layout ?? AyreNavMetrics.dockLayoutOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle(Theme.of(context).brightness).copyWith(
        systemNavigationBarColor: t.mast.fill,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: RepaintBoundary(
        // The shell scrolls beneath the dock. Only the wave covers the page.
        child: CustomPaint(
          painter: _DockPainter(
            wave: _wave,
            timeline: _timeline,
            start: _start,
            selected: widget.selectedIndex,
            dock: dock,
            safe: safe,
            rtl: Directionality.of(context) == TextDirection.rtl,
            highContrast: MediaQuery.highContrastOf(context),
            surface: t.mast.fill,
            ink: t.mast.ink,
            dash: t.highlight,
          ),
          child: Padding(
            padding: safe.copyWith(top: 0),
            child: Center(heightFactor: 1, child: _targets(context, dock)),
          ),
        ),
      ),
    );
  }

  Widget _targets(BuildContext context, AyreDockLayout dock) {
    final index = widget.selectedIndex;
    return SizedBox(
      width: dock.width,
      height: AyreNavMetrics.barHeightFor(layout: dock),
      child: FocusTraversalGroup(
        policy: ReadingOrderTraversalPolicy(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < kNavDestinations.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    top:
                        (i == index ? 12 : AyreNavMetrics.crestHeight) *
                        dock.scale,
                  ),
                  child: _NavItem(
                    key: navDestinationKey(kNavDestinations[i].label),
                    index: i,
                    destination: kNavDestinations[i],
                    selected: i == index,
                    dockLabel: _dockLabel(context, dock, i),
                    onTap: () => _handleTap(
                      context,
                      i,
                      index,
                      widget.onSelected,
                      widget.onReselected,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget? _dockLabel(BuildContext context, AyreDockLayout dock, int index) {
    final selected = index == widget.selectedIndex;
    final from = _start.tabs[index].label;
    if (!selected && from == 0) return null;

    return Positioned(
      left: AyreNavMetrics.labelPadding,
      right: AyreNavMetrics.labelPadding,
      bottom: AyreNavMetrics.dockLabelBottom,
      height: dock.labelHeight,
      child: AnimatedBuilder(
        animation: _timeline,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            kNavDestinations[index].label,
            style: AyreNavMetrics.dockLabelStyleOf(context),
            maxLines: 1,
          ),
        ),
        builder: (_, child) {
          final ms = _timeline.value * AppMotion.dockSelection.inMilliseconds;
          final amount = _DockMotion.label(ms, from, selected);
          if (amount == 0) return const SizedBox.shrink();
          return Transform.translate(
            offset: Offset(0, 4 * (1 - amount)),
            child: Opacity(opacity: amount, child: child),
          );
        },
      ),
    );
  }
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

/// Labelled, scrollable counterpart for large windows.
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
    this.dockLabel,
    this.labelHeight,
  });

  final int index;
  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  final Widget? dockLabel;

  /// The large-window rail reserves a permanent caption under every icon.
  final double? labelHeight;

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
    final rail = widget.labelHeight != null;
    final feedback = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: _pressed ? 1 : (_hovered ? 0.6 : 0)),
      duration: reduceMotion
          ? Duration.zero
          : (_pressed ? AppMotion.pressIn : AppMotion.buttonPress),
      curve: AppMotion.ease,
      builder: (_, strength, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: (rail ? t.accentInk : t.mast.ink).withValues(
            alpha: 0.10 * strength,
          ),
          shape: rail ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: rail
              ? BorderRadius.circular(AyreNavMetrics.slotRadius)
              : null,
          border: _focused
              ? Border.all(color: rail ? t.focusRing : t.mast.ink, width: 2)
              : null,
        ),
      ),
    );

    final Widget content;
    if (!rail) {
      content = Stack(
        fit: StackFit.expand,
        children: [
          Padding(padding: const EdgeInsets.all(3), child: feedback),
          ?widget.dockLabel,
        ],
      );
    } else {
      final icon = AnimatedScale(
        scale: reduceMotion ? 1 : (_pressed ? 0.93 : (selected ? 1.045 : 1)),
        duration: reduceMotion
            ? Duration.zero
            : (_pressed ? AppMotion.pressIn : AppMotion.controlChange),
        curve: AppMotion.ease,
        child: AyreIcon(
          widget.destination.glyph,
          size: AyreNavMetrics.glyphSize,
          strokeWidth: selected ? 2.5 : AyreIcon.navStroke,
          color: color,
        ),
      );

      final caption = SizedBox(
        height: widget.labelHeight,
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AyreNavMetrics.labelPadding,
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
