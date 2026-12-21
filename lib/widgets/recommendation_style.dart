import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shared by published ranges and the compact recommendation preview.
/// Keep the fills opaque so the wave and the inset meet without a seam.
class RecommendationStyle {
  const RecommendationStyle(this._t);

  final AppThemeTokens _t;
  Color get cardFill => _t.surface;
  Color get cardBorder => Color.lerp(_t.hairline, _t.featuredBorder, .55)!;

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
  Color get subscriptionFill =>
      _t.isDark ? _t.surface : Color.lerp(_t.surface, _t.neutralSoft, .16)!;
  Color get subscriptionBorder => _t.isDark
      ? _t.featuredBorder
      : Color.lerp(_t.hairline, _t.highlightText, .24)!;
}
