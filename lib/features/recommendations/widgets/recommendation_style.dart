import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Shared surfaces for recommendation cards, previews and the risk panel.
class RecommendationStyle {
  const RecommendationStyle(this._t);

  final AppThemeTokens _t;
  Color get cardFill => _t.surface;
  Color get cardBorder => Color.lerp(_t.hairline, _t.featuredBorder, .55)!;

  // Keep the plan selectors at their original size. A stock quote can have
  // two full prices in the space occupied by one subscription price.
  static const rowHeight = 72.0;
  static const rowsRadius = BorderRadius.all(Radius.circular(AppSpace.md));
  TextStyle get rowLabel => AppTypo.bodyStrong(_t).copyWith(fontSize: 16);
  TextStyle get rowPrice => AppTypo.levelPrice(_t).copyWith(
    fontSize: 22,
    height: 1.25,
  );

  static const logoSize = 40.0;
  static const logoGap = 10.0;
  static EdgeInsets pickPadding(BuildContext context) => EdgeInsets.symmetric(
    horizontal: AppSpace.gutterOf(context)
        .clamp(AppSpace.sm, AppSpace.md)
        .toDouble(),
    vertical: AppSpace.md,
  );

  // Follow the rendered label size, including the phone's text settings.
  // This is only a minimum. Larger type and multiline quotes can grow.
  static double levelHeight(BuildContext context) =>
      switch (MediaQuery.textScalerOf(context).scale(14)) {
        < 13.25 => 52.0,
        < 14.75 => 56.0,
        _ => 60.0,
      };

  Color get entryFill => _t.isDark
      ? _t.surfaceRaised
      : Color.lerp(_t.accentSoft, _t.accentInk, .035)!;
  Color get targetFill => _t.isDark
      ? Color.lerp(_t.surface, _t.positive, .12)!
      : Color.lerp(_t.surface, _t.positiveSoft, .28)!;
  Color get stopFill => _t.isDark
      ? Color.lerp(_t.surface, _t.negative, .13)!
      : Color.lerp(
          _t.surface,
          Color.alphaBlend(_t.negativeSoft, _t.surface),
          .58,
        )!;

  Color get border => _t.featuredBorder;
  Color get divider =>
      _t.isDark ? _t.hairline : Color.lerp(_t.hairline, _t.accentInk, .14)!;
  Color get stopDivider =>
      _t.isDark ? Color.lerp(stopFill, _t.negative, .18)! : divider;

  Color get riskPanel => _t.surfaceRaised;
  Color get dialFill => _t.surface;
  Color get riskInk => _t.isDark ? _t.negative : _t.negativeText;
  Color get rewardInk => _t.isDark ? _t.positive : _t.positiveText;
}
