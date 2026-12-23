import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The connected Entry, Target and stop bands on a published recommendation.
/// The walkthrough's individual rows use their own lighter fills below.
class RecommendationRangeStyle {
  const RecommendationRangeStyle(this._t, {required this.highContrast});

  final AppThemeTokens _t;
  final bool highContrast;

  LinearGradient get entryGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: _t.isDark
        ? [
            Color.lerp(_t.surfaceRaised, _t.mast.fill, .20)!,
            Color.lerp(_t.surfaceOverlay, _t.mast.fill, .27)!,
          ]
        : [
            _t.accentSoft,
            Color.lerp(_t.accentSoft, _t.accentInk, .065)!,
          ],
  );

  Color get entryCaption {
    if (highContrast) return _t.accentInk;
    return _t.isDark
        ? Color.lerp(_t.mast.muted, _t.positiveText, .12)!
        : Color.lerp(_t.accentInk, _t.accentSoft, .19)!;
  }

  // Use the same opaque green for the wave and the band below it.
  Color get targetFill => _t.isDark
      ? Color.lerp(_t.mast.fill, _t.positive, .04)!
      : _t.mast.fill;

  Color get targetCaption {
    if (highContrast) return _t.mast.ink;
    return _t.isDark
        ? Color.lerp(_t.mast.muted, _t.positiveText, .15)!
        : Color.lerp(targetFill, _t.mast.ink, .72)!;
  }

  Color get stopFill => _t.isDark
      ? Color.lerp(targetFill, _t.surface, .48)!
      : Color.lerp(targetFill, _t.shadowColor, .34)!;

  // Both themes put the amount and shield on a deep green band.
  Color get stopInk {
    final dark = AppTheme.darkTokens;
    return highContrast
        ? Color.lerp(dark.negativeText, dark.mast.ink, .32)!
        : dark.negativeText;
  }

  Color get stopDivider =>
      Color.lerp(stopFill, _t.mast.muted, highContrast ? .55 : .18)!;

  Color get border {
    if (highContrast) return _t.featuredBorder;
    return _t.isDark
        ? _t.mast.muted.withValues(alpha: .13)
        : _t.mast.fill.withValues(alpha: .065);
  }
}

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
