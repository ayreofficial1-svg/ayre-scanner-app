import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'responsive.dart';

class NavDestination {
  const NavDestination({required this.label, required this.glyph});

  final String label;
  final AyreGlyph glyph;
}

const kNavDestinations = [
  NavDestination(label: 'Home', glyph: AyreGlyph.home),
  NavDestination(label: 'Reports', glyph: AyreGlyph.report),
  NavDestination(label: 'Learn', glyph: AyreGlyph.learn),
  NavDestination(label: 'Profile', glyph: AyreGlyph.profile),
];

typedef AyreDockLayout = ({double width, double scale, double labelHeight});
typedef AyreRailLayout = ({double width, double labelHeight});

/// Single source of truth for the bottom dock and the navigation rail
/// geometry.
/// The nav itself, scrolling tabs and pushed detail screens all read their
/// clearance from here so the numbers cannot drift.
abstract final class AyreNavMetrics {
  // The design spans 630 units. Only the controls scale, never the safe area.
  static const double dockHeight = 142;
  static const double crestHeight = 50;

  // The icon artwork scales with the phone. The caption uses logical pixels.
  static const double dockLabelBottom = 6;
  static const double _dockLabelLine = 16;
  static const double _dockLabelSize = 13;

  static TextStyle dockLabelStyleOf(BuildContext context) => AppTypo.ui(
    fontSize: _dockLabelSize,
    fontWeight: FontWeight.w700,
    height: _dockLabelLine / _dockLabelSize,
    letterSpacing: .05,
    color: context.tokens.mast.ink,
  );

  // Add 14dp at default size, plus any extra height needed for larger type.
  static double dockLabelSpace(AyreDockLayout layout) =>
      14 + (layout.labelHeight - _dockLabelLine);

  /// The vertical rail keeps its compact icon plate.
  static const double slotWidth = 55;
  static const double slotHeight = 34;
  static const double slotRadius = 13;

  /// Outline icon size inside the slot.
  static const double glyphSize = 22;

  /// Gap between slot and label.
  static const double labelGap = 5;

  /// Saffron selection marker on the large-window rail.
  static const double markerHeight = 4;

  static const double maxWidth = AppBreakpoints.dockMaxWidth;

  static const double labelPadding = 2;

  /// Navigation rail width and minimum item height.
  static const double railWidth = 80;
  static const double railItemMinHeight = 64;

  static TextStyle labelStyleOf(BuildContext context, {Color? color}) =>
      AppTypo.navLabel(context.tokens, color: color).copyWith(height: 1.15);

  /// True when the rail replaces the dock (at/above the two-column pivot).
  static bool usesRail(double viewportWidth) =>
      viewportWidth >= AppBreakpoints.twoColumn;

  // Use the full surface. On wide phones only the row of targets is capped.
  static double dockWidthFor(double safeWidth) =>
      math.min(maxWidth, math.max(0.0, safeWidth));

  static double dockWidthOf(BuildContext context) => dockWidthFor(
    MediaQuery.sizeOf(context).width -
        MediaQuery.viewPaddingOf(context).horizontal,
  );

  static double _widestLabel(BuildContext context) {
    final style = labelStyleOf(context);
    return kNavDestinations
            .map((entry) => singleLineTextWidth(context, entry.label, style))
            .reduce(math.max) +
        2 * labelPadding;
  }

  static double railWidthOf(BuildContext context) => math.max(
    railWidth,
    math.min(MediaQuery.sizeOf(context).width / 4, _widestLabel(context)),
  );

  static double labelHeightFor(BuildContext context, double slotWidth) {
    final width = math.max(0.0, slotWidth - 2 * labelPadding);
    final style = labelStyleOf(context);
    return kNavDestinations
        .map(
          (entry) => measureText(
            context,
            entry.label,
            style,
            maxWidth: width,
          ).height.ceilToDouble(),
        )
        .reduce(math.max);
  }

  static AyreDockLayout dockLayoutOf(BuildContext context) {
    final width = dockWidthOf(context);
    // Keep the flat row at least 48dp tall and cap the icons on wide phones.
    final scale = (width / 630).clamp(
      AppSpace.minTarget / (dockHeight - crestHeight),
      .64,
    );
    // Fit all names to one line at a common size. At large text scales the
    // widest name determines the fit, so switching tabs never resizes the bar.
    final slot = math.max(
      0.0,
      width / kNavDestinations.length - 2 * labelPadding,
    );
    final style = dockLabelStyleOf(context);
    var widest = 0.0;
    var tallest = 0.0;
    for (final entry in kNavDestinations) {
      final size = measureText(context, entry.label, style, maxLines: 1);
      widest = math.max(widest, size.width);
      tallest = math.max(tallest, size.height);
    }
    final fit = widest > slot ? slot / widest : 1.0;
    return (
      width: width,
      scale: scale,
      labelHeight: math.max(_dockLabelLine, tallest * fit),
    );
  }

  static AyreRailLayout railLayoutOf(BuildContext context) {
    final width = railWidthOf(context);
    return (width: width, labelHeight: labelHeightFor(context, width));
  }

  static double barHeightFor({
    required AyreDockLayout layout,
    double bottomInset = 0,
  }) => dockHeight * layout.scale + dockLabelSpace(layout) + bottomInset;

  /// Space a scrolling body must leave at its end so the last row clears the
  /// dock. `0` with the rail.
  ///
  /// [bottomInset] defaults to the system view padding (the physical inset),
  /// not `MediaQuery.padding`, which a `Scaffold` with `extendBody` already
  /// rewrites to include the bar.
  static double clearanceOf(BuildContext context, {double? bottomInset}) {
    if (usesRail(MediaQuery.sizeOf(context).width)) return 0;
    return barHeightFor(
      bottomInset: bottomInset ?? MediaQuery.viewPaddingOf(context).bottom,
      layout: dockLayoutOf(context),
    );
  }
}
