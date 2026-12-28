import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Shared surfaces for recommendation cards, previews and the risk panel.
class RecommendationStyle {
  const RecommendationStyle(this._t);

  final AppThemeTokens _t;
  Color get cardFill => _t.surface;
  Color get cardBorder => Color.lerp(_t.hairline, _t.featuredBorder, .55)!;

  // The Stock Pick and Plans share the same rounded group of price rows.
  static const rowHeight = 72.0;
  static const levelsHeight = rowHeight * 3;
  static const rowsRadius = BorderRadius.all(Radius.circular(AppSpace.md));
  TextStyle get rowLabel => AppTypo.bodyStrong(_t).copyWith(fontSize: 16);
  TextStyle get rowPrice => AppTypo.levelPrice(_t).copyWith(
    fontSize: 22,
    height: 1.25,
  );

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
