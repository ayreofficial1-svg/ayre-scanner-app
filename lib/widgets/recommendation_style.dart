import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shared by published ranges and the compact recommendation preview.
/// Keep the fills opaque so the wave and the inset meet without a seam.
class RecommendationStyle {
  const RecommendationStyle(this._t);

  final AppThemeTokens _t;
  Color get cardFill => _t.surface;
  Color get cardBorder => Color.lerp(_t.hairline, _t.featuredBorder, .55)!;

  Color get entryFill => Color.lerp(_t.accentSoft, _t.accentInk, .035)!;
  Color get targetFill => Color.lerp(_t.surface, _t.positiveSoft, .28)!;
  Color get stopFill => Color.lerp(
    _t.surface,
    Color.alphaBlend(_t.negativeSoft, _t.surface),
    .58,
  )!;

  Color get border => _t.featuredBorder;
  Color get divider => Color.lerp(_t.hairline, _t.accentInk, .14)!;

  Color get riskPanel => _t.surfaceRaised;
  Color get dialFill => _t.surface;
  Color get subscriptionFill => Color.lerp(_t.surface, _t.neutralSoft, .16)!;
  Color get subscriptionBorder => Color.lerp(_t.hairline, _t.highlightText, .24)!;
}
