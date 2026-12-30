import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_nav_metrics.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

export 'package:ayre_scanner/shared/layout/ayre_nav_metrics.dart'
    show NavDestination, kNavDestinations;

/// A stable handle shared by dock and rail destinations.
Key navDestinationKey(String label) => ValueKey('nav-destination-$label');

/// The always-visible bottom navigation: a full-width card dock with a 1px
/// top border and 26px top corners, flush with the window bottom.
///
/// Labels wrap within one row at large text sizes. The marker and the
/// full-width hit targets stay aligned across all four destinations.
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
    final insets = MediaQuery.viewPaddingOf(context);
    final highContrast = MediaQuery.highContrastOf(context);

    final dock = layout ?? AyreNavMetrics.dockLayoutOf(context);
    final labelHeight = dock.labelHeight;
    final inset = insets.bottom;
    final barHeight = AyreNavMetrics.barHeightFor(
      labelHeight: labelHeight,
      bottomInset: inset,
    );

    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color: t.navBg,
        borderRadius: AppShape.sheetTop,
        border: Border.all(
          color: highContrast ? t.foregroundMuted : t.navHairline,
        ),
      ),
      child: SizedBox(
        height: barHeight,
        child: Padding(
          padding: EdgeInsets.only(
            left: AyreNavMetrics.horizontalPadding + insets.left,
            right: AyreNavMetrics.horizontalPadding + insets.right,
          ),
          child: _DockItems(
            widths: dock.widths,
            selectedIndex: selectedIndex,
            onSelected: onSelected,
            onReselected: onReselected,
            labelHeight: labelHeight,
          ),
        ),
      ),
    );

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: AyreNavMetrics.dockWidthFor(MediaQuery.sizeOf(context).width),
        ),
        child: ClipRRect(borderRadius: AppShape.sheetTop, child: surface),
      ),
    );
  }
}

class _DockItems extends StatelessWidget {
  const _DockItems({
    required this.widths,
    required this.selectedIndex,
    required this.onSelected,
    required this.onReselected,
    required this.labelHeight,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ValueChanged<int>? onReselected;
  final double labelHeight;
  final List<double> widths;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final count = kNavDestinations.length;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final items = Row(
      children: [
        for (var i = 0; i < count; i++)
          SizedBox(
            width: widths[i],
            child: _NavItem(
              key: navDestinationKey(kNavDestinations[i].label),
              index: i,
              destination: kNavDestinations[i],
              selected: i == selectedIndex,
              onTap: () => _handleTap(
                context, i, selectedIndex, onSelected, onReselected,
              ),
              labelHeight: labelHeight,
              vertical: false,
            ),
          ),
      ],
    );

    final slotWidth = widths.first;
    // Anchor to the first slot and translate in paint, keeping the
    // destination rows out of layout while the marker moves.
    final direction = Directionality.of(context) == TextDirection.ltr
        ? 1
        : -1;
    final shift =
        direction *
        (widths.take(selectedIndex).fold<double>(0, (sum, w) => sum + w) +
            (widths[selectedIndex] - slotWidth) / 2);
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          items,
          PositionedDirectional(
            start: (slotWidth - AyreNavMetrics.markerWidth) / 2,
            top: 0,
            width: AyreNavMetrics.markerWidth,
            height: AyreNavMetrics.markerHeight,
            child: AnimatedSlide(
              key: ValueKey((slotWidth, direction, reduceMotion)),
              offset: Offset(shift / AyreNavMetrics.markerWidth, 0),
              duration: reduceMotion ? Duration.zero : AppMotion.navMarker,
              curve: AppMotion.ease,
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.skewX(
                      math.tan(
                        AyreNavMetrics.markerSkewDegrees * math.pi / 180,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: t.notch,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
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
                              key: navDestinationKey(kNavDestinations[i].label),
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
                              vertical: true,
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
                      selectedIndex * (itemHeight + 2 * gap) /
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
    required this.vertical,
  });

  final int index;
  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final double labelHeight;

  /// True in the rail, where each destination is centred in its row.
  final bool vertical;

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
    final reduceMotion = MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    final label = widget.destination.label;
    const radius = BorderRadius.all(Radius.circular(AyreNavMetrics.slotRadius));

    final labelStyle = AyreNavMetrics.labelStyleOf(context, color: color);

    final slot = SizedBox(
      width: AyreNavMetrics.slotWidth,
      height: AyreNavMetrics.slotHeight,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Move only the selection tint. Labels, focus and hit areas stay put.
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: selected ? 1 : 0),
              duration: reduceMotion ? Duration.zero : AppMotion.controlChange,
              curve: AppMotion.ease,
              builder: (_, amount, _) {
                if (amount == 0) return const SizedBox.shrink();
                final tint = DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.accentSoft.withValues(alpha: t.accentSoft.a * amount),
                    borderRadius: radius,
                  ),
                );
                if (amount == 1) return tint;
                return Transform.scale(scale: 0.86 + 0.14 * amount, child: tint);
              },
            ),
          ),
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: _pressed ? 1 : (_hovered ? 0.6 : 0)),
              duration: reduceMotion
                  ? Duration.zero
                  : (_pressed ? AppMotion.pressIn : AppMotion.buttonPress),
              curve: AppMotion.ease,
              builder: (context, strength, _) => DecoratedBox(
                decoration: BoxDecoration(
                  color: t.accentInk.withValues(alpha: 0.10 * strength),
                  borderRadius: radius,
                  border: _focused
                      ? Border.all(color: t.focusRing, width: 2)
                      : null,
                ),
              ),
            ),
          ),
          AnimatedScale(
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
          ),
        ],
      ),
    );

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        slot,
        const SizedBox(height: AyreNavMetrics.labelGap),
        SizedBox(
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
                style: labelStyle,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.vertical) {
      content = Center(child: content);
    } else {
      content = Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: AyreNavMetrics.topPadding),
          child: content,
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
