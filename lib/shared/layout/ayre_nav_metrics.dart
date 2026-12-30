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

typedef AyreDockLayout = ({List<double> widths, double labelHeight});
typedef AyreRailLayout = ({double width, double labelHeight});

/// Single source of truth for the bottom dock and the navigation rail
/// geometry.
/// The nav itself, scrolling tabs and pushed detail screens all read their
/// clearance from here so the numbers cannot drift.
abstract final class AyreNavMetrics {
  // The circle rises above the floating surface. Both states use the same
  // caption baseline, and all four targets extend through the lifted area.
  static const double dockInset = AppSpace.sm;
  static const double horizontalPadding = AppSpace.sm;
  static const double surfaceTop = 14;
  static const double restingCenter = 32;
  static const double activeCenter = 21;
  static const double activeRadius = 20;
  static const double wellRadius = activeRadius + 5;
  static const double labelTop = activeCenter + wellRadius + AppSpace.xxs;
  static const double labelBottom = 10;
  static const double dockGlyphSize = 22;
  static const double dockLabelPadding = AppSpace.xxs;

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

  /// Take safe areas outside the floating surface. Sacrifice the outside
  /// margin first on narrow windows to keep four full-size touch targets.
  static double dockWidthFor(double safeWidth) {
    final minimum =
        kNavDestinations.length * AppSpace.minTarget + 2 * horizontalPadding;
    final inset = ((safeWidth - minimum) / 2).clamp(0.0, dockInset);
    return math.min(maxWidth, math.max(0.0, safeWidth - 2 * inset));
  }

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

  /// Give longer names spare room from shorter siblings before wrapping.
  static List<double> dockWidthsOf(BuildContext context) {
    final total = math.max(0.0, dockWidthOf(context) - 2 * horizontalPadding);
    final n = kNavDestinations.length;
    final equal = total / n;
    final widths = List<double>.filled(n, equal);
    if (equal <= AppSpace.minTarget) return widths;
    final style = labelStyleOf(context);
    final needed = [
      for (final item in kNavDestinations)
        math.max(
          AppSpace.minTarget,
          singleLineTextWidth(context, item.label, style) +
              2 * dockLabelPadding,
        ),
    ];
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < n && widths[i] < needed[i]; j++) {
        final spare = widths[j] - needed[j];
        if (spare <= 0) continue;
        final transfer = math.min(spare, needed[i] - widths[i]);
        widths[i] += transfer;
        widths[j] -= transfer;
      }
    }
    return widths;
  }

  static AyreRailLayout railLayoutOf(BuildContext context) {
    final width = railWidthOf(context);
    return (width: width, labelHeight: labelHeightFor(context, width));
  }

  /// Measure each label with the very same width used for its hit target.
  static AyreDockLayout dockLayoutOf(BuildContext context) {
    final widths = dockWidthsOf(context);
    final style = labelStyleOf(context);
    final labelHeight = [
      for (var i = 0; i < widths.length; i++)
        measureText(
          context,
          kNavDestinations[i].label,
          style,
          maxWidth: math.max(0.0, widths[i] - 2 * dockLabelPadding),
        ).height.ceilToDouble(),
    ].reduce(math.max);
    return (widths: widths, labelHeight: labelHeight);
  }

  static double dockLabelHeightOf(BuildContext context) =>
      dockLayoutOf(context).labelHeight;

  static double dockItemHeightFor(double labelHeight) =>
      labelTop + labelHeight + labelBottom;

  /// Keep a gap below the floating bar, even without a home indicator.
  static double bottomPaddingFor(double bottomInset) =>
      math.max(10.0, bottomInset + AppSpace.xxs);

  static double barHeightFor({
    required double labelHeight,
    double bottomInset = 0,
  }) => dockItemHeightFor(labelHeight) + bottomPaddingFor(bottomInset);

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
      labelHeight: dockLabelHeightOf(context),
    );
  }
}
